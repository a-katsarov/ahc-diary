// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../widgets/widgets.dart';
import '../backup/backup_routes.dart';
import '../today/today_routes.dart';
import '../video/video_providers.dart';
import 'child_deletion.dart';

/// Окончателно изтриване: първо предупреждение и архив, после самото триене.
class DeleteChildSection extends ConsumerStatefulWidget {
  const DeleteChildSection({
    super.key,
    required this.child,
    required this.onDeleted,
  });

  final Child child;

  /// Формата вече няма какво да пази и може да се затвори.
  final VoidCallback onDeleted;

  @override
  ConsumerState<DeleteChildSection> createState() => _DeleteChildSectionState();
}

class _DeleteChildSectionState extends ConsumerState<DeleteChildSection> {
  bool _asked = false;
  bool _deleting = false;
  bool _withUnlinked = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final open = ref.watch(openEpisodesProvider(widget.child.id)).value;
    final names = ref.watch(unlinkedVideosProvider).value ?? const <String>[];
    if (!_asked) {
      return SecondaryButton(
        label: l10n.childDelete,
        danger: true,
        onPressed: () => setState(() => _asked = true),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Новопоявилото се предупреждение се прочита от екранния четец.
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (open != null && open.isNotEmpty)
                NoticeBox(title: l10n.childDeleteRunning),
              NoticeBox(
                title: l10n.childDeleteTitle,
                body: l10n.childDeleteBody,
              ),
            ],
          ),
        ),
        if (names.isNotEmpty)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(l10n.videoUnlinkedToo),
            subtitle: Text(l10n.videoUnlinkedWhose(names.length)),
            value: _withUnlinked,
            onChanged: _deleting
                ? null
                : (value) => setState(() => _withUnlinked = value ?? false),
          ),
        SecondaryButton(
          label: l10n.childDeleteBackup,
          onPressed: _deleting ? null : () => context.push(BackupRoutes.backup),
        ),
        SecondaryButton(
          label: l10n.childDeleteForever,
          danger: true,
          onPressed: _deleting ? null : _delete,
        ),
        SecondaryButton(
          label: l10n.commonCancel,
          onPressed: _deleting ? null : () => setState(() => _asked = false),
        ),
      ],
    );
  }

  Future<void> _delete() async {
    setState(() => _deleting = true);
    final childId = widget.child.id;
    final router = GoRouter.of(context);
    final hasOthers = (ref.read(childrenProvider).value ?? const <Child>[]).any(
      (child) => child.id != childId,
    );
    try {
      await ref
          .read(childDeletionProvider)
          .delete(
            childId,
            unlinked: _withUnlinked
                ? ref.read(unlinkedVideosProvider).value ?? const []
                : const [],
          );
    } on Object {
      if (!mounted) return;
      setState(() => _deleting = false);
      showMessage(context, context.l10n.childDeleteError);
      return;
    }
    // Без детето формата изчезва сама, още докато се чистят файловете му:
    // излизането не зависи от нея.
    final shown = mounted
        ? context
        : router.routerDelegate.navigatorKey.currentContext;
    if (shown != null && shown.mounted) {
      showMessage(shown, shown.l10n.childDeleted);
    }
    if (mounted) widget.onDeleted();
    WidgetsBinding.instance
      ..addPostFrameCallback(
        // Без нито едно дете на мястото на „Днес“ стои първото стартиране.
        (_) => hasOthers ? router.pop() : router.go(TodayRoutes.today),
      )
      ..scheduleFrame();
  }
}
