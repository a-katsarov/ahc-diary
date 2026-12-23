// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:material_ui/material_ui.dart';

import '../app/formats.dart';
import '../domain/time.dart';

/// Поле за дата; отваря календара на Material.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.first,
    required this.last,
    required this.onChanged,
    this.initial,
    this.errorText,
  });

  final String label;
  final Day? value;
  final Day first;
  final Day last;

  /// Къде се отваря календарът, докато няма избрана дата.
  final Day? initial;
  final String? errorText;
  final ValueChanged<Day> onChanged;

  @override
  Widget build(BuildContext context) => _PickerField(
    label: label,
    text: value == null ? null : context.formats.fullDate(value!),
    icon: Icons.calendar_today_outlined,
    errorText: errorText,
    onTap: () async {
      final start = value ?? initial ?? last;
      final picked = await showDatePicker(
        context: context,
        calendarDelegate: const _TypedDates(),
        firstDate: first.asDateTime,
        lastDate: last.asDateTime,
        initialDate:
            (start < first ? first : (start > last ? last : start)).asDateTime,
      );
      if (picked != null) onChanged(Day.of(picked));
    },
  );
}

/// Датата, написана на ръка в прозореца. Българският формат завършва с тесен
/// интервал и „г.“, които никой не пише: без това се отказва и вярна дата.
class _TypedDates extends GregorianCalendarDelegate {
  const _TypedDates();

  @override
  DateTime? parseCompactDate(
    String? inputString,
    MaterialLocalizations localizations,
  ) {
    final text = inputString?.trim();
    if (text == null) return null;
    final day = text.replaceFirst(RegExp('\\s*\u0433\\.?\$'), '');
    return super.parseCompactDate(text, localizations) ??
        super.parseCompactDate('$day\u202F\u0433.', localizations);
  }
}

/// Поле за час, винаги в 24-часов вид.
class TimeField extends StatelessWidget {
  const TimeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.initial = const ClockTime(12, 0),
    this.errorText,
  });

  final String label;
  final ClockTime? value;
  final ClockTime initial;
  final String? errorText;
  final ValueChanged<ClockTime> onChanged;

  @override
  Widget build(BuildContext context) => _PickerField(
    label: label,
    text: value == null ? null : context.formats.time(value!),
    icon: Icons.schedule,
    errorText: errorText,
    onTap: () async {
      final start = value ?? initial;
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: start.hour, minute: start.minute),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        ),
      );
      if (picked != null) onChanged(ClockTime(picked.hour, picked.minute));
    },
  );
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.text,
    required this.icon,
    required this.errorText,
    required this.onTap,
  });

  final String label;
  final String? text;
  final IconData icon;
  final String? errorText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(4),
          child: InputDecorator(
            isEmpty: text == null,
            decoration: InputDecoration(
              labelText: label,
              errorText: errorText,
              suffixIcon: Icon(icon),
            ),
            // Празният ред пази височината еднаква с и без стойност.
            child: Text(
              text ?? ' ',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ),
      ),
    ),
  );
}
