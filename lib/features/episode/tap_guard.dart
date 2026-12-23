// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Толкова второто от две бързи докосвания още може да е за предния екран.
const tapGuardTime = Duration(milliseconds: 700);

/// Кратко след появата си не приема докосвания: второто от две бързи не
/// бива да натисне бутон, който току-що е застанал под пръста.
class TapGuard extends StatefulWidget {
  const TapGuard({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  State<TapGuard> createState() => _TapGuardState();
}

class _TapGuardState extends State<TapGuard> {
  late bool _waiting = widget.enabled;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (_waiting) {
      _timer = Timer(tapGuardTime, () => setState(() => _waiting = false));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      AbsorbPointer(absorbing: _waiting, child: widget.child);
}
