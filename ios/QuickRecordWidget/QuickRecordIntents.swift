// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import AppIntents
import WidgetKit

/// „Пристъп сега“ от widget, без отваряне на приложението.
@available(iOS 17.0, *)
struct QuickStartIntent: AppIntent {
  static let title = LocalizedStringResource("episode", table: "QuickRecord")
  static let isDiscoverable = false

  @Parameter(title: LocalizedStringResource("episode", table: "QuickRecord"))
  var child: String

  init() {}

  init(child: String) {
    self.child = child
  }

  func perform() async throws -> some IntentResult {
    if QuickRecordStore()?.start(child) != true { QuickFailure.set(Date()) }
    reloadQuickRecord()
    return .result()
  }
}

/// Отмяна от същото място. Стар бутон не отменя друг пристъп.
@available(iOS 17.0, *)
struct QuickUndoIntent: AppIntent {
  static let title = LocalizedStringResource("undo", table: "QuickRecord")
  static let isDiscoverable = false

  @Parameter(title: LocalizedStringResource("episode", table: "QuickRecord"))
  var child: String

  @Parameter(title: LocalizedStringResource("running", table: "QuickRecord"))
  var episode: String

  init() {}

  init(child: String, episode: String) {
    self.child = child
    self.episode = episode
  }

  func perform() async throws -> some IntentResult {
    QuickRecordStore()?.undo(child, episode: episode)
    reloadQuickRecord()
    return .result()
  }
}

/// Контролът на заключения екран: включен значи, че началото е записано.
/// Повторно докосване никога не отменя: само показва, че е записано.
/// Отмяната е на widget-а и в приложението.
@available(iOS 18.0, *)
struct QuickToggleIntent: SetValueIntent {
  static let title = LocalizedStringResource("episode", table: "QuickRecord")
  static let isDiscoverable = false

  /// Записва се и при заключен телефон: на екрана не излизат данни.
  static let authenticationPolicy = IntentAuthenticationPolicy.alwaysAllowed

  @Parameter(title: LocalizedStringResource("running", table: "QuickRecord"))
  var value: Bool

  func perform() async throws -> some IntentResult {
    defer { reloadQuickRecord() }
    let store = QuickRecordStore()
    let text = QuickText(store?.state()?.language)
    guard let child = store?.state()?.forButton else {
      throw QuickRecordError(text: text("setup"))
    }
    guard store?.start(child.id) == true else {
      QuickFailure.set(Date())
      throw QuickRecordError(text: text("failed"))
    }
    return .result()
  }
}

/// Системата показва този текст, когато контролът не е записал.
@available(iOS 16.0, *)
struct QuickRecordError: Error, CustomLocalizedStringResourceConvertible {
  let text: String

  var localizedStringResource: LocalizedStringResource { "\(text)" }
}
