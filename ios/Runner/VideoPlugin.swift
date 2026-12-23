// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import Flutter
import UIKit

/// Екранът не гасне, докато се снима или гледа, а започнатият запис получава
/// време и на заден план: lib/data/video/video_device.dart.
final class VideoPlugin: NSObject, FlutterPlugin {
  private var task = UIBackgroundTaskIdentifier.invalid

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "org.ahcbg.diary/video", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(VideoPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "keepScreenOn":
      UIApplication.shared.isIdleTimerDisabled = call.arguments as? Bool ?? false
      result(nil)
    case "beginSaving":
      endSaving()
      task = UIApplication.shared.beginBackgroundTask(withName: "video") { [weak self] in
        self?.endSaving()
      }
      result(nil)
    case "endSaving":
      endSaving()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func endSaving() {
    guard task != .invalid else { return }
    UIApplication.shared.endBackgroundTask(task)
    task = .invalid
  }
}
