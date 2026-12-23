// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../../app/l10n.dart';

/// Готовите отговори под свободен текст. В базата е текстът, както е избран,
/// затова се познават на всеки от езиците и се показват на този на екрана.
enum ReadyAnswers {
  form,
  missedReason,
  oxygenStop,

  /// Може повече от един; последният („нищо не забелязах“) е сам.
  oxygenAfter(several: true);

  const ReadyAnswers({this.several = false});

  final bool several;

  List<String> on(AppLocalizations l10n) => switch (this) {
    ReadyAnswers.form => l10n.detailsFormOptions,
    ReadyAnswers.missedReason => l10n.detailsMissedReasonOptions,
    ReadyAnswers.oxygenStop => l10n.detailsOxygenStopOptions,
    ReadyAnswers.oxygenAfter => l10n.detailsOxygenAfterOptions,
  }.split('; ');

  /// Текстове, които вече не се предлагат, като „номер=текст“; номерата са от
  /// нула. Стоят в записи, архиви и на телефони с по-стара версия, затова
  /// остават познати завинаги. При смяна на дума старият текст се добавя тук, на
  /// всеки език.
  String _former(AppLocalizations l10n) => switch (this) {
    ReadyAnswers.oxygenStop => l10n.detailsOxygenStopFormer,
    _ => '',
  };

  /// Един и същ отговор на всички езици, със сегашния и старите текстове.
  Set<String> _same(int index) => {
    for (final locale in AppLocalizations.supportedLocales)
      if (lookupAppLocalizations(locale) case final l10n) ...[
        on(l10n)[index],
        for (final former in _former(l10n).split('; '))
          if (former.startsWith('$index=')) former.substring('$index='.length),
      ],
  };

  /// Дали отговорът е в [text] като цяла част, а не като част от дума.
  bool isIn(String? text, int index) =>
      _whole(_same(index)).hasMatch(text ?? '');

  /// [text] с познатите отговори на езика на [l10n]; останалото е дословно.
  String? translated(AppLocalizations l10n, String? text) {
    if (text == null) return null;
    var result = text;
    for (final (index, answer) in on(l10n).indexed) {
      result = result.replaceAllMapped(
        _whole(_same(index)),
        (match) => '${match[1]}$answer',
      );
    }
    return result;
  }

  /// Добавя или маха отговора; написаното от човека не се пипа и не се мести.
  String? toggled(AppLocalizations l10n, String? text, int index) {
    var result = text?.trim() ?? '';
    if (isIn(result, index)) {
      return _emptyIsNull(_without(result, _same(index)));
    }
    final last = on(l10n).length - 1;
    for (var other = 0; other <= last; other++) {
      // Един отговор замества другия, а „нищо“ не стои до нещо.
      if (!several || index == last || other == last) {
        result = _without(result, _same(other));
      }
    }
    final answer = on(l10n)[index];
    return result.isEmpty ? answer : '$result, $answer';
  }

  static String? _emptyIsNull(String text) => text.isEmpty ? null : text;

  static RegExp _whole(Set<String> answers) => RegExp(
    '(^|, |\\n)(?:${answers.map(RegExp.escape).join('|')})(?=, |\\n|\$)',
  );

  static String _without(String text, Set<String> answers) => text
      .replaceAll(_whole(answers), '')
      .replaceFirst(RegExp(r'^(?:, |\n)'), '');
}
