// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/formats.dart';
import '../app/l10n.dart';
import '../domain/time.dart';
import 'app_card.dart';

/// Рождена дата в три полета. Датата се знае наизуст: календарът би искал
/// прелистване на десетилетия, а и трябва да се отвори на нечия възраст.
class BirthDateField extends StatefulWidget {
  const BirthDateField({
    super.key,
    required this.value,
    required this.today,
    required this.onChanged,
    this.isChecked = false,
  });

  final Day? value;
  final Day today;

  /// `null`, докато датата е непълна или невъзможна.
  final ValueChanged<Day?> onChanged;

  /// След опит за запис грешката се показва и при непълна дата.
  final bool isChecked;

  /// Граница само срещу сбъркана година.
  static const maxYears = 120;

  static Day? parse(String day, String month, String year, Day today) {
    final (d, m, y) = (
      int.tryParse(day),
      int.tryParse(month),
      int.tryParse(year),
    );
    if (d == null || m == null || y == null) return null;
    final date = DateTime.utc(y, m, d);
    // 31 февруари би станало март.
    if (date.year != y || date.month != m || date.day != d) return null;
    if (y < today.year - maxYears) return null;
    final result = Day(y, m, d);
    return result > today ? null : result;
  }

  @override
  State<BirthDateField> createState() => _BirthDateFieldState();
}

class _BirthDateFieldState extends State<BirthDateField> {
  late final _day = TextEditingController(text: '${widget.value?.day ?? ''}');
  late final _month = TextEditingController(
    text: '${widget.value?.month ?? ''}',
  );
  late final _year = TextEditingController(text: '${widget.value?.year ?? ''}');

  @override
  void dispose() {
    _day.dispose();
    _month.dispose();
    _year.dispose();
    super.dispose();
  }

  Day? get _parsed =>
      BirthDateField.parse(_day.text, _month.text, _year.text, widget.today);

  bool get _isFull =>
      _day.text.isNotEmpty && _month.text.isNotEmpty && _year.text.length == 4;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final parsed = _parsed;
    final error = parsed != null
        ? null
        : _isFull
        ? l10n.childBirthDateInvalid
        : widget.isChecked
        ? l10n.childBirthDateMissing
        : null;
    Widget field(TextEditingController controller, String label, int length) =>
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(length),
          ],
          decoration: InputDecoration(
            labelText: label,
            enabledBorder: error == null
                ? null
                : OutlineInputBorder(
                    borderSide: BorderSide(color: colors.error),
                  ),
          ),
          onChanged: (_) {
            setState(() {});
            widget.onChanged(_parsed);
          },
        );
    final day = field(_day, l10n.childBirthDay, 2);
    final month = field(_month, l10n.childBirthMonth, 2);
    final year = field(_year, l10n.childBirthYear, 4);
    const gap = SizedBox(width: 8);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.childBirthDate,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: Text(l10n.childBirthDate, style: text.titleSmall),
            ),
            const SizedBox(height: 10),
            if (isLargeText(context)) ...[
              Row(
                children: [
                  Expanded(child: day),
                  gap,
                  Expanded(child: month),
                ],
              ),
              const SizedBox(height: 12),
              year,
            ] else
              Row(
                children: [
                  Expanded(flex: 2, child: day),
                  gap,
                  Expanded(flex: 2, child: month),
                  gap,
                  Expanded(flex: 3, child: year),
                ],
              ),
            const SizedBox(height: 6),
            // С думи: разменени ден и месец или грешна година се виждат тук.
            Semantics(
              liveRegion: true,
              child: Text(
                error ??
                    (parsed == null
                        ? l10n.childBirthDateHint
                        : '${context.formats.fullDate(parsed)}, '
                              '${context.formats.age(parsed, widget.today)}'),
                style: text.bodyMedium?.copyWith(
                  color: error == null ? null : colors.error,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
