import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import '../../core/extensions/context_x.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/round_icon_button.dart';
import '../gallery/gallery_photo.dart';
import '../gallery/gallery_service.dart';

// Shows a photo uncropped (pinch to zoom) or plays a video, full screen.
Future<void> showMediaViewer(BuildContext context, GalleryPhoto photo) {
  HapticFeedback.selectionClick();
  return Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 200),
      reverseTransitionDuration: const Duration(milliseconds: 160),
      pageBuilder: (_, _, _) => MediaViewer(photo: photo),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

class MediaViewer extends StatelessWidget {
  const MediaViewer({super.key, required this.photo});

  final GalleryPhoto photo;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: palette.viewerBackground,
        body: Stack(
          fit: StackFit.expand,
          children: [
            photo.isVideo ? _VideoView(photo: photo) : _PhotoView(photo: photo),
            SafeArea(
              child: Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: RoundIconButton(
                    icon: Icons.close_rounded,
                    color: palette.onPhoto,
                    tooltip: context.l10n.close,
                    size: 40,
                    iconSize: 22,
                    plain: true,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoView extends ConsumerStatefulWidget {
  const _PhotoView({required this.photo});

  final GalleryPhoto photo;

  @override
  ConsumerState<_PhotoView> createState() => _PhotoViewState();
}

class _PhotoViewState extends ConsumerState<_PhotoView> {
  late final Future<Uint8List?> _bytes = ref
      .read(galleryServiceProvider)
      .fullImage(widget.photo.id);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _bytes,
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes != null) {
          return InteractiveViewer(
            maxScale: 5,
            child: Center(child: Image.memory(bytes, fit: BoxFit.contain)),
          );
        }
        return snapshot.connectionState == ConnectionState.done
            ? const _Failed()
            : const _Loading();
      },
    );
  }
}

class _VideoView extends ConsumerStatefulWidget {
  const _VideoView({required this.photo});

  final GalleryPhoto photo;

  @override
  ConsumerState<_VideoView> createState() => _VideoViewState();
}

class _VideoViewState extends ConsumerState<_VideoView> {
  VideoPlayerController? _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    final file = await ref
        .read(galleryServiceProvider)
        .videoFile(widget.photo.id);
    if (!mounted) return;
    if (file == null) {
      setState(() => _failed = true);
      return;
    }
    final controller = VideoPlayerController.file(file);
    try {
      await controller.initialize();
    } on Exception {
      await controller.dispose();
      if (mounted) setState(() => _failed = true);
      return;
    }
    if (!mounted) {
      await controller.dispose();
      return;
    }
    controller
      ..setLooping(true)
      ..play()
      ..addListener(_onTick);
    setState(() => _controller = controller);
  }

  // Repaints the play/pause icon.
  void _onTick() {
    if (mounted) setState(() {});
  }

  void _toggle() {
    final controller = _controller;
    if (controller == null) return;
    controller.value.isPlaying ? controller.pause() : controller.play();
  }

  @override
  void dispose() {
    _controller
      ?..removeListener(_onTick)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (_failed) return const _Failed();
    if (controller == null) return const _Loading();
    final value = controller.value;
    final palette = context.palette;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggle,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: AspectRatio(
              aspectRatio: value.aspectRatio,
              child: VideoPlayer(controller),
            ),
          ),
          if (!value.isPlaying)
            Center(
              child: Icon(
                Icons.play_circle_fill_rounded,
                size: 72,
                color: palette.onPhotoSecondary,
              ),
            ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.page),
                child: VideoProgressIndicator(
                  controller,
                  allowScrubbing: true,
                  colors: VideoProgressColors(
                    playedColor: palette.onPhoto,
                    bufferedColor: palette.onPhotoTertiary,
                    backgroundColor: palette.photoGlassBorder,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => Center(
    child: CircularProgressIndicator(color: context.palette.onPhotoSecondary),
  );
}

class _Failed extends StatelessWidget {
  const _Failed();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        context.l10n.viewerFailed,
        style: TextStyle(color: context.palette.onPhotoSecondary),
      ),
    );
  }
}
