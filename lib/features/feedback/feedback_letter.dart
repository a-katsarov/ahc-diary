// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../data/device/crash_log.dart';
import '../../data/settings.dart';

enum FeedbackKind { bug, idea, question }

/// Започнатото съобщение. Стои само в паметта: в него може да има лични данни.
class FeedbackDraft {
  const FeedbackDraft({
    this.kind = FeedbackKind.bug,
    this.message = '',
    this.technical = true,
    this.preview = false,
  });

  final FeedbackKind kind;
  final String message;

  /// Добавят ли се техническите данни.
  final bool technical;

  /// Показан ли е прегледът.
  final bool preview;

  FeedbackDraft copyWith({
    FeedbackKind? kind,
    String? message,
    bool? technical,
    bool? preview,
  }) => FeedbackDraft(
    kind: kind ?? this.kind,
    message: message ?? this.message,
    technical: technical ?? this.technical,
    preview: preview ?? this.preview,
  );
}

/// Какво да се каже на родителя, с датата. Грешка, след която приложението е
/// продължило, не е спиране.
String whatHappened(AppLocalizations l10n, List<CrashReport> reports) {
  final formats = Formats(l10n);
  final last = reports.firstOrNull;
  if (last != null && last.isDatabase) {
    return l10n.feedbackDatabase(formats.dayMonth(last.day));
  }
  final stopped = reports
      .where((r) => r.stage == CrashStage.stopped)
      .firstOrNull;
  if (stopped != null) {
    return l10n.feedbackStopped(formats.dayMonth(stopped.day));
  }
  final broken = reports.where((r) => r.brokeScreen).firstOrNull;
  return broken == null
      ? l10n.feedbackErrorContinued
      : l10n.feedbackScreenFailed(formats.dayMonth(broken.day));
}

/// Готовото писмо. Прегледът, пощата и копирането взимат текста само оттук,
/// затова не може да се разминат.
class FeedbackLetter {
  factory FeedbackLetter(
    AppLocalizations l10n, {
    required FeedbackDraft draft,
    required DeviceFacts facts,
    required List<CrashReport> reports,
  }) {
    final message = draft.message.trim();
    return FeedbackLetter._(
      subject: l10n.feedbackSubject(kindLabel(l10n, draft.kind)),
      body: [
        if (message.isNotEmpty) message,
        if (draft.technical) _facts(l10n, facts),
        if (draft.technical)
          for (final report in reports) _report(l10n, report, facts),
      ].join('\n\n'),
      isEmpty: message.isEmpty && !(draft.technical && reports.isNotEmpty),
    );
  }

  const FeedbackLetter._({
    required this.subject,
    required this.body,
    required this.isEmpty,
  });

  final String subject;
  final String body;

  /// Няма нито съобщение, нито описание на грешка.
  final bool isEmpty;

  /// Над това писмото не се дава на пощата наведнъж. Обща граница няма:
  /// тази е предпазлив избор, около 1900 букви на кирилица.
  static const maxUriLength = 12000;

  /// Адрес за пощата. С [withBody] `false` носи само темата.
  Uri mailto(String address, {bool withBody = true}) {
    // RFC 6068 иска CRLF; интервалът е %20, защото „+“ би останал плюс.
    final text = Uri.encodeComponent(body.replaceAll('\n', '\r\n'));
    return Uri.parse(
      'mailto:${Uri.encodeComponent(address).replaceAll('%40', '@')}'
      '?subject=${Uri.encodeComponent(subject)}${withBody ? '&body=$text' : ''}',
    );
  }

  static String kindLabel(AppLocalizations l10n, FeedbackKind kind) =>
      switch (kind) {
        FeedbackKind.bug => l10n.feedbackKindBug,
        FeedbackKind.idea => l10n.feedbackKindIdea,
        FeedbackKind.question => l10n.feedbackKindQuestion,
      };

  static String _facts(AppLocalizations l10n, DeviceFacts facts) {
    final phone = [?facts.system, ?facts.model].join(', ');
    final language = facts.language == AppLanguage.bulgarian.code
        ? l10n.settingsLanguageBulgarian
        : l10n.settingsLanguageEnglish;
    return [
      'AHC Diary ${facts.version}',
      if (phone.isNotEmpty) phone,
      l10n.feedbackLanguageAndText(language, facts.textPercent),
    ].join('\n');
  }

  static String _report(
    AppLocalizations l10n,
    CrashReport report,
    DeviceFacts now,
  ) => [
    Formats(l10n).fullDate(report.day),
    // Телефонът или версията може да са сменени след грешката.
    if (report.facts != now) _facts(l10n, report.facts),
    report.type,
    ...report.frames,
  ].join('\n');
}
