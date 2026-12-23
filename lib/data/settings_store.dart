// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// Настройките на това устройство в малък JSON файл.
///
/// Извън базата са, защото екранът за неуспешно отваряне трябва да знае езика.
/// Файлът не е шифрован. В него има език, тема, напомняния, заключване, номер за
/// спешна помощ, името на този, който въвежда, вътрешните номера на телефона и
/// на избраното дете, кога е правен архив и докога са внесени записите от друг
/// телефон. Имена на деца и здравни записи тук не се пишат: за тях е базата, а
/// за дребни стойности е `localValuesProvider`.
class SettingsStore {
  SettingsStore._(this._file, this._values);

  /// За тестове: без файл.
  SettingsStore.inMemory([Map<String, Object?> values = const {}])
    : this._(null, {...values});

  static const fileName = 'settings.json';

  /// Тук е отваряна база с дете или пациент. Без файла ѝ не се започва
  /// мълчаливо нов дневник.
  static const diaryKey = 'app.hasDiary';

  /// Дневникът е започнат наново, а на телефона може да има видеа от стария.
  /// Докато е тук, файл без запис не се трие без въпрос.
  static const unlinkedVideosKey = 'video.keepsUnlinked';

  static Future<SettingsStore> load(Directory directory) async {
    await directory.create(recursive: true);
    final file = File(p.join(directory.path, fileName));
    var values = <String, Object?>{};
    if (file.existsSync()) {
      try {
        values = (jsonDecode(await file.readAsString()) as Map)
            .cast<String, Object?>();
      } on Object {
        // Повреден файл не бива да спира приложението. Копието остава до
        // първия успешен запис: дотогава то е следата, че дневник е имало.
        await file.rename(_copyOf(file).path);
      }
    }
    // Какво е имало в повредения, не се знае: приема се, че е воден дневник.
    // Ако базата е на мястото си, при отварянето белегът се поправя.
    if (_copyOf(file).existsSync()) {
      values
        ..putIfAbsent(diaryKey, () => true)
        ..putIfAbsent(unlinkedVideosKey, () => true);
    }
    return SettingsStore._(file, values);
  }

  final File? _file;
  final Map<String, Object?> _values;
  Future<void> _pending = Future.value();

  /// Копието от повреден файл още може да е там.
  bool _mayHaveCopy = true;

  /// Приключва, когато всичко подадено досега е на диска.
  Future<void> get saved => _pending;

  T? get<T>(String key) => switch (_values[key]) {
    final T value => value,
    _ => null,
  };

  /// Пази проста JSON стойност; `null` я премахва.
  Future<void> set(String key, Object? value) {
    if (value == null) {
      _values.remove(key);
    } else {
      _values[key] = value;
    }
    final file = _file;
    if (file == null) return Future.value();
    final content = jsonEncode(_values);
    // Записите са един след друг, а подмяната на файла е наведнъж.
    return _pending = _pending.catchError((_) {}).then((_) async {
      final temporary = File('${file.path}.tmp');
      await temporary.writeAsString(content, flush: true);
      await temporary.rename(file.path);
      await _removeCopy();
    });
  }

  static File _copyOf(File file) => File('${file.path}.bad');

  Future<void> _removeCopy() async {
    if (!_mayHaveCopy) return;
    _mayHaveCopy = false;
    try {
      final copy = _copyOf(_file!);
      if (copy.existsSync()) await copy.delete();
    } on Object {
      // Новите настройки са записани; копието ще се махне следващия път.
    }
  }
}
