// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  private var cover: UIView?

  /// Покрива съдържанието в превключвателя на приложения, и когато екранните
  /// снимки са разрешени. Цветът е на заглавната част от темата.
  override func sceneWillResignActive(_ scene: UIScene) {
    super.sceneWillResignActive(scene)
    guard cover == nil, let window = window else { return }
    let view = UIView(frame: window.bounds)
    view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    view.backgroundColor = UIColor(red: 11 / 255, green: 52 / 255, blue: 71 / 255, alpha: 1)
    window.addSubview(view)
    cover = view
  }

  override func sceneDidBecomeActive(_ scene: UIScene) {
    super.sceneDidBecomeActive(scene)
    cover?.removeFromSuperview()
    cover = nil
  }
}

/// Копира отворен отвън архив в частната временна папка. Нищо не се внася тук:
/// Dart решава кога да покаже екрана (lib/data/device/opened_archive.dart).
/// Стои в този файл, за да не се вписва нов в project.pbxproj.
final class ArchiveOpenPlugin: NSObject, FlutterPlugin, FlutterSceneLifeCycleDelegate {
  private static let folder = "diary-open"
  private let channel: FlutterMethodChannel
  private var arrived: [String: String]?
  /// Копиранията поред; тече само първото.
  private var copies: [ArchiveCopy] = []

  private init(channel: FlutterMethodChannel) {
    self.channel = channel
  }

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "org.ahcbg.diary/archive", binaryMessenger: registrar.messenger())
    let plugin = ArchiveOpenPlugin(channel: channel)
    registrar.addMethodCallDelegate(plugin, channel: channel)
    registrar.addSceneDelegate(plugin)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    if call.method == "cancel" {
      // Родителят се е отказал.
      for copy in copies {
        copy.abandon()
        copy.removeFromInbox()
      }
      copies = []
      return result(nil)
    }
    guard call.method == "take" else { return result(FlutterMethodNotImplemented) }
    var taken: [String: Any] = arrived.map(Self.handOver) ?? [:]
    arrived = nil
    taken["copying"] = !copies.isEmpty
    result(taken)
  }

  func scene(
    _ scene: UIScene, willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions?
  ) -> Bool {
    let contexts = connectionOptions?.urlContexts ?? []
    // Останалото от приложение, спряно по средата на копирането.
    ArchiveCopy.clearInbox(except: contexts.map { $0.url })
    return open(contexts)
  }

  func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) -> Bool {
    open(URLContexts)
  }

  private func open(_ contexts: Set<UIOpenURLContext>) -> Bool {
    guard let url = contexts.first(where: { $0.url.isFileURL })?.url else { return false }
    // Отваря се един файл; другите не бива да останат в Inbox.
    for context in contexts where context.url != url {
      ArchiveCopy(context.url).removeFromInbox()
    }
    copies.append(ArchiveCopy(url))
    // Екранът казва, че файлът се отваря.
    channel.invokeMethod("arrived", arguments: nil)
    if copies.count == 1 { startNext() }
    return true
  }

  private func startNext() {
    guard let next = copies.first else { return }
    next.begin()
    // Отделна нишка: източник, който не свършва, не бива да задържи следващия.
    Thread.detachNewThread {
      let result = next.run(in: Self.folder)
      DispatchQueue.main.async {
        if self.copies.first === next {
          self.finish(result)
        } else if let path = result["path"] {
          try? FileManager.default.removeItem(atPath: path)
        }
      }
    }
    watch(next)
  }

  private func watch(_ copy: ArchiveCopy) {
    DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
      guard self.copies.first === copy else { return }
      if copy.isStuck {
        copy.abandon()
        copy.removeFromInbox()
        self.finish(["problem": "unreadable"])
      } else {
        self.watch(copy)
      }
    }
  }

  private func finish(_ result: [String: String]) {
    copies.removeFirst()
    // Отказан втори файл не измества добрия, който чака.
    if arrived?["path"] == nil || result["path"] != nil { arrived = result }
    channel.invokeMethod("arrived", arguments: nil)
    startNext()
  }

  /// Крайното име идва чак тук: дотогава Dart вижда .part и не го чисти.
  private static func handOver(_ result: [String: String]) -> [String: Any] {
    guard let path = result["path"] else { return result }
    let part = URL(fileURLWithPath: path)
    let ready = part.deletingPathExtension()
    do {
      try FileManager.default.moveItem(at: part, to: ready)
    } catch {
      return ["problem": "unreadable"]
    }
    return result.merging(["path": ready.path]) { _, new in new }
  }
}

/// Едно копиране. `run` е на отделна нишка, останалото се вика от главната.
private final class ArchiveCopy {
  /// „DIARYBK\0“: archiveMagic в lib/data/backup/archive_format.dart.
  private static let magic = Data([0x44, 0x49, 0x41, 0x52, 0x59, 0x42, 0x4b, 0x00])
  /// Толкова секунди без нови данни, и файлът се отказва.
  private static let stall: TimeInterval = 30

  private let url: URL
  private let lock = NSLock()
  private var progressAt = ProcessInfo.processInfo.systemUptime
  private var abandoned = false

  init(_ url: URL) {
    self.url = url
  }

  var isStuck: Bool {
    lock.lock()
    defer { lock.unlock() }
    return ProcessInfo.processInfo.systemUptime - progressAt > Self.stall
  }

  /// Чакането на ред не се брои.
  func begin() {
    lock.lock()
    progressAt = ProcessInfo.processInfo.systemUptime
    lock.unlock()
  }

  func abandon() {
    lock.lock()
    abandoned = true
    lock.unlock()
  }

  /// Отбелязва напредък; `false`, ако родителят се е отказал.
  private func goOn() -> Bool {
    begin()
    lock.lock()
    defer { lock.unlock() }
    return !abandoned
  }

  func run(in folderName: String) -> [String: String] {
    // И при грешка: иначе копието остава в Documents/Inbox.
    defer { removeFromInbox() }
    let files = FileManager.default
    let scoped = url.startAccessingSecurityScopedResource()
    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
    let folder = files.temporaryDirectory.appendingPathComponent(folderName, isDirectory: true)
    // Името от другото приложение е само за показване, никога за път.
    let target = folder.appendingPathComponent(UUID().uuidString.lowercased() + ".part")
    do {
      let source = try FileHandle(forReadingFrom: url)
      defer { try? source.close() }
      let start = try source.read(upToCount: Self.magic.count) ?? Data()
      guard start == Self.magic else { return ["problem": "foreign"] }
      try files.createDirectory(at: folder, withIntermediateDirectories: true)
      try start.write(to: target)
      let output = try FileHandle(forWritingTo: target)
      defer { try? output.close() }
      try output.seekToEnd()
      while let part = try source.read(upToCount: 1 << 20), !part.isEmpty {
        guard goOn() else { throw CocoaError(.userCancelled) }
        try output.write(contentsOf: part)
      }
      return ["path": target.path, "name": url.lastPathComponent]
    } catch {
      try? files.removeItem(at: target)
      return ["problem": Self.isNoSpace(error as NSError) ? "noSpace" : "unreadable"]
    }
  }

  private static func isNoSpace(_ error: NSError) -> Bool {
    if error.domain == NSCocoaErrorDomain && error.code == NSFileWriteOutOfSpaceError {
      return true
    }
    if error.domain == NSPOSIXErrorDomain && error.code == Int(ENOSPC) { return true }
    guard let cause = error.userInfo[NSUnderlyingErrorKey] as? NSError else { return false }
    return isNoSpace(cause)
  }

  /// iOS оставя свое копие в Documents/Inbox. Оригиналът другаде не се пипа.
  func removeFromInbox() {
    guard let inbox = Self.inbox else { return }
    if url.standardizedFileURL.path.hasPrefix(inbox.standardizedFileURL.path + "/") {
      try? FileManager.default.removeItem(at: url)
    }
  }

  private static var inbox: URL? {
    FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?
      .appendingPathComponent("Inbox", isDirectory: true)
  }

  static func clearInbox(except kept: [URL]) {
    guard let inbox = inbox else { return }
    let names = Set(kept.map { $0.lastPathComponent })
    let files =
      (try? FileManager.default.contentsOfDirectory(at: inbox, includingPropertiesForKeys: nil))
      ?? []
    for file in files where !names.contains(file.lastPathComponent) {
      try? FileManager.default.removeItem(at: file)
    }
  }
}
