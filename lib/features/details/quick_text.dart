// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../widgets/widgets.dart';
import '../treatment/form_fields.dart';
import 'ready_answers.dart';

/// Свободен текст с готови отговори или вече писани имена под него. Нищо не е
/// избрано; второ докосване маха отговора, а написаното остава.
class QuickTextField extends StatelessWidget {
  const QuickTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.answers,
    this.names = const [],
    this.hint,
    this.maxLength = 200,
  });

  final String label;
  final String? hint;
  final TextEditingController controller;
  final ReadyAnswers? answers;

  /// Замества целия текст.
  final List<String> names;
  final VoidCallback onChanged;
  final int maxLength;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final written = controller.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormTextField(
          label: label,
          hint: hint,
          controller: controller,
          maxLength: maxLength,
          onChanged: (_) => onChanged(),
        ),
        if (answers != null || names.isNotEmpty) ...[
          ChipWrap(
            children: [
              for (final (index, answer)
                  in (answers?.on(l10n) ?? const <String>[]).indexed)
                ChoicePill(
                  label: answer,
                  selected: answers!.isIn(written, index),
                  onTap: () {
                    controller.text =
                        answers!.toggled(l10n, written, index) ?? '';
                    onChanged();
                  },
                ),
              for (final name in names)
                ChoicePill(
                  label: name,
                  selected: written == name,
                  onTap: () {
                    controller.text = written == name ? '' : name;
                    onChanged();
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}
