// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../widgets/widgets.dart';
import 'plan_text.dart';

/// Текстово поле от формите за лечение и спешна карта. Нищо не е попълнено
/// предварително и няма примерни стойности.
class FormTextField extends StatelessWidget {
  const FormTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.hint,
    this.suffix,
    this.errorText,
    this.number = false,
    this.phone = false,
    bool? checkNumbers,
    this.lines = 1,
    this.maxLength = 200,
  }) : checkNumbers = checkNumbers ?? number;

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? hint;

  /// Мярката след въведеното.
  final String? suffix;
  final String? errorText;
  final bool number;
  final bool phone;

  /// За двусмислено число („1,000“) пита с двата прочита под полето.
  final bool checkNumbers;

  /// Над един: полето расте с текста.
  final int lines;
  final int maxLength;

  @override
  Widget build(BuildContext context) {
    final field = _field();
    if (!checkNumbers || ambiguousNumber(controller.text) == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        field,
        NumberQuestion(controller: controller, onChanged: onChanged),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _field() => _Labelled(
    label: label,
    builder: (label) => TextField(
      controller: controller,
      onChanged: onChanged,
      maxLength: maxLength,
      minLines: lines,
      maxLines: lines == 1 ? 1 : null,
      keyboardType: phone
          ? TextInputType.phone
          : number
          ? const TextInputType.numberWithOptions(decimal: true, signed: true)
          : (lines == 1 ? TextInputType.text : TextInputType.multiline),
      textCapitalization: number
          ? TextCapitalization.none
          : TextCapitalization.sentences,
      // Здравните данни не се подават на речника на клавиатурата.
      enableSuggestions: false,
      enableIMEPersonalizedLearning: false,
      autocorrect: false,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: lines > 1,
        helperText: hint,
        suffixText: suffix,
        // Без отрязване при едър текст.
        helperMaxLines: 20,
        errorText: errorText,
        counterText: '',
      ),
    ),
  );
}

/// „1,000“ е 1000 или 1? Избраното замества числото в полето. Празно, ако
/// няма двусмислено число.
class NumberQuestion extends StatelessWidget {
  const NumberQuestion({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final number = ambiguousNumber(controller.text);
    if (number == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.l10n.treatmentAmbiguous(number.found)),
        const SizedBox(height: 8),
        ChipWrap(
          children: [
            for (final reading in [number.whole, number.fraction])
              ChoicePill(
                label: reading,
                selected: false,
                onTap: () {
                  controller.text = controller.text.replaceFirst(
                    number.found,
                    reading,
                  );
                  onChanged(controller.text);
                },
              ),
          ],
        ),
      ],
    );
  }
}

/// Избор от списък. Първият ред е „не е въведено“, за да може да се изчисти.
class FormOptionField<T extends Object> extends StatelessWidget {
  const FormOptionField({
    super.key,
    required this.label,
    required this.values,
    required this.labelOf,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  final String label;
  final List<T> values;
  final String Function(T) labelOf;
  final T? value;
  final ValueChanged<T?> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) => _Labelled(
    label: label,
    builder: (label) => DropdownButtonFormField<T?>(
      initialValue: value,
      isExpanded: true,
      isDense: false,
      itemHeight: null,
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        errorText: errorText,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      items: [
        DropdownMenuItem(child: Text(context.l10n.treatmentNotSet)),
        for (final value in values)
          DropdownMenuItem(value: value, child: Text(labelOf(value))),
      ],
      onChanged: onChanged,
    ),
  );
}

/// Дата или час от общите компоненти, с надпис отгоре при едър текст.
class PickerLabel extends StatelessWidget {
  const PickerLabel({super.key, required this.label, required this.builder});

  final String label;
  final Widget Function(String label) builder;

  @override
  Widget build(BuildContext context) => isLargeText(context)
      ? MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 6),
              builder(''),
            ],
          ),
        )
      : builder(label);
}

/// При едър текст надписът е над полето: вътре би бил отрязан.
class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.builder});

  final String label;
  final Widget Function(String? label) builder;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: isLargeText(context)
        ? MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 6),
                builder(null),
              ],
            ),
          )
        : builder(label),
  );
}

/// Две къси полета едно до друго; при едър текст или тесен екран едно под
/// друго, за да се виждат надписите им цели.
class FieldPair extends StatelessWidget {
  const FieldPair(this.first, this.second, {super.key});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) =>
        isLargeText(context) || constraints.maxWidth < 320
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [first, second],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: first),
              const SizedBox(width: 8),
              Expanded(child: second),
            ],
          ),
  );
}

/// Пита преди излизане с незапазени промени.
class UnsavedGuard extends StatelessWidget {
  const UnsavedGuard({super.key, required this.changed, required this.child});

  final bool changed;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !changed,
    onPopInvokedWithResult: (didPop, _) async {
      if (didPop) return;
      final l10n = context.l10n;
      final navigator = Navigator.of(context);
      final leave = await confirm(
        context,
        title: l10n.childDiscardTitle,
        body: l10n.childDiscardBody,
        confirmLabel: l10n.childDiscardLeave,
        cancelLabel: l10n.childDiscardStay,
      );
      if (leave) navigator.pop();
    },
    child: child,
  );
}

/// Празното поле се пази като липсващо.
String? textOrNull(TextEditingController controller) {
  final text = controller.text.trim();
  return text.isEmpty ? null : text;
}
