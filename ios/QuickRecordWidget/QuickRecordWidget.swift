// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import AppIntents
import SwiftUI
import WidgetKit

@main
struct QuickRecordWidgetBundle: WidgetBundle {
  var body: some Widget {
    QuickRecordWidget()
    if #available(iOS 18.0, *) {
      QuickRecordControl()
    }
  }
}

struct QuickRecordWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "org.ahcbg.diary.quick-widget", provider: QuickProvider()) {
      QuickRecordView(entry: $0)
    }
    .configurationDisplayName(LocalizedStringResource("episode", table: "QuickRecord"))
    .description(LocalizedStringResource("description", table: "QuickRecord"))
    .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryCircular])
  }
}

struct QuickEntry: TimelineEntry {
  let date: Date
  let state: QuickState?
  let running: [String: QuickRunning]
  var failed = false
}

struct QuickProvider: TimelineProvider {
  func placeholder(in context: Context) -> QuickEntry {
    QuickEntry(date: Date(), state: nil, running: [:])
  }

  func getSnapshot(in context: Context, completion: @escaping (QuickEntry) -> Void) {
    completion(entry(Date()))
  }

  /// Нов изглед има, когато изтича отмяната, съобщението за грешка или часът,
  /// след който докосването е за нов пристъп.
  func getTimeline(in context: Context, completion: @escaping (Timeline<QuickEntry>) -> Void) {
    let now = entry(Date())
    let failure = QuickFailure.end(after: now.date)
    let changes = now.running.values.flatMap { [$0.undoEnd, $0.recentEnd] } + [failure]
    let ends =
      changes
      .compactMap { $0 }
      .filter { $0 > now.date }
      .sorted()
      .map { date in
        QuickEntry(
          date: date.addingTimeInterval(1), state: now.state, running: now.running,
          failed: failure.map { date < $0 } ?? false)
      }
    // Контролът няма собствен график: щом нещо изтече, го обновява widget-ът.
    // Без widget на екрана той се обновява при докосване и от приложението.
    reloadQuickControls()
    completion(
      Timeline(entries: [now] + ends, policy: ends.last.map { .after($0.date) } ?? .never))
  }

  private func entry(_ date: Date) -> QuickEntry {
    guard let store = QuickRecordStore(), let state = store.state() else {
      return QuickEntry(date: date, state: nil, running: [:])
    }
    var running: [String: QuickRunning] = [:]
    for child in state.children + [.later] {
      running[child.id] = store.running(child.id, in: state, now: date)
    }
    return QuickEntry(
      date: date, state: state, running: running, failed: QuickFailure.end(after: date) != nil)
  }
}

/// Адресите се четат в ios/Runner/QuickRecordPlugin.swift.
enum QuickLink {
  static let daily = URL(string: "diary-quick://daily")!
  static let home = URL(string: "diary-quick://home")!

  static func start(_ child: String) -> URL { make("start", child) }
  static func episode(_ child: String) -> URL { make("episode", child) }

  private static func make(_ host: String, _ child: String) -> URL {
    var parts = URLComponents()
    parts.scheme = "diary-quick"
    parts.host = host
    parts.queryItems = [URLQueryItem(name: "child", value: child)]
    return parts.url ?? home
  }
}

struct QuickRecordView: View {
  let entry: QuickEntry

  @Environment(\.widgetFamily) private var family
  @Environment(\.colorScheme) private var phoneScheme
  @Environment(\.widgetRenderingMode) private var rendering

  private var text: QuickText { QuickText(entry.state?.language) }

  /// Изборът от приложението; при „Като на телефона“ решава телефонът.
  private var dark: Bool {
    switch entry.state?.theme {
    case "light": return false
    case "dark": return true
    default: return phoneScheme == .dark
    }
  }

  private static let navy = Color(red: 0x0B / 255, green: 0x34 / 255, blue: 0x47 / 255)

  private var panel: Color { dark ? Self.navy : .white }
  private var ink: Color { dark ? .white : Self.navy }
  private var soft: Color { ink.opacity(dark ? 0.19 : 0.1) }

  /// В тониран изглед системата оцветява всичко еднакво: плътен бутон със
  /// светъл надпис там е петно без текст. Затова фонът е прозрачен.
  private var fullColor: Bool { rendering == .fullColor }
  private var buttonFill: Color { fullColor ? ink : Color.primary.opacity(0.2) }
  private var buttonInk: Color { fullColor ? panel : .primary }
  private var plainInk: Color { fullColor ? ink : .primary }
  private var softFill: Color { fullColor ? soft : Color.primary.opacity(0.1) }

  var body: some View {
    switch family {
    case .accessoryCircular: circular.quickPanel(.clear, padding: 0)
    case .accessoryRectangular: rectangular.quickPanel(.clear, padding: 0)
    default: home.quickPanel(panel, padding: 12)
    }
  }

  // MARK: Заключен екран

  /// Бутоните в widget на заключен екран искат отключен телефон.
  @ViewBuilder private var circular: some View {
    if let state = entry.state, let child = state.forButton {
      if let running = entry.running[child.id], running.isRecent(at: entry.date) {
        ZStack {
          AccessoryWidgetBackground()
          Text(running.start, style: .timer)
            .font(.caption.monospacedDigit())
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.6)
        }
        .widgetURL(QuickLink.episode(child.id))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(runningLabel(child, state, running))
      } else {
        startAction(child) {
          ZStack {
            AccessoryWidgetBackground()
            Image(systemName: "timer").font(.title2)
          }
        }
        .accessibilityLabel(startLabel(child, state))
      }
    } else {
      Image(systemName: "timer")
        .widgetURL(QuickLink.home)
        .accessibilityLabel(text("setup"))
    }
  }

  @ViewBuilder private var rectangular: some View {
    if let state = entry.state, let child = state.forButton {
      if let running = entry.running[child.id] {
        HStack {
          VStack(alignment: .leading) {
            Text(running.start, style: .timer).font(.headline.monospacedDigit())
            Text(entry.failed ? text("failed") : detail(child, state, running))
              .font(entry.failed ? .caption2 : .caption)
              .lineLimit(2)
          }
          .accessibilityElement(children: .ignore)
          .accessibilityLabel(
            entry.failed ? text("failed") : runningLabel(child, state, running))
          Spacer(minLength: 4)
          if running.isRecent(at: entry.date) {
            undoAction(child, running) { Text(text("undo")).font(.caption.bold()) }
          } else if !oneTarget {
            startAction(child) { Text(text("new")).font(.caption.bold()) }
          }
        }
        .widgetURL(QuickLink.episode(child.id))
      } else {
        startAction(child) {
          VStack(alignment: .leading) {
            Label(text("episode"), systemImage: "timer").font(.headline)
            if entry.failed {
              Text(text("failed")).font(.caption2).lineLimit(2)
            }
            if let label = text.label(child, in: state) {
              Text(label).font(.caption).lineLimit(1)
            }
          }
          .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityLabel(startLabel(child, state))
      }
    } else {
      Label(text("setup"), systemImage: "timer")
        .font(.caption)
        .widgetURL(QuickLink.home)
    }
  }

  // MARK: Начален екран

  /// Детето на бутона е първо и остава, когато за другите няма място.
  private var shown: [QuickChild] {
    guard let state = entry.state else { return [] }
    let chosen = state.children.filter { $0.id == state.buttonChild }
    let others = state.children.filter { $0.id != state.buttonChild }
    let limit = family == .systemSmall ? 1 : 4
    // Без избрано дете малкият widget записва, а приложението пита чие е.
    if chosen.isEmpty && others.count > limit { return [.later] }
    return (chosen + others).prefix(limit).sorted { $0.number < $1.number }
  }

  @ViewBuilder private var home: some View {
    if let state = entry.state, !shown.isEmpty {
      VStack(spacing: 8) {
        LazyVGrid(
          columns: Array(repeating: GridItem(spacing: 8), count: min(shown.count, 2)), spacing: 8
        ) {
          ForEach(shown, id: \.id) { cell($0, state) }
        }
        Spacer(minLength: 0)
        if entry.failed {
          Text(text("failed"))
            .font(.caption.bold())
            .foregroundColor(plainInk)
            .multilineTextAlignment(.center)
        }
        // Малкият widget е само „Пристъп сега“: преди iOS 17 той има едно
        // място за докосване.
        if family != .systemSmall {
          Link(destination: QuickLink.daily) {
            Text(text("daily"))
              .font(.subheadline.bold())
              .foregroundColor(plainInk)
              .frame(maxWidth: .infinity, minHeight: 36)
              .background(softFill, in: RoundedRectangle(cornerRadius: 14))
          }
        }
      }
    } else {
      Text(text("setup"))
        .font(.headline)
        .foregroundColor(plainInk)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .widgetURL(QuickLink.home)
    }
  }

  @ViewBuilder private func cell(_ child: QuickChild, _ state: QuickState) -> some View {
    if let running = entry.running[child.id] {
      HStack(spacing: 4) {
        episodeLink(child) {
          VStack(spacing: 0) {
            Text(running.start, style: .timer)
              .font(.headline.monospacedDigit())
              .multilineTextAlignment(.center)
            Text(detail(child, state, running)).font(.caption2).lineLimit(1)
          }
          .foregroundColor(plainInk)
          .frame(maxWidth: .infinity)
        }
        .accessibilityLabel(runningLabel(child, state, running))
        if running.isRecent(at: entry.date) {
          undoAction(child, running) { sideButton(text("undo")) }
        } else if !oneTarget {
          // Старият може да е забравен отворен: нов пристъп пак се записва.
          startAction(child) { sideButton(text("new")) }
            .accessibilityLabel(
              [text("new"), text.spokenLabel(child, in: state)].compactMap { $0 }
                .joined(separator: ", "))
        }
      }
      .frame(minHeight: 48)
      .background(softFill, in: RoundedRectangle(cornerRadius: 14))
    } else {
      startAction(child) {
        VStack(spacing: 2) {
          Text(text("episode")).font(.headline).multilineTextAlignment(.center)
          if let label = text.label(child, in: state) {
            HStack(spacing: 4) {
              Circle().fill(color(child)).frame(width: 9, height: 9)
              Text(label).font(.caption).lineLimit(1)
            }
          }
        }
        .foregroundColor(buttonInk)
        .frame(maxWidth: .infinity, minHeight: 48)
        .background(buttonFill, in: RoundedRectangle(cornerRadius: 14))
      }
      .widgetAccentable()
      .accessibilityLabel(startLabel(child, state))
    }
  }

  private func sideButton(_ label: String) -> some View {
    Text(label)
      .font(.caption.bold())
      .multilineTextAlignment(.center)
      .foregroundColor(buttonInk)
      .padding(.horizontal, 8)
      .frame(minHeight: 44)
      .background(buttonFill, in: RoundedRectangle(cornerRadius: 14))
  }

  /// Преди iOS 17 малкият widget и тези на заключения екран имат едно място
  /// за докосване.
  private var oneTarget: Bool {
    if #available(iOS 17.0, *) { return false }
    return family != .systemMedium
  }

  @ViewBuilder private func episodeLink<Content: View>(
    _ child: QuickChild, @ViewBuilder label: () -> Content
  ) -> some View {
    if oneTarget {
      label().widgetURL(QuickLink.episode(child.id))
    } else {
      Link(destination: QuickLink.episode(child.id), label: label)
    }
  }

  // MARK: Действия

  /// iOS 17 записва на място; по-старите отварят приложението на записа.
  @ViewBuilder private func startAction<Content: View>(
    _ child: QuickChild, @ViewBuilder label: () -> Content
  ) -> some View {
    if #available(iOS 17.0, *) {
      Button(intent: QuickStartIntent(child: child.id), label: label).buttonStyle(.plain)
    } else if family == .systemMedium {
      Link(destination: QuickLink.start(child.id), label: label)
    } else {
      label().widgetURL(QuickLink.start(child.id))
    }
  }

  @ViewBuilder private func undoAction<Content: View>(
    _ child: QuickChild, _ running: QuickRunning, @ViewBuilder label: () -> Content
  ) -> some View {
    if #available(iOS 17.0, *), running.canUndo(at: entry.date) {
      Button(intent: QuickUndoIntent(child: child.id, episode: running.id), label: label)
        .buttonStyle(.plain)
        .accessibilityLabel(text("undo_label", running.time))
    }
  }

  // MARK: Надписи

  private func detail(_ child: QuickChild, _ state: QuickState, _ running: QuickRunning) -> String {
    [text.label(child, in: state), text("since", running.time)]
      .compactMap { $0 }.joined(separator: ", ")
  }

  private func startLabel(_ child: QuickChild, _ state: QuickState) -> String {
    [text("episode"), text.spokenLabel(child, in: state)].compactMap { $0 }
      .joined(separator: ", ")
  }

  private func runningLabel(
    _ child: QuickChild, _ state: QuickState, _ running: QuickRunning
  ) -> String {
    [text("running"), text.spokenLabel(child, in: state), text("since", running.time)]
      .compactMap { $0 }.joined(separator: ", ")
  }

  private func color(_ child: QuickChild) -> Color {
    Color(
      red: Double(child.color >> 16 & 0xFF) / 255,
      green: Double(child.color >> 8 & 0xFF) / 255,
      blue: Double(child.color & 0xFF) / 255)
  }
}

extension View {
  /// От iOS 17 фонът се подава на системата, иначе widget-ът не се показва.
  @ViewBuilder func quickPanel(_ color: Color, padding: CGFloat) -> some View {
    if #available(iOS 17.0, *) {
      containerBackground(color, for: .widget)
    } else {
      self.padding(padding)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(color)
    }
  }
}
