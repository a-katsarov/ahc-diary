// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _read(String path) => File(path).readAsStringSync();

/// Правила за кода на телефона, които тук не могат да се изпълнят. Логиката на
/// опашката се проверява в android/app/src/test и ios/RunnerTests.
void main() {
  const kotlin = 'android/app/src/main/kotlin/org/ahcbg/diary';
  const swift = 'ios/QuickRecordWidget';

  test('плочката и контролът никога не отменят', () {
    expect(_read('$kotlin/QuickRecordTile.kt'), isNot(contains('.undo(')));
    final toggle = _read('$swift/QuickRecordIntents.swift')
        .split('struct QuickToggleIntent')
        .last;
    expect(toggle, isNot(contains('.undo(')));
  });

  test('плочката е активна, но не се обновява отвън', () {
    expect(
      _read('android/app/src/main/AndroidManifest.xml'),
      matches(RegExp(r'quicksettings\.ACTIVE_TILE"\s*android:value="true"')),
    );
    for (final file in Directory(kotlin).listSync().whereType<File>()) {
      final code = file.readAsLinesSync().where(
        (line) => !line.trimLeft().startsWith(RegExp(r'\*|//|/\*')),
      );
      // Провалена връзка след тази молба губи следващото докосване.
      expect(code.join(), isNot(contains('requestListeningState')));
    }
    expect(
      _read('$kotlin/QuickRecordTile.kt'),
      contains('override fun onTileAdded() = show('),
    );
  });

  test('плочката не се обновява преди докосването: то би се изгубило', () {
    final listening = _read('$kotlin/QuickRecordTile.kt')
        .split('override fun onStartListening() {')
        .last
        .split('}')
        .first;
    expect(listening, contains('postDelayed(idle'));
    expect(listening, isNot(contains('show(')));
    expect(listening, isNot(contains('updateTile')));
  });

  test('остаряла плочка не спира родителя: заглавието винаги кани', () {
    final tile = _read('$kotlin/QuickRecordTile.kt');
    expect(
      tile,
      allOf(
        contains('val title = text.getString(R.string.quick_record_episode)'),
        // След докосване „Записано“ стои и при няколко профила.
        contains('write(tile, saved, text.quickRecordLabel('),
        // После не остава нито час, нито профил: биха остарели.
        contains('} else {\n            write(tile, title, null)\n        }'),
      ),
    );
    expect(tile, isNot(contains('STATE_UNAVAILABLE')));
  });

  test('сроковете са едни и същи на трите езика', () {
    expect(
      _read('$kotlin/QuickRecordStore.kt'),
      allOf(
        contains('SAME_EPISODE_MS = 60 * 60_000L'),
        contains('UNDO_MS = 5 * 60_000L'),
        contains('DOUBLE_TAP_MS = 3_000L'),
      ),
    );
    expect(
      _read('$swift/QuickRecordStore.swift'),
      allOf(
        contains('sameEpisode: TimeInterval = 60 * 60\n'),
        contains('undoTime: Int64 = 5 * 60_000'),
        contains('doubleTap: TimeInterval = 3\n'),
      ),
    );
    expect(
      _read('lib/features/quick_record/quick_record_transfer.dart'),
      allOf(
        contains('quickUndoWindow = Duration(minutes: 5)'),
        contains('quickSameEpisode = Duration(hours: 1)'),
      ),
    );
  });

  test('iPhone: малкият widget е без „Дневен запис“ и казва за грешка', () {
    final widget = _read('$swift/QuickRecordWidget.swift');
    expect(
      widget,
      matches(
        RegExp(
          r'if family != \.systemSmall \{\s*Link\(destination: QuickLink\.daily\)',
        ),
      ),
    );
    expect('QuickLink.daily'.allMatches(widget), hasLength(1));
    expect(widget, contains(r'\.widgetRenderingMode'));
    expect(widget, contains('text("failed")'));
    expect(
      _read('$swift/QuickRecordControl.swift'),
      contains('text("failed")'),
    );
  });

  test('надписите на телефона ги има на двата езика', () {
    Set<String> keys(String path, RegExp key) => {
      for (final match in key.allMatches(_read(path))) match[1]!,
    };
    final android = RegExp(r'<string name="(\w+)"');
    const res = 'android/app/src/main/res';
    expect(
      keys('$res/values-bg/quick_record_strings.xml', android),
      keys('$res/values/quick_record_strings.xml', android),
    );
    final apple = RegExp(r'^"(\w+)" =', multiLine: true);
    final english = keys('$swift/en.lproj/QuickRecord.strings', apple);
    expect(keys('$swift/bg.lproj/QuickRecord.strings', apple), english);
    for (final file in Directory(swift).listSync().whereType<File>()) {
      if (!file.path.endsWith('.swift')) continue;
      expect(english, containsAll(keys(file.path, RegExp(r'text\("(\w+)"'))));
    }
  });

  test('„Не е записано“ има и за „Нов пристъп“', () {
    final running = _read('$kotlin/QuickRecordWidget.kt')
        .split('private fun runningCell(')
        .last;
    expect(running, contains('R.string.quick_record_failed'));
    final lock = _read('$swift/QuickRecordWidget.swift')
        .split('private var rectangular')
        .last
        .split('// MARK:')
        .first;
    expect('entry.failed'.allMatches(lock).length, greaterThanOrEqualTo(2));
  });

  test('iPhone: контролът се обновява, щом изтече часът', () {
    final widget = _read('$swift/QuickRecordWidget.swift');
    expect(widget, contains('reloadQuickControls()'));
    expect(widget, contains('.after('));
  });
}
