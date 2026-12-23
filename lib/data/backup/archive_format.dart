// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:sodium/sodium_sumo.dart';
import 'package:unorm_dart/unorm_dart.dart' as unorm;

import 'backup_failure.dart';

// Файлът: 64 байта заглавна част, после парчета на secretstream.
//
//   magic 8 | версия u16 | kdf u8 | opslimit u32 | memlimit u64 | сол 16 |
//   шифър u8 | начало на потока 24
//
// Числата са little-endian. Всичко до началото на потока е additional data на
// първото парче, а от самото начало се извежда ключът на потока: промяна на кой
// да е байт се открива. Всичко криптографско е от libsodium.

const archiveFormatVersion = 1;
const archiveHeaderLength = 64;

/// Най-големият файл, който се чете.
const maxArchiveBytes = 64 * 1024 * 1024;

/// Най-много толкова след разархивиране.
const maxPayloadBytes = 128 * 1024 * 1024;

/// За собствена парола; NIST SP 800-63B-4.
const minPasswordLength = 15;

const archiveMagic = [
  0x44,
  0x49,
  0x41,
  0x52,
  0x59,
  0x42,
  0x4b,
  0x00,
]; // DIARYBK\0
const _argon2id13 = 1;
const _secretStreamXChaCha20Poly1305 = 1;
const _saltLength = 16;
const _streamHeaderLength = 24;
const _streamHeaderOffset = archiveHeaderLength - _streamHeaderLength;
const _chunkLength = 64 * 1024;
const _tagLength = 17;
const _keyLength = 32;

/// Колко работа иска паролата.
typedef KdfCost = ({int operations, int memory});

const defaultKdfCost = (operations: 3, memory: 64 * 1024 * 1024);

/// Границите при четене: файл не може да поиска повече памет или време.
const minKdfMemory = 8 * 1024 * 1024;
const maxKdfMemory = 256 * 1024 * 1024;
const maxKdfOperations = 10;

/// Паролата, както влиза в Argon2id: без краищата и в Unicode NFC, за да
/// съвпада кирилицата, въведена на различни телефони.
String normalizePassword(String password) => unorm.nfc(password.trim());

class ArchiveHeader {
  const ArchiveHeader({required this.cost, required this.salt});

  /// Проверява всичко, преди да е започнала каквато и да е работа.
  factory ArchiveHeader.parse(Uint8List file) {
    if (file.length < archiveMagic.length + 2) {
      throw const BackupException(BackupProblem.notBackup);
    }
    for (final (index, byte) in archiveMagic.indexed) {
      if (file[index] != byte) {
        throw const BackupException(BackupProblem.notBackup);
      }
    }
    final data = ByteData.sublistView(file);
    final version = data.getUint16(8, Endian.little);
    if (version > archiveFormatVersion) {
      throw const BackupException(BackupProblem.newerVersion);
    }
    if (version == 0 || file.length < archiveHeaderLength) {
      throw const BackupException(BackupProblem.cannotOpen);
    }
    final operations = data.getUint32(11, Endian.little);
    // Горната половина се чете отделно: u64 може да излезе отрицателно.
    final memoryHigh = data.getUint32(19, Endian.little);
    final memory = data.getUint32(15, Endian.little);
    if (data.getUint8(10) != _argon2id13 ||
        data.getUint8(39) != _secretStreamXChaCha20Poly1305 ||
        operations < 1 ||
        operations > maxKdfOperations ||
        memoryHigh != 0 ||
        memory < minKdfMemory ||
        memory > maxKdfMemory) {
      throw const BackupException(BackupProblem.cannotOpen);
    }
    return ArchiveHeader(
      cost: (operations: operations, memory: memory),
      salt: file.sublist(23, 23 + _saltLength),
    );
  }

  final KdfCost cost;
  final Uint8List salt;

  /// Без началото на потока, което идва от libsodium.
  Uint8List toBytes() {
    final bytes = Uint8List(_streamHeaderOffset);
    final data = ByteData.sublistView(bytes);
    bytes.setAll(0, archiveMagic);
    data
      ..setUint16(8, archiveFormatVersion, Endian.little)
      ..setUint8(10, _argon2id13)
      ..setUint32(11, cost.operations, Endian.little)
      ..setUint32(15, cost.memory, Endian.little)
      ..setUint32(19, 0, Endian.little);
    bytes.setAll(23, salt);
    data.setUint8(39, _secretStreamXChaCha20Poly1305);
    return bytes;
  }
}

/// Шифрова [payload] с парола. Тежко е: вика се извън главния isolate.
Future<Uint8List> sealArchive(
  Object payload,
  String password, {
  KdfCost cost = defaultKdfCost,
}) async {
  final sodium = await SodiumSumoInit.init();
  final plain = _compress(payload);
  final salt = sodium.randombytes.buf(_saltLength);
  final key = _deriveKey(sodium, password, salt, cost);
  try {
    final sealed = await _seal(
      sodium,
      key,
      plain,
      ArchiveHeader(cost: cost, salt: salt).toBytes(),
    );
    if (sealed.length > maxArchiveBytes) {
      throw const BackupException(BackupProblem.tooLarge);
    }
    // Архив, който не се отваря, е по-лош от липсващ: проверява се веднага.
    final opened = await _open(
      sodium,
      key,
      Uint8List.sublistView(sealed, 0, _streamHeaderOffset),
      Uint8List.sublistView(sealed, _streamHeaderOffset),
    );
    if (!sodium.memcmp(opened, plain)) {
      throw const BackupException(BackupProblem.cannotCreate);
    }
    return sealed;
  } finally {
    key.dispose();
  }
}

final _anyDash = RegExp('[\u2010-\u2015\u2212]');
final _separators = RegExp(r'[\s_-]+');

/// Паролата, както е въведена, и какво може да е искал да напише родителят:
/// клавиатурата слага главна буква, дълго тире или интервал.
List<String> passwordVariants(String password) {
  final plain = normalizePassword(password).replaceAll(_anyDash, '-');
  return {
    normalizePassword(password),
    plain,
    plain.toLowerCase(),
    plain.toLowerCase().replaceAll(_separators, '-'),
  }.toList();
}

/// Отваря архив. Тежко е: вика се извън главния isolate.
Future<Object?> openArchive(Uint8List file, String password) async {
  final variants = passwordVariants(password);
  for (final variant in variants) {
    try {
      return await _openWith(file, variant);
    } on BackupException catch (error) {
      if (error.problem != BackupProblem.cannotOpen ||
          variant == variants.last) {
        rethrow;
      }
    }
  }
  throw const BackupException(BackupProblem.cannotOpen);
}

Future<Object?> _openWith(Uint8List file, String password) async {
  if (file.length > maxArchiveBytes) {
    throw const BackupException(BackupProblem.tooLarge);
  }
  final header = ArchiveHeader.parse(file);
  final sodium = await SodiumSumoInit.init();
  final key = _deriveKey(sodium, password, header.salt, header.cost);
  final Uint8List plain;
  try {
    plain = await _open(
      sodium,
      key,
      Uint8List.sublistView(file, 0, _streamHeaderOffset),
      Uint8List.sublistView(file, _streamHeaderOffset),
    );
  } finally {
    key.dispose();
  }
  return _decompress(plain);
}

/// Шифрова копието за отмяна с подключ от ключа на базата [databaseKey].
Future<Uint8List> sealLocal(Object payload, String databaseKey) =>
    _withLocalKey(
      databaseKey,
      (sodium, key) => _seal(sodium, key, _compress(payload), Uint8List(0)),
    );

Future<Object?> openLocal(Uint8List file, String databaseKey) => _withLocalKey(
  databaseKey,
  (sodium, key) async =>
      _decompress(await _open(sodium, key, Uint8List(0), file)),
);

Future<T> _withLocalKey<T>(
  String databaseKey,
  Future<T> Function(SodiumSumo sodium, SecureKey key) action,
) async {
  final sodium = await SodiumSumoInit.init();
  final master = sodium.secureCopy(sodium.hex2bin(databaseKey));
  final key = sodium.crypto.kdf.deriveFromKey(
    masterKey: master,
    context: 'undocopy',
    subkeyId: BigInt.one,
    subkeyLen: _keyLength,
  );
  try {
    return await action(sodium, key);
  } finally {
    key.dispose();
    master.dispose();
  }
}

SecureKey _deriveKey(
  SodiumSumo sodium,
  String password,
  Uint8List salt,
  KdfCost cost,
) => sodium.crypto.pwhash.callRaw(
  outLen: _keyLength,
  password: Int8List.fromList(utf8.encode(normalizePassword(password))),
  salt: salt,
  opsLimit: cost.operations,
  memLimit: cost.memory,
  alg: CryptoPwhashAlgorithm.argon2id13,
);

/// Връща [header], началото на потока и парчетата. [header] е защитен.
Future<Uint8List> _seal(
  Sodium sodium,
  SecureKey key,
  Uint8List plain,
  Uint8List header,
) async {
  Iterable<SecretStreamPlainMessage> messages() sync* {
    for (var start = 0; ; start += _chunkLength) {
      final last = start + _chunkLength >= plain.length;
      yield SecretStreamPlainMessage(
        Uint8List.sublistView(
          plain,
          start,
          last ? plain.length : start + _chunkLength,
        ),
        additionalData: start == 0 && header.isNotEmpty ? header : null,
        tag: last
            ? SecretStreamMessageTag.finalPush
            : SecretStreamMessageTag.message,
      );
      if (last) return;
    }
  }

  final result = BytesBuilder(copy: false)..add(header);
  final cipher = sodium.crypto.secretStream.pushEx(
    messageStream: Stream.fromIterable(messages()),
    key: key,
  );
  await for (final part in cipher) {
    result.add(part.message);
  }
  return result.takeBytes();
}

/// Отваря поток, който започва с началото си. Всяка повреда, подмяна,
/// разместване, отрязване или добавка в края дава една и съща грешка.
Future<Uint8List> _open(
  Sodium sodium,
  SecureKey key,
  Uint8List header,
  Uint8List stream,
) async {
  const sealedChunk = _chunkLength + _tagLength;
  final body = stream.length - _streamHeaderLength;
  if (body < _tagLength) throw const BackupException(BackupProblem.cannotOpen);
  Stream<SecretStreamCipherMessage> chunks() async* {
    yield SecretStreamCipherMessage(
      Uint8List.sublistView(stream, 0, _streamHeaderLength),
    );
    for (var start = 0; start < body; start += sealedChunk) {
      final end = start + sealedChunk < body ? start + sealedChunk : body;
      if (end - start < _tagLength) {
        throw const BackupException(BackupProblem.cannotOpen);
      }
      yield SecretStreamCipherMessage(
        Uint8List.sublistView(
          stream,
          _streamHeaderLength + start,
          _streamHeaderLength + end,
        ),
        additionalData: start == 0 && header.isNotEmpty ? header : null,
      );
    }
  }

  final expected = (body / sealedChunk).ceil();
  final result = BytesBuilder(copy: false);
  var count = 0;
  try {
    final opened = sodium.crypto.secretStream.pullEx(
      cipherStream: chunks(),
      key: key,
    );
    await for (final chunk in opened) {
      count++;
      final isFinal = chunk.tag == SecretStreamMessageTag.finalPush;
      if (isFinal != (count == expected)) {
        throw const BackupException(BackupProblem.cannotOpen);
      }
      result.add(chunk.message);
    }
  } on Object {
    throw const BackupException(BackupProblem.cannotOpen);
  }
  if (count != expected) throw const BackupException(BackupProblem.cannotOpen);
  return result.takeBytes();
}

Uint8List _compress(Object payload) {
  final text = JsonUtf8Encoder().convert(payload);
  if (text.length > maxPayloadBytes) {
    throw const BackupException(BackupProblem.tooLarge);
  }
  return Uint8List.fromList(gzip.encode(text));
}

Object? _decompress(Uint8List plain) {
  final sink = _LimitedSink(maxPayloadBytes);
  try {
    gzip.decoder.startChunkedConversion(sink)
      ..add(plain)
      ..close();
    return utf8.decoder.fuse(json.decoder).convert(sink.takeBytes());
  } on BackupException {
    rethrow;
  } on Object {
    throw const BackupException(BackupProblem.invalidContent, 'not JSON');
  }
}

/// Спира разархивирането, преди да е изяло паметта.
class _LimitedSink implements Sink<List<int>> {
  _LimitedSink(this.limit);

  final int limit;
  final _bytes = BytesBuilder(copy: false);

  @override
  void add(List<int> data) {
    if (_bytes.length + data.length > limit) {
      throw const BackupException(BackupProblem.tooLarge);
    }
    _bytes.add(data);
  }

  @override
  void close() {}

  Uint8List takeBytes() => _bytes.takeBytes();
}
