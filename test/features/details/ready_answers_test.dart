// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/features/details/ready_answers.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';

/// Замразените текстове, по номера на отговора: всичко, което някога е
/// предлагано. В базата и архива стои самият текст, затова оттук не се трие и
/// нищо не се поправя, само се добавя.
///
/// Сменена дума: новият текст се добавя тук до стария, а старият и в ключа,
/// който чете `ReadyAnswers._former`. Нов отговор: нов ред тук.
const _frozen = <ReadyAnswers, List<Set<String>>>{
  ReadyAnswers.form: [
    {'таблетки', 'tablets'},
    {'капсули', 'capsules'},
    {'капки', 'drops'},
    {'разтвор', 'solution'},
    {'масло', 'oil'},
    {'прах', 'powder'},
  ],
  ReadyAnswers.missedReason: [
    {'забравихме', 'we forgot'},
    {'отказа', 'refused'},
    {'повръщаше', 'was vomiting'},
    {'спеше', 'was asleep'},
    {'имаше пристъп', 'had an episode'},
    {'свърши', 'ran out'},
    {'лекарят каза', "doctor's advice"},
  ],
  ReadyAnswers.oxygenStop: [
    {'пристъпът свърши', 'the episode ended'},
    {
      'маската не се търпеше',
      'the mask could not be tolerated',
      'детето не търпеше маската',
      'the child could not bear the mask',
    },
    {'кислородът свърши', 'the oxygen ran out'},
  ],
  ReadyAnswers.oxygenAfter: [
    {'суха уста или нос', 'dry mouth or nose'},
    {'дразнене на кожата', 'skin irritation'},
    {'кашлица', 'cough'},
    {'запушен нос', 'blocked nose'},
    {'гадене', 'nausea'},
    {'промяна в дишането', 'change in breathing'},
    {'сънливост', 'sleepiness'},
    {'нищо не забелязах', 'I noticed nothing'},
  ],
};

void main() {
  final languages = [
    for (final locale in AppLocalizations.supportedLocales)
      lookupAppLocalizations(locale),
  ];

  for (final answers in ReadyAnswers.values) {
    test('${answers.name}: всеки предлаган някога текст се превежда', () {
      for (final (index, texts) in _frozen[answers]!.indexed) {
        for (final text in texts) {
          for (final l10n in languages) {
            expect(
              answers.translated(l10n, text),
              answers.on(l10n)[index],
              reason:
                  '„$text“ е в стари записи. Ако думата е сменена, '
                  'старият текст се добавя в ReadyAnswers._former.',
            );
          }
        }
      }
    });

    test('${answers.name}: сегашните текстове са замразени', () {
      for (final l10n in languages) {
        final now = answers.on(l10n);
        expect(now, hasLength(_frozen[answers]!.length));
        for (final (index, text) in now.indexed) {
          expect(
            _frozen[answers]![index],
            contains(text),
            reason: 'Новият текст се добавя в _frozen, без да се трие старият.',
          );
        }
      }
    });

    test('${answers.name}: един текст значи само един отговор', () {
      final all = [for (final texts in _frozen[answers]!) ...texts];
      expect(all.toSet(), hasLength(all.length));
    });
  }

  test('старият текст за маската: познат, преведен и се маха', () {
    final bg = lookupAppLocalizations(const Locale('bg'));
    final en = lookupAppLocalizations(const Locale('en'));
    const answers = ReadyAnswers.oxygenStop;
    const old = 'детето не търпеше маската';
    expect(answers.isIn(old, 1), isTrue);
    expect(answers.translated(bg, old), 'маската не се търпеше');
    expect(
      answers.translated(en, 'мое, $old'),
      'мое, the mask could not be tolerated',
    );
    expect(answers.toggled(bg, old, 1), isNull);
    // Нов избор го замества, вместо да застане до него.
    expect(answers.toggled(bg, old, 0), 'пристъпът свърши');
  });
}
