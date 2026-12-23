// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../data/device/app_lock.dart';
import '../../data/providers.dart';
import '../../data/video/video_device.dart';
import '../../data/video/video_failure.dart';
import '../../data/video/video_store.dart';
import '../../domain/models.dart';
import '../../widgets/widgets.dart';
import 'delete_video.dart';
import 'video_providers.dart';
import 'video_text.dart';

/// Гледане. Отвореното копие съществува само докато екранът се вижда.
class VideoPage extends ConsumerWidget {
  const VideoPage({super.key, required this.videoId});

  final String videoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final value = ref.watch(_videoProvider(videoId));
    final video = value.value;
    final isOwn =
        ref
            .watch(childrenProvider)
            .value
            ?.any((child) => child.id == video?.childId) ??
        false;
    return AppPage(
      title: video == null ? l10n.videoTitle : context.videoTime(video),
      children: [
        AsyncContent(
          value: value,
          builder: (video) => video == null
              ? NoticeBox(title: l10n.videoGone)
              : _Player(video, key: ValueKey(video.fileName)),
        ),
        if (video != null && isOwn)
          SecondaryButton(
            label: l10n.videoDelete,
            danger: true,
            onPressed: () async {
              final navigator = Navigator.of(context);
              if (await deleteVideo(context, ref, video)) navigator.pop();
            },
          ),
      ],
    );
  }
}

final _videoProvider = StreamProvider.autoDispose.family<Attachment?, String>(
  (ref, id) => ref.watch(attachmentsRepositoryProvider).watchById(id),
);

class _Player extends ConsumerStatefulWidget {
  const _Player(this.video, {super.key});

  final Attachment video;

  @override
  ConsumerState<_Player> createState() => _PlayerState();
}

class _PlayerState extends ConsumerState<_Player> {
  late final AppLifecycleListener _lifecycle;
  late final VideoStore _store;
  late final VideoDevice _device;

  /// Само докосването от списъка пуска видеото. След връщане е на пауза.
  bool _autoplay = true;
  VideoPlayerController? _controller;
  File? _copy;
  VideoProblem? _problem;

  /// Расте при всяко отваряне и затваряне: закъснял отговор се познава.
  int _turn = 0;
  bool _disposed = false;
  bool _opening = false;
  bool _keepsScreen = false;

  @override
  void initState() {
    super.initState();
    _store = ref.read(videoStoreProvider);
    _device = ref.read(videoDeviceProvider);
    _lifecycle = AppLifecycleListener(
      onHide: () => unawaited(_close()),
      onResume: _openIfVisible,
    );
    // Заключеният екран е само отгоре: този отдолу остава построен.
    ref.listenManual(appLockProvider.select((lock) => lock.isOpen), (_, open) {
      open ? _openIfVisible() : unawaited(_close());
    });
    _openIfVisible();
  }

  @override
  void dispose() {
    _disposed = true;
    _lifecycle.dispose();
    unawaited(_close());
    super.dispose();
  }

  void _openIfVisible() {
    final hidden = switch (WidgetsBinding.instance.lifecycleState) {
      AppLifecycleState.hidden ||
      AppLifecycleState.paused ||
      AppLifecycleState.detached => true,
      _ => false,
    };
    if (hidden || !ref.read(appLockProvider).isOpen) return;
    if (_opening || _controller != null || _problem != null) return;
    unawaited(_open());
  }

  void _followPlaying() {
    final playing = _controller?.value.isPlaying ?? false;
    if (playing == _keepsScreen) return;
    _keepsScreen = playing;
    unawaited(_device.keepScreenOn(playing));
  }

  Future<void> _open() async {
    _opening = true;
    final turn = ++_turn;
    File? copy;
    VideoPlayerController? controller;
    VideoProblem? problem;
    try {
      copy = await _store.openCopy(widget.video.fileName);
      if (turn == _turn) {
        controller = VideoPlayerController.file(copy);
        await controller.initialize();
      }
    } on VideoException catch (exception) {
      problem = exception.problem;
    } on Object {
      problem = VideoProblem.damaged;
    }
    if (turn != _turn || _disposed || problem != null) {
      if (copy != null) await _store.closeCopy(copy);
      await controller?.dispose();
      if (turn == _turn && !_disposed) {
        setState(() {
          _opening = false;
          _problem = problem;
        });
      }
      return;
    }
    setState(() {
      _opening = false;
      _copy = copy;
      _controller = controller;
    });
    controller?.addListener(_followPlaying);
    if (_autoplay) await controller?.play();
  }

  /// Първо се трие копието: отвореният файл може да се изтрие и докато
  /// плейърът още го държи.
  Future<void> _close() async {
    _turn++;
    _opening = false;
    _autoplay = false;
    final controller = _controller;
    final copy = _copy;
    _controller = null;
    _copy = null;
    if (!_disposed) setState(() {});
    controller?.removeListener(_followPlaying);
    _followPlaying();
    if (copy != null) await _store.closeCopy(copy);
    await controller?.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_problem case final problem?) {
      return NoticeBox(title: l10n.videoProblem(problem));
    }
    final controller = _controller;
    if (controller == null) {
      return AppCard(child: Text(l10n.videoOpening));
    }
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) {
        final length = value.duration;
        final position = value.position > length ? length : value.position;
        final played = '${videoLength(position)} / ${videoLength(length)}';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (value.hasError)
              NoticeBox(title: l10n.videoProblem(VideoProblem.damaged)),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight:
                    MediaQuery.sizeOf(context).height *
                    (isLargeText(context) ? 0.4 : 0.6),
              ),
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: AspectRatio(
                    aspectRatio: value.aspectRatio,
                    child: VideoPlayer(controller),
                  ),
                ),
              ),
            ),
            Semantics(
              label: l10n.videoPosition,
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  // Оставащото също трябва да се вижда.
                  inactiveTrackColor: AppColors.of(context).muted,
                ),
                child: Slider(
                  value: position.inMilliseconds.toDouble(),
                  max: length.inMilliseconds < 1
                      ? 1
                      : length.inMilliseconds.toDouble(),
                  semanticFormatterCallback: (value) =>
                      videoLength(Duration(milliseconds: value.round())),
                  onChanged: (value) => unawaited(
                    controller.seekTo(Duration(milliseconds: value.round())),
                  ),
                ),
              ),
            ),
            Hint(played, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            PrimaryButton(
              label: value.isPlaying ? l10n.videoPause : l10n.videoPlay,
              icon: value.isPlaying ? Icons.pause : Icons.play_arrow,
              onPressed: () => unawaited(
                value.isPlaying ? controller.pause() : controller.play(),
              ),
            ),
          ],
        );
      },
    );
  }
}
