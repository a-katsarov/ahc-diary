// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import Flutter
import UIKit

/// Връзката на бързия запис с Dart: lib/data/device/quick_record_device.dart.
final class QuickRecordPlugin: NSObject, FlutterPlugin, FlutterSceneLifeCycleDelegate {
  private var target: String?
  private let channel: FlutterMethodChannel

  private init(channel: FlutterMethodChannel) {
    self.channel = channel
  }

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "org.ahcbg.diary/quick_record", binaryMessenger: registrar.messenger())
    let plugin = QuickRecordPlugin(channel: channel)
    registrar.addMethodCallDelegate(plugin, channel: channel)
    registrar.addSceneDelegate(plugin)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "directory":
      result(QuickRecordStore()?.directory.path)
    case "refresh":
      reloadQuickRecord()
      result(nil)
    case "takeTarget":
      result(target)
      target = nil
    case "canAddWidget", "canAddTile":
      // iOS не позволява приложението само да добави widget.
      result(false)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  func scene(
    _ scene: UIScene, willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions?
  ) -> Bool {
    open(connectionOptions?.urlContexts ?? [])
  }

  func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) -> Bool {
    open(URLContexts)
  }

  /// Адресът идва от widget-а. Схемата не е обявена в Info.plist, затова
  /// друго приложение или сайт не може да започне запис.
  private func open(_ contexts: Set<UIOpenURLContext>) -> Bool {
    guard
      let parts = contexts.lazy
        .compactMap({ URLComponents(url: $0.url, resolvingAgainstBaseURL: false) })
        .first(where: { $0.scheme == "diary-quick" })
    else { return false }
    let child = parts.queryItems?.first { $0.name == "child" }?.value
    switch (parts.host, child) {
    case ("daily", _):
      target = "daily"
    case ("start", let child?):
      QuickRecordStore()?.start(child)
      target = child.isEmpty ? "setup" : "episode:\(child)"
      reloadQuickRecord()
    case ("episode", let child?):
      target = child.isEmpty ? "setup" : "episode:\(child)"
    default:
      break
    }
    channel.invokeMethod("changed", arguments: nil)
    return true
  }
}
