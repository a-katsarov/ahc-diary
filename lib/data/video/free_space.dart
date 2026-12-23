// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

/// Свободното място там, където е [directory], в байтове. `null` значи, че не
/// може да се разбере; тогава не се предупреждава.
///
/// Dart няма такава функция, а statvfs е в системната библиотека и на Android,
/// и на iOS: така не е нужен още един пакет.
int? freeSpace(Directory directory) {
  // На 32-битов Android полетата са подредени другояче.
  if (sizeOf<IntPtr>() != 8) return null;
  try {
    final statvfs = DynamicLibrary.process()
        .lookupFunction<
          Int32 Function(Pointer<Utf8>, Pointer<Uint8>),
          int Function(Pointer<Utf8>, Pointer<Uint8>)
        >('statvfs');
    return using((arena) {
      // Структурата е до 112 байта; запасът е за всеки случай.
      final result = arena<Uint8>(512);
      if (statvfs(directory.path.toNativeUtf8(allocator: arena), result) != 0) {
        return null;
      }
      final fragment = (result + 8).cast<Uint64>().value;
      // bsize, frsize, blocks, bfree, bavail: броячите на Apple са 32-битови.
      final available = Platform.isIOS || Platform.isMacOS
          ? (result + 24).cast<Uint32>().value
          : (result + 32).cast<Uint64>().value;
      return fragment * available;
    });
  } on Object {
    return null;
  }
}
