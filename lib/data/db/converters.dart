// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';

/// Момент в UTC като милисекунди от 1970 г.
class UtcConverter extends TypeConverter<DateTime, int> {
  const UtcConverter();

  @override
  DateTime fromSql(int fromDb) =>
      DateTime.fromMillisecondsSinceEpoch(fromDb, isUtc: true);

  @override
  int toSql(DateTime value) => value.toUtc().millisecondsSinceEpoch;
}

/// `ГГГГ-ММ-ДД`: подрежда се правилно и като текст.
class DayConverter extends TypeConverter<Day, String> {
  const DayConverter();

  @override
  Day fromSql(String fromDb) => Day.parse(fromDb);

  @override
  String toSql(Day value) => value.iso;
}

class ClockTimeConverter extends TypeConverter<ClockTime, String> {
  const ClockTimeConverter();

  @override
  ClockTime fromSql(String fromDb) => ClockTime.parse(fromDb);

  @override
  String toSql(ClockTime value) => value.toString();
}

class ClockTimesConverter extends TypeConverter<List<ClockTime>, String> {
  const ClockTimesConverter();

  @override
  List<ClockTime> fromSql(String fromDb) => [
    for (final text in jsonDecode(fromDb) as List) ClockTime.parse('$text'),
  ];

  @override
  String toSql(List<ClockTime> value) =>
      jsonEncode([for (final time in value) time.toString()]);
}

class StringsConverter extends TypeConverter<List<String>, String> {
  const StringsConverter();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

/// `[{"name": "…", "phone": "…"}]`, в реда на въвеждане.
class ContactsConverter extends TypeConverter<List<EmergencyContact>, String> {
  const ContactsConverter();

  @override
  List<EmergencyContact> fromSql(String fromDb) => [
    for (final contact in (jsonDecode(fromDb) as List).cast<Map>())
      EmergencyContact(
        name: contact['name'] as String,
        phone: contact['phone'] as String,
      ),
  ];

  @override
  String toSql(List<EmergencyContact> value) => jsonEncode([
    for (final contact in value) {'name': contact.name, 'phone': contact.phone},
  ]);
}

/// `{"id на запис": "mayHaveMissed"}`.
class StatusDecisionConverter
    extends TypeConverter<Map<String, EpisodeDayStatus>, String> {
  const StatusDecisionConverter();

  @override
  Map<String, EpisodeDayStatus> fromSql(String fromDb) => {
    for (final MapEntry(:key, :value) in (jsonDecode(fromDb) as Map).entries)
      key as String: EpisodeDayStatus.values.byName(value as String),
  };

  @override
  String toSql(Map<String, EpisodeDayStatus> value) => jsonEncode({
    for (final id in value.keys.toList()..sort()) id: value[id]!.name,
  });
}

/// `{"08:00": "5"}`, подредено по час.
class AmountsByTimeConverter
    extends TypeConverter<Map<ClockTime, String>, String> {
  const AmountsByTimeConverter();

  @override
  Map<ClockTime, String> fromSql(String fromDb) => {
    for (final MapEntry(:key, :value) in (jsonDecode(fromDb) as Map).entries)
      ClockTime.parse(key as String): value as String,
  };

  @override
  String toSql(Map<ClockTime, String> value) => jsonEncode({
    for (final time in value.keys.toList()..sort()) '$time': value[time],
  });
}

/// Подреден списък от 1 (понеделник) до 7 (неделя).
class WeekdaysConverter extends TypeConverter<Set<int>, String> {
  const WeekdaysConverter();

  @override
  Set<int> fromSql(String fromDb) =>
      _checked((jsonDecode(fromDb) as List).cast<int>().toSet());

  @override
  String toSql(Set<int> value) => jsonEncode(_checked(value).toList()..sort());

  static Set<int> _checked(Set<int> days) =>
      days.every((day) => day >= 1 && day <= 7)
      ? days
      : throw FormatException('Not weekdays', '$days');
}

class JsonMapConverter extends TypeConverter<Map<String, Object?>, String> {
  const JsonMapConverter();

  @override
  Map<String, Object?> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as Map).cast<String, Object?>();

  @override
  String toSql(Map<String, Object?> value) => jsonEncode(value);
}

/// Множество от стойности на enum като JSON списък с имената им.
class EnumSetConverter<T extends Enum> extends TypeConverter<Set<T>, String> {
  const EnumSetConverter(this.values);

  final List<T> values;

  @override
  Set<T> fromSql(String fromDb) => {
    for (final name in (jsonDecode(fromDb) as List).cast<String>())
      values.byName(name),
  };

  @override
  String toSql(Set<T> value) => jsonEncode([
    for (final item in values)
      if (value.contains(item)) item.name,
  ]);
}

const bodyPartsConverter = EnumSetConverter<BodyPart>(BodyPart.values);
const dayPartsConverter = EnumSetConverter<DayPart>(DayPart.values);
