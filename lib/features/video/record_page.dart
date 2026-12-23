// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../data/device/app_lock.dart';
import '../../data/providers.dart';
import '../../data/video/video_device.dart';
import '../../data/video/video_failure.dart';
import '../../data/video/video_limits.dart';
import '../../data/video/video_store.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../episode/ticking.dart';
import 'unsaved_card.dart';
import 'unsaved_videos.dart';
import 'video_camera.dart';
import 'video_providers.dart';
import 'video_text.dart';

enum _Phase { opening, ready, recording, saving, kept, failed }

/// Снимане към пристъп. Часовникът му тече горе през цялото време.
class RecordVideoPage extends ConsumerStatefulWidget {
  const RecordVideoPage({super.key, required this.episodeId});

  final String episodeId;

  @override
  ConsumerState<RecordVideoPage> createState() => _RecordVideoPageState();
}

final _episodeProvider = StreamProvider.autoDispose.family<Episode?, String>(
  (ref, id) => ref.watch(episodesRepositoryProvider).watchById(id),
);

class _RecordVideoPageState extends ConsumerState<RecordVideoPage> {
  late final AppLifecycleListener _lifecycle;
  late final VideoStore _store;
  late final UnsavedVideos _unsaved;
  late final VideoDevice _device;
  late final DateTime Function() _clock;
  late final DayZone _zone;
  late final int? Function() _freeSpace;
  late Duration _allowed;

  VideoCamera? _camera;
  var _phase = _Phase.opening;
  bool _starting = false;
  bool _disposed = false;

  /// Старият ключ го няма: показва се преди снимането, за да не стане новият
  /// мълчаливо.
  bool _keyLost = false;
  CameraProblem? _problem;

  /// Защо заснетото не е записано или е изгубено.
  VideoProblem? _saveProblem;
  UnsavedVideo? _kept;
  Episode? _episode;
  DateTime? _startedAt;
  Timer? _limit;
  ScaffoldMessengerState? _messenger;
  late AppLocalizations _l10n;

  @override
  void initState() {
    super.initState();
    // Взимат се сега: заснетото се прибира и ако екранът вече е затворен.
    _unsaved = ref.read(unsavedVideosProvider.notifier);
    _store = ref.read(videoStoreProvider);
    _device = ref.read(videoDeviceProvider);
    _clock = ref.read(clockProvider);
    _zone = ref.read(dayZoneProvider);
    _freeSpace = ref.read(freeSpaceProvider);
    _allowed = allowedVideoDuration(_freeSpace());
    _lifecycle = AppLifecycleListener(
      onHide: _onHide,
      onResume: _openIfVisible,
    );
    // Заключеният екран е само отгоре: зад него не се снима.
    ref.listenManual(appLockProvider.select((lock) => lock.isOpen), (_, open) {
      open ? _openIfVisible() : _onHide();
    });
    ref.listenManual(
      unsavedVideosProvider,
      (_, state) => _followUnsaved(state),
    );
    unawaited(_checkKey());
    _openIfVisible();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _messenger = ScaffoldMessenger.maybeOf(context);
    _l10n = context.l10n;
  }

  @override
  void dispose() {
    _disposed = true;
    _lifecycle.dispose();
    if (_phase == _Phase.recording) {
      unawaited(_finish());
    } else if (_phase != _Phase.saving) {
      unawaited(_leave());
    }
    super.dispose();
  }

  void _show(_Phase phase) {
    if (_disposed) {
      _phase = phase;
      return;
    }
    setState(() => _phase = phase);
  }

  Future<void> _checkKey() async {
    final lost = await _store.isKeyLost();
    if (lost && !_disposed) setState(() => _keyLost = true);
  }

  void _openIfVisible() {
    final hidden = switch (WidgetsBinding.instance.lifecycleState) {
      AppLifecycleState.hidden ||
      AppLifecycleState.paused ||
      AppLifecycleState.detached => true,
      _ => false,
    };
    if (hidden || !ref.read(appLockProvider).isOpen) return;
    if (_phase == _Phase.opening && _camera == null) unawaited(_open());
  }

  Future<void> _open() async {
    // Мястото може да се е сменило, докато екранът е стоял.
    _allowed = allowedVideoDuration(_freeSpace());
    _problem = null;
    _saveProblem = null;
    if (_allowed == Duration.zero) return _show(_Phase.failed);
    final camera = _camera = ref.read(videoCameraProvider)();
    _show(_Phase.opening);
    try {
      await camera.open();
      if (_camera != camera) return;
      unawaited(camera.failed.then((_) => _onCameraFailed(camera)));
      _show(_Phase.ready);
    } on CameraFailure catch (failure) {
      if (_camera != camera) return;
      _camera = null;
      _problem = failure.problem;
      _show(_Phase.failed);
    }
  }

  Future<void> _close() async {
    _limit?.cancel();
    final camera = _camera;
    _camera = null;
    try {
      await camera?.close();
    } on Object {
      // Камерата вече е освободена от системата.
    }
  }

  /// Незаписаното остава в [UnsavedVideos]: вижда се в „Днес“ и в пристъпа.
  Future<void> _leave() async {
    await _close();
    await _clean();
  }

  /// Недовършеният файл на камерата е незащитен и никой не знае името му.
  Future<void> _clean() async {
    try {
      await _store.cleanTemporary();
    } on Object {
      // Ще се опита пак при връщане и при старт.
    }
  }

  /// Камерата е спряла сама. Заснетото дотук може още да се прибере.
  void _onCameraFailed(VideoCamera camera) {
    if (_camera != camera) return;
    if (_phase == _Phase.recording) {
      unawaited(_finish());
    } else if (_phase == _Phase.ready) {
      _problem = CameraProblem.unavailable;
      _show(_Phase.failed);
      unawaited(_close());
    }
  }

  /// На заден план телефонът спира камерата: заснетото дотук се прибира.
  void _onHide() {
    if (_phase == _Phase.recording) {
      unawaited(_finish());
    } else if (_phase == _Phase.ready || _phase == _Phase.opening) {
      _show(_Phase.opening);
      unawaited(_close());
    }
  }

  Future<void> _start() async {
    final camera = _camera;
    if (camera == null || _phase != _Phase.ready || _starting) return;
    setState(() => _starting = true);
    final at = _clock();
    _unsaved.recordingStarted();
    var started = false;
    CameraProblem? problem;
    try {
      await camera.start();
      started = _camera == camera;
    } on CameraFailure catch (failure) {
      problem = failure.problem;
    } on Object {
      problem = CameraProblem.unavailable;
    } finally {
      _starting = false;
      if (!started) _unsaved.recordingEnded();
    }
    if (started) {
      _startedAt = at;
      _limit = Timer(_allowed, () => unawaited(_finish()));
      unawaited(_device.keepScreenOn(true));
      return _show(_Phase.recording);
    }
    // Иначе междувременно екранът е затворен или приложението не се вижда.
    if (problem != null && _camera == camera) {
      _problem = problem;
      _show(_Phase.failed);
      await _close();
    }
    await _clean();
  }

  /// Спира камерата и записва. Второ извикване не прави нищо.
  Future<void> _finish() async {
    final camera = _camera;
    final startedAt = _startedAt;
    if (_phase != _Phase.recording || camera == null || startedAt == null) {
      return;
    }
    _limit?.cancel();
    final duration = _clock().difference(startedAt);
    _show(_Phase.saving);
    // Времето на заден план се иска още преди спирането.
    await _device.whileSaving(() async {
      File? file;
      try {
        file = await camera.stop();
      } on Object {
        _saveProblem = VideoProblem.cameraStopped;
      } finally {
        _unsaved.recordingEnded(file);
      }
      await _close();
      if (file == null) return;
      final video = _kept = UnsavedVideo(
        episode: _episode!,
        file: file,
        takenAt: _zone.momentAt(startedAt),
        duration: duration < Duration.zero ? Duration.zero : duration,
      );
      _saveProblem = await _unsaved.save(video, newKey: _keyLost, awake: true);
    });
    await _device.keepScreenOn(false);
    await _settle();
  }

  Future<void> _retry() async {
    final kept = _kept;
    if (kept == null || _phase != _Phase.kept) return;
    _show(_Phase.saving);
    _saveProblem = await _unsaved.retry(kept.withProblem(_saveProblem));
    await _settle();
  }

  /// Какво следва след опита за запис.
  Future<void> _settle() async {
    final problem = _saveProblem;
    if (_disposed || !mounted) {
      await _leave();
      if (problem != null) _tell(_l10n.videoProblem(problem));
      return;
    }
    if (problem == null) {
      _tell(_l10n.videoSaved);
      return _pop();
    }
    if (_kept != null) return _show(_Phase.kept);
    _show(_Phase.failed);
    await _clean();
  }

  /// Опитът при връщане в приложението може да е успял или видеото да е
  /// отказано от друго място.
  void _followUnsaved(UnsavedVideosState state) {
    final kept = _kept;
    if (_phase != _Phase.kept || kept == null) return;
    final now = state.videos
        .where((video) => video.file.path == kept.file.path)
        .firstOrNull;
    if (now == null) {
      _pop();
    } else if (now.problem case final problem?) {
      setState(() => _saveProblem = problem);
    }
  }

  void _tell(String text) {
    if (!_disposed && mounted) return showMessage(context, text);
    final messenger = _messenger;
    if (messenger == null || !messenger.mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 6)),
    );
  }

  void _pop() {
    // Първо се разрешава излизането, после се затваря.
    _show(_Phase.failed);
    final navigator = Navigator.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
        navigator.pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = ref.watch(_episodeProvider(widget.episodeId));
    final episode = _episode = value.value ?? _episode;
    final busy = switch (_phase) {
      _Phase.recording || _Phase.saving => true,
      _ => false,
    };
    return PopScope(
      canPop: !busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_finish());
      },
      child: AppPage(
        title: l10n.videoRecordTitle,
        header: episode == null || !episode.isOpen
            ? null
            : Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.2,
                  child: ElapsedClock(
                    since: episode.startedAt,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                ),
              ),
        bottomBar: switch (_phase) {
          _Phase.ready when episode != null => PrimaryButton(
            label: l10n.videoStart,
            icon: Icons.fiber_manual_record,
            onPressed: _starting ? null : _start,
          ),
          _Phase.recording => PrimaryButton(
            label: l10n.videoStop,
            icon: Icons.stop,
            onPressed: _finish,
          ),
          _Phase.kept => PrimaryButton(
            label: l10n.videoTryAgain,
            onPressed: _retry,
          ),
          _ => null,
        },
        children: [
          if (value.hasValue && episode == null)
            NoticeBox(title: l10n.commonLoadError)
          else
            ..._content(l10n),
        ],
      ),
    );
  }

  List<Widget> _content(AppLocalizations l10n) => switch (_phase) {
    _Phase.kept => [
      Semantics(
        liveRegion: true,
        child: NoticeBox(
          title: l10n.videoNotSaved,
          body: '${l10n.videoProblem(_saveProblem!)} ${l10n.videoKept}',
        ),
      ),
      SecondaryButton(
        label: l10n.videoDiscard,
        danger: true,
        // При отказ екранът се затваря сам: видеото вече го няма.
        onPressed: () => unawaited(discardUnsaved(context, ref, _kept!)),
      ),
    ],
    _Phase.failed when _saveProblem != null => [
      Semantics(
        liveRegion: true,
        child: NoticeBox(title: l10n.videoProblem(_saveProblem!)),
      ),
      SecondaryButton(label: l10n.videoTryAgain, onPressed: _open),
    ],
    _Phase.failed when _allowed == Duration.zero => [
      NoticeBox(title: l10n.videoNoSpace, body: l10n.videoNoSpaceBody),
      SecondaryButton(label: l10n.videoTryAgain, onPressed: _open),
    ],
    _Phase.failed when _problem != null => [
      NoticeBox(
        title: _problem == CameraProblem.denied
            ? l10n.videoDenied
            : l10n.videoNoCamera,
        body: _problem == CameraProblem.denied
            ? l10n.videoDeniedBody
            : l10n.videoNoCameraBody,
      ),
      SecondaryButton(label: l10n.videoTryAgain, onPressed: _open),
    ],
    _Phase.failed => const [],
    _Phase.opening => const [_Guide()],
    _Phase.ready => [
      // При едър текст указанията иначе изместват картината извън екрана.
      if (isLargeText(context)) ...[
        _Picture(_camera),
        const SizedBox(height: 16),
      ] else
        const _Guide(),
      if (_keyLost)
        NoticeBox(title: l10n.videoKeyLost, body: l10n.videoKeyLostBody),
      if (!(_camera?.hasSound ?? true)) const _NoSound(),
      if (_allowed < maxVideoDuration)
        NoticeBox(title: l10n.videoLittleSpace(videoLength(_allowed))),
      if (isLargeText(context)) const _Guide() else _Picture(_camera),
    ],
    _Phase.recording => [
      Ticking(
        builder: (context, now) => _RecordingLine(
          l10n.videoRecording(
            videoLength(now.difference(_startedAt!)),
            videoLength(_allowed),
          ),
        ),
      ),
      if (!(_camera?.hasSound ?? true)) const _NoSound(),
      _Picture(_camera),
    ],
    _Phase.saving => [
      Semantics(
        liveRegion: true,
        child: AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardTitle(l10n.videoSaving, icon: Icons.lock_outline),
              Text(l10n.videoSavingBody),
            ],
          ),
        ),
      ),
    ],
  };
}

/// Кратко и без да бави: бутонът за снимане е готов през цялото време.
class _Guide extends StatelessWidget {
  const _Guide();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.videoGuideFirst,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Text(l10n.videoGuideFrame),
          const SizedBox(height: 4),
          Hint(l10n.videoGuideStored),
        ],
      ),
    );
  }
}

class _NoSound extends StatelessWidget {
  const _NoSound();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        const Icon(Icons.mic_off_outlined, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(context.l10n.videoNoSound)),
      ],
    ),
  );
}

class _RecordingLine extends StatelessWidget {
  const _RecordingLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Icon(
          Icons.fiber_manual_record,
          color: AppColors.of(context).danger,
          size: 20,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.titleSmall),
        ),
      ],
    ),
  );
}

class _Picture extends StatelessWidget {
  const _Picture(this.camera);

  final VideoCamera? camera;

  @override
  Widget build(BuildContext context) => camera == null
      ? const SizedBox.shrink()
      : Semantics(
          label: context.l10n.videoPicture,
          child: ConstrainedBox(
            // Цялата картина се вижда, без да се превърта.
            constraints: BoxConstraints(
              maxHeight:
                  MediaQuery.sizeOf(context).height *
                  (isLargeText(context) ? 0.35 : 0.45),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Center(child: camera!.preview()),
            ),
          ),
        );
}
