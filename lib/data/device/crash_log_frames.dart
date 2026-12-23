// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

// Какво от една грешка може да се запази. Списъкът е на позволеното: взима се
// само това, което прилича на име на клас, функция или файл с код. Съобщението
// на грешката не се чете изобщо, защото в него може да има данни от дневника.

const maxFrames = 20;
const _maxStackText = 64 * 1024;

final _typeName = RegExp(r'^[A-Za-z_$][\w$<>, ?]{0,79}$');

const _part =
    r'(?:<anonymous closure>|<fn>|\[\]=?|==|[<>]=?|[-+*/%~&|^]'
    r'|[\w$&|]+)';
final _frame = RegExp(
  '^#(\\d{1,5})\\s+((?:new )?$_part(?:\\.$_part)*) '
  r'\((package:[\w.]+|dart:[\w-]+)/(?:[\w.-]+/)*([\w.-]+\.dart)'
  r'(?::(\d{1,7}))?(?::\d{1,7})?\)$',
);

/// Типът на грешката, без нейното съобщение.
String errorType(Object error) => safeType('${error.runtimeType}');

String safeType(String name) => _typeName.hasMatch(name) ? name : 'Error';

/// Първите редове от стека във вида `#0 Клас.функция (файл.dart:84)`.
/// Ред, който не е точно такъв, се пропуска.
List<String> safeFrames(StackTrace? stack) {
  if (stack == null) return const [];
  var text = '$stack';
  if (text.length > _maxStackText) text = text.substring(0, _maxStackText);
  final frames = <String>[];
  for (final line in text.split('\n')) {
    if (frames.length == maxFrames) break;
    final match = _frame.firstMatch(line.trimRight());
    if (match == null) continue;
    final package = match[3]!;
    final frame =
        '#${match[1]} ${_short(match[2]!, 90)} '
        '(${package == 'package:ahc_diary' ? '' : '$package/'}'
        '${_short(match[4]!, 60)}${match[5] == null ? '' : ':${match[5]}'})';
    frames.add(frame);
  }
  return frames;
}

String _short(String text, int length) =>
    text.length <= length ? text : text.substring(0, length);
