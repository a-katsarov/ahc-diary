// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../data/providers.dart';
import '../../data/video/video_failure.dart';
import '../../domain/models.dart';
import '../../widgets/widgets.dart';
import 'details_page.dart';
import 'photo_service.dart';

final _attachmentProvider = StreamProvider.autoDispose
    .family<Attachment?, String>(
      (ref, id) => ref.watch(attachmentsRepositoryProvider).watchById(id),
    );

/// Една снимка, на цялата ширина и с увеличаване с два пръста.
class PhotoPage extends ConsumerWidget {
  const PhotoPage({super.key, required this.attachmentId});

  final String attachmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final value = ref.watch(_attachmentProvider(attachmentId));
    final photo = value.value;
    final child = photo == null
        ? null
        : ref.watch(detailsChildProvider(photo.childId)).value;
    return AppPage(
      title: photo == null
          ? l10n.detailsPhoto
          : context.formats.fullDate(photo.taken.day),
      children: [
        if (value.hasValue && photo == null)
          NoticeBox(title: l10n.detailsGone)
        else if (photo != null) ...[
          _picture(context, ref),
          const SizedBox(height: 16),
          if (child != null && !child.isPatient)
            SecondaryButton(
              label: l10n.commonDelete,
              danger: true,
              onPressed: () => _delete(context, ref),
            ),
        ],
      ],
    );
  }

  Widget _picture(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bytes = ref.watch(photoBytesProvider(attachmentId));
    if (bytes.hasError) {
      return NoticeBox(
        title: switch (bytes.error) {
          VideoException(problem: VideoProblem.missing) => l10n.videoMissing,
          _ => l10n.detailsPhotoUnreadable,
        },
      );
    }
    return AsyncContent(
      value: bytes,
      builder: (data) => ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: InteractiveViewer(
          maxScale: 6,
          child: Image.memory(
            data,
            semanticLabel: l10n.detailsPhoto,
            errorBuilder: (_, _, _) =>
                NoticeBox(title: l10n.detailsPhotoUnreadable),
          ),
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final service = ref.read(photoServiceProvider);
    final navigator = Navigator.of(context);
    try {
      await service.remove(attachmentId);
    } on Object {
      if (context.mounted) showMessage(context, l10n.commonSaveError);
      return;
    }
    if (!context.mounted) return;
    showMessage(
      context,
      l10n.detailsPhotoDeleted,
      onUndo: () => service.restore(attachmentId),
    );
    navigator.pop();
  }
}
