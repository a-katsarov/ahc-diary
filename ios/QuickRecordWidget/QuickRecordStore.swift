// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import Foundation
import WidgetKit

/// Общата папка на приложението и widget-а.
/// Същият идентификатор е в двата entitlements файла.
let quickRecordGroup = "group.org.ahcbg.diary"

/// Същото е и в lib/features/quick_record/quick_record_transfer.dart.
private let sameEpisode: TimeInterval = 60 * 60

struct QuickChild: Decodable, Hashable {
  let id: String
  let number: Int
  let color: Int
  let name: String?
}

extension QuickChild {
  /// Няма избрано дете: докосването се пази и приложението пита чие е.
  static let later = QuickChild(id: "", number: 0, color: 0x5B7380, name: nil)
}

struct QuickRunning: Decodable, Hashable {
  let id: String
  let at: Int64
  let offset: Int
  let undoUntil: Int64?

  var start: Date { Date(timeIntervalSince1970: Double(at) / 1000) }
  var undoEnd: Date? { undoUntil.map { Date(timeIntervalSince1970: Double($0) / 1000) } }

  func canUndo(at now: Date) -> Bool {
    guard let undoEnd else { return false }
    return now >= start && now <= undoEnd
  }

  /// Докога ново докосване показва този пристъп, вместо да се пази.
  var recentEnd: Date { start.addingTimeInterval(sameEpisode) }

  /// Часовник, върнат малко назад, не прави пристъпа стар.
  func isRecent(at now: Date) -> Bool {
    abs(now.timeIntervalSince(start)) < sameEpisode
  }

  /// Часът, който родителят е видял при докосването, във вид „14:20“.
  var time: String {
    let day = 24 * 60
    let total = (Int(at / 60_000) + offset) % day
    let minutes = total < 0 ? total + day : total
    return String(format: "%02d:%02d", minutes / 60, minutes % 60)
  }
}

struct QuickState: Decodable {
  /// `nil`, докато човекът не избере: важи езикът на телефона.
  let language: String?
  let theme: String
  /// За кого е единичният бутон; `nil`, ако родителят трябва да избере.
  let buttonChild: String?
  let children: [QuickChild]
  let open: [String: QuickRunning]

  /// За кого записва единичният бутон; `nil` при празен дневник.
  var forButton: QuickChild? {
    children.isEmpty ? nil : children.first { $0.id == buttonChild } ?? .later
  }
}

/// Опашката на бързия запис. Видът на файловете е описан в
/// lib/data/device/quick_record_queue.dart. Базата и ключът ѝ не са тук.
struct QuickRecordStore {
  let directory: URL

  /// Същото е и в lib/features/quick_record/quick_record_transfer.dart.
  private static let undoTime: Int64 = 5 * 60_000
  private static let doubleTap: TimeInterval = 3

  /// `nil`, ако приложението няма достъп до общата папка.
  init?() {
    guard
      let group = FileManager.default.containerURL(
        forSecurityApplicationGroupIdentifier: quickRecordGroup)
    else { return nil }
    self.init(directory: group.appendingPathComponent("quick_record", isDirectory: true))
  }

  init?(directory: URL) {
    var folder = directory
    do {
      try FileManager.default.createDirectory(
        at: folder, withIntermediateDirectories: true,
        attributes: [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication])
      // Нищо от опашката не отива в архива на iCloud.
      var values = URLResourceValues()
      values.isExcludedFromBackup = true
      try folder.setResourceValues(values)
    } catch {
      return nil
    }
    self.directory = folder
  }

  func state() -> QuickState? {
    guard let data = try? Data(contentsOf: directory.appendingPathComponent("state.json"))
    else { return nil }
    return try? JSONDecoder().decode(QuickState.self, from: data)
  }

  /// Текущият пристъп: още в опашката или вече в базата.
  func running(_ childId: String, in state: QuickState?, now: Date = Date()) -> QuickRunning? {
    if let pending = pending(childId, now) { return pending }
    guard let open = state?.open[childId], !isCancelled(open.id) else { return nil }
    return open
  }

  /// Записва началото. Ако пристъпът тече отскоро, докосването само го
  /// показва; при отдавна течащ се пази като може би нов и приложението пита.
  /// `false`, ако не е записано.
  @discardableResult
  func start(_ childId: String, now: Date = Date()) -> Bool {
    let saved = locked {
      if let current = running(childId, in: state(), now: now), current.isRecent(at: now) {
        return true
      }
      let at = Int64((now.timeIntervalSince1970 * 1000).rounded(.down))
      let id = Self.newId(at)
      let action: [String: Any] = [
        "version": 1,
        "id": id,
        "child": childId,
        "at": at,
        "offset": TimeZone.current.secondsFromGMT(for: now) / 60,
      ]
      guard let data = try? JSONSerialization.data(withJSONObject: action) else { return false }
      return write("\(id).start", data)
    }
    QuickFailure.set(saved ? nil : now)
    return saved
  }

  /// Отменя пристъпа, докато е възможно. Второто от две бързи докосвания не
  /// е отмяна: иначе уплашен родител би загубил записа.
  @discardableResult
  func undo(_ childId: String, episode: String? = nil, now: Date = Date()) -> Bool {
    locked {
      guard let running = running(childId, in: state(), now: now),
        episode == nil || running.id == episode,
        running.canUndo(at: now),
        now.timeIntervalSince(running.start) >= Self.doubleTap
      else { return false }
      return write("\(running.id).cancel", Data("{}".utf8))
    }
  }

  private struct Pending: Decodable {
    let id: String
    let child: String
    let at: Int64
    let offset: Int
  }

  /// Най-близкото до сега: докосване със сгрешен бъдещ час не скрива новото.
  private func pending(_ childId: String, _ now: Date) -> QuickRunning? {
    let files =
      (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil))
      ?? []
    // Развален файл се показва на родителя в приложението.
    return
      files
      .filter { $0.pathExtension == "start" }
      .compactMap { try? JSONDecoder().decode(Pending.self, from: Data(contentsOf: $0)) }
      .filter { $0.child == childId && !isCancelled($0.id) }
      .map {
        QuickRunning(id: $0.id, at: $0.at, offset: $0.offset, undoUntil: $0.at + Self.undoTime)
      }
      .min { abs(now.timeIntervalSince($0.start)) < abs(now.timeIntervalSince($1.start)) }
  }

  private func isCancelled(_ id: String) -> Bool {
    FileManager.default.fileExists(atPath: directory.appendingPathComponent("\(id).cancel").path)
  }

  /// Файлът се появява наведнъж и е на диска, преди да се потвърди.
  private func write(_ name: String, _ data: Data) -> Bool {
    let file = directory.appendingPathComponent(name)
    let temporary = directory.appendingPathComponent("\(name).tmp")
    do {
      try data.write(to: temporary, options: .completeFileProtectionUntilFirstUserAuthentication)
      let handle = try FileHandle(forWritingTo: temporary)
      try handle.synchronize()
      try handle.close()
      return rename(temporary.path, file.path) == 0
    } catch {
      return false
    }
  }

  /// Widget-ът, контролът и приложението са отделни процеси.
  private func locked(_ body: () -> Bool) -> Bool {
    let descriptor = open(
      directory.appendingPathComponent("lock").path, O_CREAT | O_RDWR, S_IRUSR | S_IWUSR)
    guard descriptor >= 0 else { return body() }
    defer { close(descriptor) }
    flock(descriptor, LOCK_EX)
    defer { flock(descriptor, LOCK_UN) }
    return body()
  }

  /// UUIDv7, като номерата в базата.
  private static func newId(_ at: Int64) -> String {
    let high = UInt64(at) << 16 | 0x7000 | UInt64.random(in: 0...0x0FFF)
    let low = UInt64.random(in: 0...0x3FFF_FFFF_FFFF_FFFF) | 0x8000_0000_0000_0000
    let hex = String(format: "%016llx%016llx", high, low)
    var parts: [Substring] = []
    var from = hex.startIndex
    for length in [8, 4, 4, 4, 12] {
      let to = hex.index(from, offsetBy: length)
      parts.append(hex[from..<to])
      from = to
    }
    return parts.joined(separator: "-")
  }
}

/// Последното докосване, което не се е записало, например при пълен телефон.
/// Стои извън папката, защото точно в нея не може да се пише.
enum QuickFailure {
  private static let key = "quickRecordFailed"
  private static let shown: TimeInterval = 5 * 60

  static func set(_ date: Date?) {
    UserDefaults(suiteName: quickRecordGroup)?.set(date, forKey: key)
  }

  /// Докога „Не е записано“ стои на екрана.
  static func end(after now: Date) -> Date? {
    let failed = UserDefaults(suiteName: quickRecordGroup)?.object(forKey: key) as? Date
    guard let end = failed?.addingTimeInterval(shown), end > now else { return nil }
    return end
  }
}

/// Надписите на избрания в приложението език, иначе на този на телефона.
struct QuickText {
  private let bundle: Bundle

  init(_ language: String?) {
    let code = language ?? Bundle.main.preferredLocalizations.first ?? "en"
    let path = Bundle.main.path(forResource: code, ofType: "lproj")
    bundle = path.flatMap(Bundle.init(path:)) ?? .main
  }

  func callAsFunction(_ key: String, _ arguments: CVarArg...) -> String {
    let format = bundle.localizedString(forKey: key, value: nil, table: "QuickRecord")
    return arguments.isEmpty ? format : String(format: format, arguments: arguments)
  }

  /// Надпис има само при няколко деца; името е само с разрешение.
  func label(_ child: QuickChild, in state: QuickState) -> String? {
    if child.id.isEmpty { return self("later") }
    guard state.children.count > 1 else { return nil }
    return child.name ?? self("child", child.number)
  }

  /// За екранния четец: голото число не казва какво е.
  func spokenLabel(_ child: QuickChild, in state: QuickState) -> String? {
    guard !child.id.isEmpty, state.children.count > 1, child.name == nil else {
      return label(child, in: state)
    }
    return self("child_spoken", child.number)
  }
}

func reloadQuickRecord() {
  WidgetCenter.shared.reloadAllTimelines()
  reloadQuickControls()
}

func reloadQuickControls() {
  if #available(iOS 18.0, *) {
    ControlCenter.shared.reloadAllControls()
  }
}
