// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:sodium/sodium_sumo.dart';

import 'video_failure.dart';

// Шифрованото видео: 9 байта заглавна част, после secretstream на парчета.
//
//   DIARYVID | версия u8 | начало на потока 24 | парчета
//
// Заглавната част и името на файла са additional data на първото парче: файл,
// поставен на мястото на друг, не се отваря. Последното парче носи отметка за
// край, затова отрязан файл се открива. Всичко криптографско е от libsodium.

const videoHeader = [0x44, 0x49, 0x41, 0x52, 0x59, 0x56, 0x49, 0x44, 1];
const videoChunkLength = 64 * 1024;
const _tagLength = 17;
const _streamHeaderLength = 24;
const _sealedChunkLength = videoChunkLength + _tagLength;

/// Дължината на шифрованото за видео от [plain] байта.
int sealedVideoLength(int plain) =>
    videoHeader.length +
    _streamHeaderLength +
    plain +
    (plain / videoChunkLength).ceil() * _tagLength;

/// Дължината на видеото в шифрован файл от [sealed] байта; `null`, ако такъв
/// файл не може да има.
int? plainVideoLength(int sealed) {
  final body = sealed - videoHeader.length - _streamHeaderLength;
  if (body <= _tagLength) return null;
  final plain = body - (body / _sealedChunkLength).ceil() * _tagLength;
  return plain > 0 && sealedVideoLength(plain) == sealed ? plain : null;
}

/// Чете [length] байта от [file] на парчета от [size], без целия файл в
/// паметта. По-къс файл е повреден.
Stream<Uint8List> readParts(
  File file, {
  required int length,
  int start = 0,
  int size = videoChunkLength,
}) async* {
  final input = await file.open();
  try {
    await input.setPosition(start);
    for (var left = length; left > 0;) {
      final wanted = left < size ? left : size;
      final part = BytesBuilder(copy: false);
      while (part.length < wanted) {
        final read = await input.read(wanted - part.length);
        if (read.isEmpty) throw const VideoException(VideoProblem.damaged);
        part.add(read);
      }
      left -= wanted;
      yield part.takeBytes();
    }
  } finally {
    await input.close();
  }
}

Uint8List _bound(String name) =>
    Uint8List.fromList([...videoHeader, ...utf8.encode(name)]);

/// Шифрова [parts], които са по [videoChunkLength] байта, без последното.
Stream<Uint8List> sealVideo(
  Sodium sodium,
  SecureKey key,
  Stream<Uint8List> parts,
  String name,
) async* {
  Stream<SecretStreamPlainMessage> messages() async* {
    Uint8List? waiting;
    var first = true;
    SecretStreamPlainMessage message(Uint8List part, {required bool last}) {
      final data = first ? _bound(name) : null;
      first = false;
      return SecretStreamPlainMessage(
        part,
        additionalData: data,
        tag: last
            ? SecretStreamMessageTag.finalPush
            : SecretStreamMessageTag.message,
      );
    }

    await for (final part in parts) {
      if (waiting != null) yield message(waiting, last: false);
      waiting = part;
    }
    if (waiting == null) throw const VideoException(VideoProblem.damaged);
    yield message(waiting, last: true);
  }

  yield Uint8List.fromList(videoHeader);
  final sealed = sodium.crypto.secretStream.pushEx(
    messageStream: messages(),
    key: key,
  );
  await for (final part in sealed) {
    yield part.message;
  }
}

/// Отваря шифрованото видео, което заема [length] байта от [start] в [file].
/// Всяка повреда, подмяна, разместване или отрязване хвърля `damaged`.
Stream<Uint8List> openVideo(
  Sodium sodium,
  SecureKey key,
  File file,
  String name, {
  required int length,
  int start = 0,
}) async* {
  final plain = plainVideoLength(length);
  if (plain == null) throw const VideoException(VideoProblem.damaged);
  final header = videoHeader.length;
  final body = length - header - _streamHeaderLength;
  Stream<SecretStreamCipherMessage> messages() async* {
    final opening = await readParts(
      file,
      start: start,
      length: header + _streamHeaderLength,
    ).first;
    for (final (index, byte) in videoHeader.indexed) {
      if (opening[index] != byte) {
        throw const VideoException(VideoProblem.damaged);
      }
    }
    yield SecretStreamCipherMessage(Uint8List.sublistView(opening, header));
    var first = true;
    await for (final part in readParts(
      file,
      start: start + header + _streamHeaderLength,
      length: body,
      size: _sealedChunkLength,
    )) {
      yield SecretStreamCipherMessage(
        part,
        additionalData: first ? _bound(name) : null,
      );
      first = false;
    }
  }

  final expected = (body / _sealedChunkLength).ceil();
  var count = 0;
  final opened = sodium.crypto.secretStream.pullEx(
    cipherStream: messages(),
    key: key,
  );
  try {
    await for (final part in opened) {
      count++;
      final isFinal = part.tag == SecretStreamMessageTag.finalPush;
      if (isFinal != (count == expected)) {
        throw const VideoException(VideoProblem.damaged);
      }
      yield part.message;
    }
  } on VideoException {
    rethrow;
  } on FileSystemException {
    rethrow;
  } on Object catch (error) {
    throw VideoException(VideoProblem.damaged, error.runtimeType);
  }
  if (count != expected) throw const VideoException(VideoProblem.damaged);
}

/// Пише [parts] в нов файл и го прибира на диска. При грешка файлът се маха.
Future<int> writeParts(File target, Stream<Uint8List> parts) async {
  final output = await target.open(mode: FileMode.writeOnly);
  var length = 0;
  var done = false;
  try {
    await for (final part in parts) {
      await output.writeFrom(part);
      length += part.length;
    }
    await output.flush();
    done = true;
  } finally {
    await output.close();
    if (!done && target.existsSync()) await target.delete();
  }
  return length;
}

/// Ключът в защитена памет само докато трае [action].
Future<T> withVideoKey<T>(
  String keyHex,
  Future<T> Function(Sodium sodium, SecureKey key) action,
) async {
  final sodium = await SodiumSumoInit.init();
  final key = sodium.secureCopy(sodium.hex2bin(keyHex));
  try {
    return await action(sodium, key);
  } finally {
    key.dispose();
  }
}
