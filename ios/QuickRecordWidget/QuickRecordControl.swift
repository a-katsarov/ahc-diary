// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import AppIntents
import SwiftUI
import WidgetKit

/// Бутон за заключения екран, контролния център и бутона за действие (iOS 18).
@available(iOS 18.0, *)
struct QuickRecordControl: ControlWidget {
  var body: some ControlWidgetConfiguration {
    StaticControlConfiguration(kind: "org.ahcbg.diary.quick-control", provider: Provider()) {
      value in
      ControlWidgetToggle(value.title, isOn: value.recorded, action: QuickToggleIntent()) { _ in
        Label(value.detail, systemImage: "timer")
      }
      .tint(.red)
    }
    .displayName(LocalizedStringResource("episode", table: "QuickRecord"))
    .description(LocalizedStringResource("description", table: "QuickRecord"))
  }

  struct Shown {
    let recorded: Bool
    let title: String
    let detail: String
  }

  struct Provider: ControlValueProvider {
    var previewValue: Shown {
      let text = QuickText(nil)
      return Shown(recorded: false, title: text("episode"), detail: text("tap"))
    }

    func currentValue() async throws -> Shown {
      let store = QuickRecordStore()
      let state = store?.state()
      let text = QuickText(state?.language)
      guard let store, let state, let child = state.forButton else {
        return Shown(recorded: false, title: text("episode"), detail: text("setup"))
      }
      let now = Date()
      // Отдавна течащ пристъп не пречи да се запише нов.
      let running = store.running(child.id, in: state, now: now)
        .flatMap { $0.isRecent(at: now) ? $0 : nil }
      let title = [text(running == nil ? "episode" : "saved"), text.label(child, in: state)]
        .compactMap { $0 }.joined(separator: ", ")
      if running == nil && QuickFailure.end(after: now) != nil {
        return Shown(recorded: false, title: title, detail: text("failed"))
      }
      return Shown(
        recorded: running != nil,
        title: title,
        detail: running.map { text("since", $0.time) } ?? text("tap"))
    }
  }
}
