// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _arb(String language) =>
    jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
        as Map<String, Object?>;

Iterable<String> _keys(Map<String, Object?> arb) =>
    arb.keys.where((key) => !key.startsWith('@'));

/// Имената на променливите са в описанието на ключа в английския файл. От
/// текста не личи: `{episode}` в множествено число е дума, а не променлива.
Iterable<String> _placeholders(Map<String, Object?> english, String key) =>
    switch (english['@$key']) {
      {'placeholders': final Map<String, Object?> names} => names.keys,
      _ => const [],
    };

void main() {
  final english = _arb('en');
  final bulgarian = _arb('bg');
  final cyrillic = RegExp('[А-Яа-я]');

  test('двата езика имат едни и същи ключове и нито един празен', () {
    expect(_keys(bulgarian).toSet(), _keys(english).toSet());
    for (final arb in [english, bulgarian]) {
      for (final key in _keys(arb)) {
        expect('${arb[key]}'.trim(), isNotEmpty, reason: key);
      }
    }
  });

  test('променливите са еднакви в двата езика', () {
    for (final key in _keys(english)) {
      for (final name in _placeholders(english, key)) {
        final used = RegExp('\\{$name[,}]');
        expect('${english[key]}', contains(used), reason: key);
        expect('${bulgarian[key]}', contains(used), reason: key);
      }
    }
  });

  test('няма забравен български текст в английския и обратно', () {
    // Имената на езиците стоят на собствения си език.
    const ownName = {'settingsLanguageBulgarian', 'settingsLanguageEnglish'};
    // Еднакви по смисъл и в двата езика.
    const international = {
      'enumUnitMg',
      'enumUnitMl',
      'enumUnitMcg',
      'enumUnitG',
      'enumUnitIu',
      'dayLanesItem',
      'quickRecordButtonChildItem',
      'quickRecordWhen',
      'dayStatusWho',
      'detailsLine',
      'settingsNoticeOnDay',
      // Само номерът: на заключения екран няма съществително.
      'quickRecordChildNumber',
    };
    for (final key in _keys(english)) {
      if (ownName.contains(key)) continue;
      expect('${english[key]}', isNot(contains(cyrillic)), reason: key);
      if (international.contains(key)) continue;
      expect('${bulgarian[key]}', contains(cyrillic), reason: key);
    }
  });

  test('всеки ключ започва с представката на функция', () {
    final prefix = RegExp(
      '^(app|nav|common|format|today|episode|daily|treatment|reports|'
      'emergency|backup|more|quickRecord|settings|setup|feedback|child|database|body|day|enum|'
      'video|doctor|details)[A-Z]',
    );
    for (final key in _keys(english)) {
      expect(key, matches(prefix));
    }
  });

  test('няма видим текст извън ARB файловете', () {
    final literal = RegExp(r'''(['"])(?:(?!\1).)*[А-Яа-я](?:(?!\1).)*\1''');
    final directText = RegExp(
      r'''(Text\(|label:|title:|tooltip:|hint:|body:|labelText:|semanticLabel:)\s*(const )?['"][A-Za-z]''',
    );
    final sources = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && !f.path.contains('/l10n/'));
    expect(sources, isNotEmpty);
    for (final file in sources) {
      final lines = file.readAsLinesSync();
      for (final (index, line) in lines.indexed) {
        final code = line.replaceFirst(RegExp(r'\s*//.*$'), '');
        final where = '${file.path}:${index + 1}';
        expect(literal.hasMatch(code), isFalse, reason: where);
        expect(directText.hasMatch(code), isFalse, reason: where);
      }
    }
  });
}
