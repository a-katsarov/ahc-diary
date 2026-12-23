// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../widgets/widgets.dart';
import 'detail.dart';
import 'details_routes.dart';

/// Снимките на опаковката или етикета на един продукт от плана. Вижда се,
/// когато полето е включено или вече има снимка; за пациент е само за четене.
class PlanItemPhotosCard extends ConsumerWidget {
  const PlanItemPhotosCard({
    super.key,
    required this.child,
    required this.planItemId,
  });

  final Child child;
  final String planItemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // След „започни отново“ продуктът е нов ред: опаковката е същата.
    final items = ref.watch(planItemsProvider(child.id)).value ?? const [];
    String rootOf(String id) {
      final seen = {id};
      var root = id;
      while (true) {
        final before = items
            .where((item) => item.id == root)
            .firstOrNull
            ?.continuesId;
        // Кръг може да дойде само от развален архив.
        if (before == null || !seen.add(before)) return root;
        root = before;
      }
    }

    final root = rootOf(planItemId);
    final photos = [
      for (final item
          in ref.watch(attachmentsProvider(child.id)).value ??
              const <Attachment>[])
        if (item.kind == AttachmentKind.photo &&
            item.planItemId != null &&
            rootOf(item.planItemId!) == root)
          item,
    ];
    final canAdd = !child.isPatient && child.shows(Detail.photo);
    if (photos.isEmpty && !canAdd) return const SizedBox.shrink();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(
            l10n.detailsPhoto,
            icon: isLargeText(context) ? null : Icons.photo_camera_outlined,
          ),
          Hint(l10n.detailsPhotoStored),
          const SizedBox(height: 8),
          for (final (index, photo) in photos.indexed)
            AppListRow(
              divider: index > 0,
              leading: const Icon(Icons.image_outlined),
              title: context.formats.fullDate(photo.taken.day),
              subtitle: context.formats.time(photo.taken.time),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(DetailsRoutes.photo(photo.id)),
            ),
          if (canAdd) ...[
            const SizedBox(height: 8),
            SecondaryButton(
              label: l10n.detailsPhotoTake,
              icon: Icons.photo_camera_outlined,
              onPressed: () =>
                  context.push(DetailsRoutes.takePhoto(child.id, planItemId)),
            ),
          ],
        ],
      ),
    );
  }
}
