// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:isolate';

import 'package:ahc_diary/data/db/open_database.dart';
import 'package:flutter_test/flutter_test.dart';

/// Isolate като този на базата, в който грешка остава необработена.
Future<void> _failing(bool quiet) async {
  silenceDatabaseIsolate(quiet: quiet);
  await Future<void>.delayed(Duration.zero);
  throw StateError('Измислена');
}

void main() {
  // Самият печат от системата не може да се улови в тест. Проверява се това,
  // че заглушеният isolate завършва както преди и не остава да виси.
  test('заглушеният isolate на базата пак спира при грешка', () async {
    final errors = ReceivePort(), exit = ReceivePort();
    await Isolate.spawn(
      _failing,
      true,
      onError: errors.sendPort,
      onExit: exit.sendPort,
    );
    final [error, _] = await errors.first as List;
    expect(error, contains('Измислена'));
    await exit.first.timeout(const Duration(seconds: 5));
  });
}
