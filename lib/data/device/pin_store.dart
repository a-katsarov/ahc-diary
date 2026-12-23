// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sodium/sodium_sumo.dart';

import '../providers.dart';
import 'boot_clock.dart';

/// Едно тайно поле в защитеното хранилище на телефона.
abstract interface class SecretField {
  Future<String?> read();
  Future<void> write(String value);
  Future<void> delete();
}

class SecureSecretField implements SecretField {
  const SecureSecretField(this._name);

  final String _name;

  // Както при ключа на базата: грешка не бива да трие другите тайни.
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false, migrateWithBackup: true),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
      synchronizable: false,
    ),
  );

  @override
  Future<String?> read() => _storage.read(key: _name);

  @override
  Future<void> write(String value) => _storage.write(key: _name, value: value);

  @override
  Future<void> delete() => _storage.delete(key: _name);
}

/// Без телефон няма къде да се пази PIN.
class NoSecretField implements SecretField {
  const NoSecretField();

  @override
  Future<String?> read() async => null;

  @override
  Future<void> write(String value) async => throw UnsupportedError('No store');

  @override
  Future<void> delete() async {}
}

/// Бавният солен хеш. Самият PIN не се пази никъде.
abstract interface class PinHasher {
  Future<String> hash(String pin);
  Future<bool> matches(String hash, String pin);
}

/// Argon2id от libsodium, на отделна нишка. Солта е в самия хеш.
class SodiumPinHasher implements PinHasher {
  const SodiumPinHasher();

  static const _operations = 3;
  static const _memory = 64 * 1024 * 1024;

  @override
  Future<String> hash(String pin) => Isolate.run(() async {
    final sodium = await SodiumSumoInit.init();
    return sodium.crypto.pwhash.str(
      password: pin,
      opsLimit: _operations,
      memLimit: _memory,
    );
  });

  @override
  Future<bool> matches(String hash, String pin) => Isolate.run(() async {
    final sodium = await SodiumSumoInit.init();
    return sodium.crypto.pwhash.strVerify(passwordHash: hash, password: pin);
  });
}

/// PIN кодът на този телефон.
PinStore devicePinStore(DateTime Function() clock) => PinStore(
  Platform.isAndroid || Platform.isIOS
      ? const SecureSecretField('diary_pin')
      : const NoSecretField(),
  const SodiumPinHasher(),
  clock,
  sinceBoot: sinceBoot,
);

final pinStoreProvider = Provider<PinStore>(
  (ref) => devicePinStore(ref.watch(clockProvider)),
);

/// Колко цифри е PIN кодът.
const pinLength = 6;

sealed class PinCheck {
  const PinCheck();
}

class PinCorrect extends PinCheck {
  const PinCorrect();
}

class PinWrong extends PinCheck {
  const PinWrong();
}

/// До [until] нов опит не се приема.
class PinWait extends PinCheck {
  const PinWait(this.until);

  final DateTime until;
}

typedef _Saved = ({
  String hash,
  int failures,
  DateTime? until,

  /// Кога е започнала паузата, от включването на телефона.
  Duration? pausedAt,
});

/// Собственият PIN, когато телефонът няма заключване. Грешните опити само
/// бавят: нищо не се изтрива.
class PinStore {
  const PinStore(
    this._field,
    this._hasher,
    this._clock, {
    this.sinceBoot = _noBootClock,
  });

  static Duration? _noBootClock() => null;

  final SecretField _field;
  final PinHasher _hasher;
  final DateTime Function() _clock;

  /// Часовник, който не се сменя от настройките; `null`, ако го няма.
  final Duration? Function() sinceBoot;

  /// Паузата след поредния грешен опит. Първите четири са без пауза.
  static Duration pauseAfter(int failures) => switch (failures) {
    < 5 => Duration.zero,
    5 => const Duration(seconds: 30),
    6 => const Duration(minutes: 1),
    7 => const Duration(minutes: 5),
    _ => const Duration(minutes: 15),
  };

  Future<bool> exists() async => await _field.read() != null;

  Future<void> save(String pin) async =>
      _write(await _hasher.hash(pin), 0, null);

  Future<void> remove() => _field.delete();

  /// `null`, ако сега може да се опита.
  Future<DateTime?> waitUntil() async {
    final saved = await _read();
    return saved == null ? null : _waitOf(saved);
  }

  Future<DateTime?> _waitOf(_Saved saved) async {
    final (:hash, :failures, :until, :pausedAt) = saved;
    final now = _clock().toUtc();
    if (until == null) return null;
    final running = sinceBoot();
    if (running != null && pausedAt != null && running >= pausedAt) {
      // Часовникът на телефона не участва: нито напред, нито назад.
      final left = pauseAfter(failures) - (running - pausedAt);
      return left > Duration.zero ? now.add(left) : null;
    }
    // Телефонът е рестартиран след началото на паузата.
    if (!until.isAfter(now)) return null;
    final longest = now.add(pauseAfter(failures));
    if (!until.isAfter(longest)) return until;
    // Часовникът е върнат назад: паузата тръгва отначало, не трае с месеци.
    await _write(hash, failures, longest);
    return longest;
  }

  Future<PinCheck> check(String pin) async {
    final saved = await _read();
    if (saved == null) return const PinCorrect();
    final wait = await _waitOf(saved);
    if (wait != null) return PinWait(wait);
    // Опитът се брои преди проверката: спиране по средата не го нулира.
    final failures = saved.failures + 1;
    final pause = pauseAfter(failures);
    final until = pause == Duration.zero ? null : _clock().toUtc().add(pause);
    await _write(saved.hash, failures, until);
    if (await _hasher.matches(saved.hash, pin)) {
      await _write(saved.hash, 0, null);
      return const PinCorrect();
    }
    return until == null ? const PinWrong() : PinWait(until);
  }

  Future<_Saved?> _read() async {
    final text = await _field.read();
    if (text == null) return null;
    final json = jsonDecode(text) as Map;
    return (
      hash: json['hash'] as String,
      failures: json['failures'] as int,
      until: switch (json['until']) {
        final int at => DateTime.fromMillisecondsSinceEpoch(at, isUtc: true),
        _ => null,
      },
      pausedAt: switch (json['pausedAt']) {
        final int at => Duration(milliseconds: at),
        _ => null,
      },
    );
  }

  Future<void> _write(String hash, int failures, DateTime? until) =>
      _field.write(
        jsonEncode({
          'hash': hash,
          'failures': failures,
          'until': ?until?.millisecondsSinceEpoch,
          if (until != null) 'pausedAt': ?sinceBoot()?.inMilliseconds,
        }),
      );
}
