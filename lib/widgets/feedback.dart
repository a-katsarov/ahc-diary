// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/l10n.dart';

/// Кратко съобщение долу, по желание с „Отмени“. [onUndo] връща своя Future:
/// ако отмяната не стане, се казва.
///
/// С [closeWhen] съобщението се затваря, щом „Отмени“ вече няма смисъл; ако
/// междувременно е заменено с друго, то остава.
void showMessage(
  BuildContext context,
  String text, {
  FutureOr<void> Function()? onUndo,
  Future<void>? closeWhen,
}) {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  late final void Function(String text, {bool canUndo}) show;
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? shown;

  Future<void> undo() async {
    try {
      await onUndo!();
    } on UndoRefused catch (refusal) {
      if (messenger.mounted) show(refusal.reason, canUndo: false);
    } on Object {
      // Дотогава екранът може вече да е затворен. „Отмени“ остава за нов опит.
      if (messenger.mounted) show(l10n.commonSaveError);
    }
  }

  show = (text, {canUndo = true}) {
    messenger.hideCurrentSnackBar();
    final current = shown = messenger.showSnackBar(
      SnackBar(
        content: Text(text),
        // Време и за бавно четене. С екранен четец „Отмени“ не изчезва само:
        // дотам се стига по-бавно.
        persist:
            canUndo &&
            onUndo != null &&
            MediaQuery.accessibleNavigationOf(messenger.context),
        duration: Duration(seconds: canUndo && onUndo != null ? 15 : 6),
        action: !canUndo || onUndo == null
            ? null
            : SnackBarAction(label: l10n.commonUndo, onPressed: undo),
      ),
    );
    current.closed.whenComplete(() {
      if (shown == current) shown = null;
    });
  };
  show(text);
  closeWhen?.then((_) => shown?.close(), onError: (_) {});
}

/// „Отмени“ вече не е възможно. [reason] се показва вместо него.
class UndoRefused implements Exception {
  const UndoRefused(this.reason);

  final String reason;
}

/// Въпрос преди необратимо действие. `true` само при потвърждение.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  String? cancelLabel,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(title, style: Theme.of(context).textTheme.titleLarge),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(cancelLabel ?? context.l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    ) ??
    false;
