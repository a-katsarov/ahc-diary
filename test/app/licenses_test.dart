// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:ahc_diary/main.dart' as app;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('бележките за SQLite са от сегашния изходен код', () {
    final source = File('third_party/sqlite3mc/sqlite3mc_amalgamation.c')
        .readAsStringSync();
    final notices = File('assets/licenses/sqlite3mc_parts.txt')
        .readAsStringSync()
        .split('-' * 40)
        .skip(1);
    expect(notices, hasLength(8));
    for (final notice in notices) {
      // Първият ред е наше заглавие.
      for (final line in notice.trim().split('\n').skip(1)) {
        // Без `contains` на matcher: той би отпечатал целия файл.
        expect(source.contains(line.trim()), isTrue, reason: line);
      }
    }
  });

  testWidgets('лицензите на библиотеките от Gradle са в приложението', (
    tester,
  ) async {
    app.registerLicenses();
    final texts = <String, String>{};
    await tester.runAsync(() async {
      await for (final entry in LicenseRegistry.licenses) {
        final text = [for (final p in entry.paragraphs) p.text].join(' ');
        for (final package in entry.packages) {
          texts[package] = '${texts[package] ?? ''} $text';
        }
      }
    });
    final desugar = texts['desugar_jdk_libs']!;
    expect(desugar, contains('GNU GENERAL PUBLIC LICENSE'));
    expect(desugar, contains('"CLASSPATH" EXCEPTION TO THE GPL'));
    expect(desugar, contains('https://github.com/google/desugar_jdk_libs'));
    final protobuf = texts['Protocol Buffers']!;
    expect(protobuf, contains('Neither the name of Google Inc.'));
    expect(protobuf, contains('Copyright 2008 Google Inc.'));
    for (final package in [
      'AndroidX',
      'Media3',
      'Gson',
      'Tink',
      'Guava',
      'Kotlin',
      'ReLinker',
      'JSpecify',
      'Error Prone annotations',
      'JSR 305 annotations',
      'JetBrains annotations',
    ]) {
      expect(texts[package], contains('Apache License'), reason: package);
    }
    final parts = texts['SQLite3 Multiple Ciphers: other parts']!;
    for (final name in [
      'Olivier Gay',
      'Jack Lloyd',
      'Thomas Pornin',
      'Daniel Dinu',
      'Martin Raiber',
      'Frank Denis',
      'Redistributions in binary form must reproduce',
    ]) {
      expect(parts, contains(name));
    }
    expect(texts['AHC Diary'], contains('GNU GENERAL PUBLIC LICENSE'));
  });
}
