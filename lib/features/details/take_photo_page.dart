// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../data/device/app_lock.dart';
import '../../data/providers.dart';
import '../../data/video/video_failure.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../video/video_camera.dart' show CameraFailure, CameraProblem;
import '../video/video_providers.dart';
import 'details_page.dart';
import 'photo_camera.dart';
import 'photo_service.dart';

/// Снимане на опаковка или етикет. Снимката отива направо в шифрованото
/// хранилище, не в галерията.
class TakePhotoPage extends ConsumerStatefulWidget {
  const TakePhotoPage({
    super.key,
    required this.childId,
    required this.planItemId,
  });

  final String childId;
  final String planItemId;

  @override
  ConsumerState<TakePhotoPage> createState() => _TakePhotoPageState();
}

class _TakePhotoPageState extends ConsumerState<TakePhotoPage> {
  late final AppLifecycleListener _lifecycle;
  PhotoCamera? _camera;
  bool _ready = false;
  bool _saving = false;

  /// Ключът на досегашните видеа и снимки го няма: казва се преди снимането.
  bool _keyLost = false;
  CameraProblem? _problem;
  VideoProblem? _saveProblem;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => unawaited(_close()),
      onResume: _openIfVisible,
    );
    // Заключеният екран е само отгоре: зад него камерата не работи.
    ref.listenManual(appLockProvider.select((lock) => lock.isOpen), (_, open) {
      open ? _openIfVisible() : unawaited(_close());
    });
    // За пациент и за изтрито дете камерата изобщо не се пуска.
    ref.listenManual(
      detailsChildProvider(widget.childId),
      (_, _) => _openIfVisible(),
    );
    unawaited(_prepare());
    _openIfVisible();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_camera?.close());
    super.dispose();
  }

  Future<void> _prepare() async {
    final store = ref.read(videoStoreProvider);
    final lost = await store.isKeyLost();
    if (lost && mounted) setState(() => _keyLost = true);
  }

  void _openIfVisible() {
    final child = ref.read(detailsChildProvider(widget.childId)).value;
    if (child == null || child.isPatient) return;
    if (_problem != null || _camera != null) return;
    if (!ref.read(appLockProvider).isOpen) return;
    unawaited(_open());
  }

  Future<void> _open() async {
    final camera = _camera = ref.read(photoCameraProvider)();
    CameraProblem? problem;
    try {
      await camera.open();
    } on CameraFailure catch (failure) {
      problem = failure.problem;
    } on Object {
      problem = CameraProblem.unavailable;
    }
    if (_camera != camera || !mounted) return;
    setState(() {
      _ready = problem == null;
      _problem = problem;
      if (problem != null) _camera = null;
    });
  }

  Future<void> _close() async {
    // Каквото се записва, се довършва; камерата се пуска след това.
    if (_saving) return;
    final camera = _camera;
    _camera = null;
    if (mounted) setState(() => _ready = false);
    try {
      await camera?.close();
    } on Object {
      // Камерата вече е освободена от системата.
    }
  }

  Future<void> _take() async {
    final camera = _camera;
    if (camera == null || !_ready || _saving) return;
    setState(() {
      _saving = true;
      _saveProblem = null;
    });
    final service = ref.read(photoServiceProvider);
    final store = ref.read(videoStoreProvider);
    final takenAt = ref
        .read(dayZoneProvider)
        .momentAt(ref.read(clockProvider)());
    String? id;
    VideoProblem? problem;
    CameraProblem? cameraProblem;
    try {
      // Дотогава името на файла не се знае: чистенето го пази.
      store.beginRecording();
      File? raw;
      try {
        raw = await camera.take();
      } finally {
        store.endRecording(raw);
      }
      id = await service.add(
        childId: widget.childId,
        planItemId: widget.planItemId,
        raw: raw,
        takenAt: takenAt,
        replaceLostKey: _keyLost,
      );
    } on CameraFailure catch (failure) {
      cameraProblem = failure.problem;
    } on VideoException catch (exception) {
      problem = exception.problem;
    } on Object {
      problem = VideoProblem.cannotSave;
    }
    if (id == null) {
      // Каквото е останало незащитено след грешката, се маха веднага.
      try {
        await store.cleanTemporary();
      } on Object {
        // Ще се опита пак при връщане и при старт.
      }
    }
    if (!mounted) return;
    setState(() {
      _saving = false;
      _saveProblem = problem;
      _problem = cameraProblem;
    });
    if (id case final id?) {
      final navigator = Navigator.of(context);
      showMessage(
        context,
        context.l10n.detailsPhotoSaved,
        onUndo: () => service.remove(id),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) => navigator.pop());
    } else if (cameraProblem != null || !ref.read(appLockProvider).isOpen) {
      await _close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = ref.watch(detailsChildProvider(widget.childId));
    final child = value.value;
    final allowed = child != null && !child.isPatient;
    return PopScope(
      canPop: !_saving,
      child: AppPage(
        title: l10n.detailsPhoto,
        bottomBar: allowed && _problem == null
            ? PrimaryButton(
                label: _saving
                    ? l10n.detailsPhotoSaving
                    : l10n.detailsPhotoTake,
                icon: Icons.photo_camera_outlined,
                onPressed: _ready && !_saving ? _take : null,
              )
            : null,
        children: [
          if (value.hasValue && !allowed)
            NoticeBox(title: l10n.commonLoadError)
          else ...[
            Text(l10n.detailsPhotoGuide),
            const SizedBox(height: 4),
            Hint(l10n.detailsPhotoStored),
            const SizedBox(height: 12),
            if (_keyLost)
              NoticeBox(title: l10n.videoKeyLost, body: l10n.videoKeyLostBody),
            if (_saveProblem case final problem?)
              Semantics(
                liveRegion: true,
                child: NoticeBox(
                  title: l10n.detailsPhotoNotSaved,
                  body: problem == VideoProblem.noSpace
                      ? l10n.videoSaveNoSpace
                      : l10n.commonSaveError,
                ),
              ),
            if (_problem case final problem?) ...[
              NoticeBox(
                title: problem == CameraProblem.denied
                    ? l10n.videoDenied
                    : l10n.videoNoCamera,
                body: problem == CameraProblem.denied
                    ? l10n.videoDeniedBody
                    : l10n.detailsPhotoCameraBusy,
              ),
              SecondaryButton(
                label: l10n.commonRetry,
                onPressed: () {
                  setState(() => _problem = null);
                  _openIfVisible();
                },
              ),
            ],
            if (_ready && _camera != null)
              Semantics(
                label: l10n.videoPicture,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight:
                        MediaQuery.sizeOf(context).height *
                        (isLargeText(context) ? 0.35 : 0.5),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Center(child: _camera!.preview()),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
