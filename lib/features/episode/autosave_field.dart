// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'save_queue.dart';

/// Бележка, която се пази сама: малко след писането, при затваряне на екрана
/// и когато приложението отиде на заден план.
class AutosaveField extends StatefulWidget {
  const AutosaveField({
    super.key,
    required this.label,
    required this.initial,
    required this.onSave,
    this.hint,
    this.shortLength,
  });

  final String label;
  final String? hint;
  final String? initial;

  /// За име: един ред с най-много толкова знака. `null` е за бележка.
  final int? shortLength;

  /// Празният текст идва като `null`. Вика се и при затваряне, затова не
  /// бива да ползва `ref` или `context`.
  final Future<void> Function(String? text) onSave;

  @override
  State<AutosaveField> createState() => AutosaveFieldState();
}

class AutosaveFieldState extends State<AutosaveField>
    with WidgetsBindingObserver {
  late final _text = TextEditingController(text: widget.initial);
  late String? _saved = widget.initial;
  Timer? _timer;
  late VoidCallback _failed;
  SaveLog? _log;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // При затваряне контекстът вече не се пита.
    _failed = saveErrorNotice(context);
    final log = SaveScope.of(context);
    if (log != _log) {
      _log?.fields.remove(flush);
      log?.fields.add(flush);
      _log = log;
    }
  }

  /// Написаното в момента, и още незаписаното.
  String? get text {
    final trimmed = _text.text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Слага готов отговор на мястото на написаното: чакащият запис отпада.
  void replace(String? value) {
    _timer?.cancel();
    _text.text = value ?? '';
    _save();
  }

  /// Записва написаното веднага, без да чака паузата.
  void flush() => _save();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _save();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _log?.fields.remove(flush);
    _save();
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final saved = _write();
    _log?.add(saved);
  }

  Future<bool> _write() async {
    _timer?.cancel();
    final text = this.text;
    if (text == _saved) return true;
    final before = _saved;
    _saved = text;
    try {
      await widget.onSave(text);
      return true;
    } on Object {
      _saved = before;
      _failed();
      return false;
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 16),
    child: TextField(
      controller: _text,
      minLines: widget.shortLength == null ? 2 : 1,
      maxLines: widget.shortLength == null ? 6 : 1,
      maxLength: widget.shortLength ?? 2000,
      textCapitalization: TextCapitalization.sentences,
      // Здравният текст не се подава на речника на клавиатурата.
      enableIMEPersonalizedLearning: false,
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.hint,
        counterText: '',
      ),
      onChanged: (_) {
        _timer?.cancel();
        _timer = Timer(const Duration(milliseconds: 700), _save);
      },
    ),
  );
}
