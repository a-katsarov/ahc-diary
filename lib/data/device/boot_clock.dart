// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

final class _TimeSpec extends Struct {
  @Long()
  external int seconds;

  @Long()
  external int nanoseconds;
}

/// Времето от включването на телефона, и докато спи. Не се мести с часовника,
/// затова смяна на часа не съкращава паузата при грешен PIN. `null`, където
/// системата го няма.
Duration? sinceBoot() {
  // CLOCK_BOOTTIME на Linux и Android, CLOCK_MONOTONIC_RAW при Apple.
  final id = Platform.isAndroid || Platform.isLinux
      ? 7
      : Platform.isIOS || Platform.isMacOS
      ? 4
      : null;
  if (id == null) return null;
  try {
    final read = DynamicLibrary.process()
        .lookupFunction<
          Int32 Function(Int32, Pointer<_TimeSpec>),
          int Function(int, Pointer<_TimeSpec>)
        >('clock_gettime');
    final time = calloc<_TimeSpec>();
    try {
      if (read(id, time) != 0) return null;
      return Duration(
        seconds: time.ref.seconds,
        microseconds: time.ref.nanoseconds ~/ 1000,
      );
    } finally {
      calloc.free(time);
    }
  } on Object {
    return null;
  }
}
