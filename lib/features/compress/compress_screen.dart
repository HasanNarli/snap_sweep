import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/config/app_config.dart';
import '../../core/extensions/context_x.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/format_duration.dart';
import '../../shared/widgets/frosted.dart';
import '../../shared/widgets/grouped_section.dart';
import '../../shared/widgets/photo_thumbnail.dart';
import '../../shared/widgets/round_icon_button.dart';
import '../filters/category_summary_provider.dart';
import '../filters/media_filter.dart';
import '../gallery/gallery_photo.dart';
import '../gallery/gallery_service.dart';
import '../gallery/photo_size_provider.dart';
import '../review/cleanup_result.dart';
import '../stats/cleanup_stats.dart';
import '../viewer/media_viewer.dart';

const _largeVideos = MediaFilter(MediaCategory.largeVideos);

// Every video over 50 MB, oldest first.
final _candidatesProvider = FutureProvider.autoDispose<List<GalleryPhoto>>((
  ref,
) async {
  final gallery = ref.read(galleryServiceProvider);
  final total = await gallery.count(_largeVideos);
  return gallery.page(_largeVideos, start: 0, size: total);
});

enum _Phase { select, running, done }

class CompressScreen extends ConsumerStatefulWidget {
  const CompressScreen({super.key});

  @override
  ConsumerState<CompressScreen> createState() => _CompressScreenState();
}

class _CompressScreenState extends ConsumerState<CompressScreen> {
  // Nothing is picked up front; the user chooses what to compress.
  final _picked = <String>{};
  final _results = <String, CompressResult>{};
  _Phase _phase = _Phase.select;
  String? _current;
  double _progress = 0;
  bool _stop = false;
  bool _deleting = false;

  List<GalleryPhoto> _selected(List<GalleryPhoto> videos) => [
    for (final video in videos)
      if (_picked.contains(video.id)) video,
  ];

  List<String> get _compressedIds => [
    for (final MapEntry(:key, :value) in _results.entries)
      if (value.outcome == CompressOutcome.compressed) key,
  ];

  Future<void> _run(List<GalleryPhoto> videos) async {
    final gallery = ref.read(galleryServiceProvider);
    setState(() {
      _phase = _Phase.running;
      _stop = false;
    });
    for (final video in videos) {
      if (_stop || !mounted) break;
      setState(() {
        _current = video.id;
        _progress = 0;
      });
      final result = await gallery.compressVideo(
        video.id,
        onProgress: (value) {
          if (mounted) setState(() => _progress = value);
        },
      );
      if (!mounted) return;
      setState(() => _results[video.id] = result);
    }
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _phase = _Phase.done;
      _current = null;
    });
    ref.invalidate(categorySummaryProvider);
  }

  int _saved(Iterable<String> ids) {
    var bytes = 0;
    for (final id in ids) {
      final original = ref.read(photoSizeProvider(id)).value ?? 0;
      bytes += (original - (_results[id]?.copyBytes ?? 0)).clamp(0, original);
    }
    return bytes;
  }

  Future<void> _deleteOriginals() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final ids = _compressedIds;
    setState(() => _deleting = true);
    List<String> deleted;
    try {
      deleted = await ref.read(galleryServiceProvider).deletePhotos(ids);
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(l10n.reviewDeleteFailed)));
      if (mounted) setState(() => _deleting = false);
      return;
    }
    if (!mounted) return;
    if (deleted.isEmpty) {
      setState(() => _deleting = false);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.reviewDeleteCancelled)),
      );
      return;
    }
    final freed = _saved(deleted);
    await ref
        .read(cleanupStatsProvider.notifier)
        .record(photos: deleted.length, bytes: freed);
    ref.invalidate(categorySummaryProvider);
    if (!mounted) return;
    context.go(
      AppRoutes.result,
      extra: CleanupResult(
        photosDeleted: deleted.length,
        bytesFreed: freed,
        videosCompressed: deleted.length,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.theme.textTheme;
    final candidates = ref.watch(_candidatesProvider);
    final videos = candidates.value ?? const <GalleryPhoto>[];
    final selected = _selected(videos);

    return PopScope(
      // Leaving mid-run would orphan the native export.
      canPop: _phase != _Phase.running,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              _Header(
                enabled: _phase != _Phase.running && !_deleting,
                subtitle: _phase == _Phase.running
                    ? l10n.compressRunning(_results.length + 1, selected.length)
                    : null,
              ),
              Expanded(
                child: switch (candidates) {
                  AsyncData() when videos.isEmpty => Center(
                    child: Text(
                      l10n.compressEmpty,
                      style: textTheme.bodyMedium,
                    ),
                  ),
                  AsyncData() => ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      AppSpacing.sm,
                      AppSpacing.page,
                      AppSpacing.lg,
                    ),
                    children: [
                      Text(
                        _phase == _Phase.running
                            ? l10n.compressKeepOpen
                            : l10n.compressIntro,
                        style: textTheme.bodySmall?.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      GroupedSection(
                        children: [
                          for (final video
                              in _phase == _Phase.select ? videos : selected)
                            _VideoRow(
                              video: video,
                              selectable: _phase == _Phase.select,
                              selected: _picked.contains(video.id),
                              progress: video.id == _current ? _progress : null,
                              result: _results[video.id],
                              onTap: () => setState(() {
                                if (!_picked.remove(video.id)) {
                                  _picked.add(video.id);
                                }
                              }),
                            ),
                        ],
                      ),
                    ],
                  ),
                  AsyncError() => Center(
                    child: Text(
                      l10n.swipeLoadError,
                      style: textTheme.bodyMedium,
                    ),
                  ),
                  _ => const Center(child: CircularProgressIndicator()),
                },
              ),
              if (videos.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    0,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: _Panel(children: _actions(selected)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _actions(List<GalleryPhoto> selected) {
    final l10n = context.l10n;
    final palette = context.palette;
    final textTheme = context.theme.textTheme;
    final secondary = TextStyle(color: palette.tertiaryLabel, fontSize: 13);

    switch (_phase) {
      case _Phase.select:
        return [
          FilledButton.icon(
            onPressed: selected.isEmpty ? null : () => _run(selected),
            icon: const Icon(Icons.compress_rounded, size: 18),
            label: Text(
              selected.isEmpty
                  ? l10n.compressPick
                  : l10n.compressAction(selected.length),
            ),
          ),
        ];
      case _Phase.running:
        return [
          LinearProgressIndicator(
            value: (_results.length + _progress) / selected.length,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
            color: palette.accent,
            backgroundColor: palette.track,
          ),
          TextButton(
            onPressed: _stop ? null : () => setState(() => _stop = true),
            child: Text(l10n.compressStop, style: secondary),
          ),
        ];
      case _Phase.done:
        final ids = _compressedIds;
        if (ids.isEmpty) {
          return [
            Text(
              l10n.compressNothingSaved,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            FilledButton(
              onPressed: () => context.go(AppRoutes.home),
              child: Text(l10n.backToHome),
            ),
          ];
        }
        return [
          Text(
            l10n.compressDoneTitle(ids.length),
            textAlign: TextAlign.center,
            style: textTheme.titleSmall,
          ),
          const SizedBox(height: 2),
          Text(
            l10n.compressDoneBody(context.formatSize(_saved(ids))),
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: palette.delete,
              foregroundColor: palette.onSolid,
            ),
            onPressed: _deleting ? null : _deleteOriginals,
            icon: _deleting
                ? SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: palette.onSolid,
                    ),
                  )
                : const Icon(Icons.delete_outline_rounded, size: 18),
            label: Text(l10n.compressDeleteOriginals(ids.length)),
          ),
          TextButton(
            onPressed: _deleting ? null : () => context.go(AppRoutes.home),
            child: Text(l10n.compressKeepOriginals, style: secondary),
          ),
        ];
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.enabled, this.subtitle});

  final bool enabled;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = context.theme.textTheme;
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          const SizedBox(width: AppSpacing.sm),
          RoundIconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            color: palette.label,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            size: 40,
            iconSize: 18,
            plain: true,
            onPressed: enabled ? () => context.pop() : null,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(context.l10n.compressTitle, style: textTheme.titleMedium),
                if (subtitle case final text?)
                  Text(
                    text,
                    style: textTheme.labelMedium?.copyWith(
                      fontSize: 11,
                      color: palette.tertiaryLabel,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoRow extends ConsumerWidget {
  const _VideoRow({
    required this.video,
    required this.selectable,
    required this.selected,
    required this.progress,
    required this.result,
    required this.onTap,
  });

  final GalleryPhoto video;
  final bool selectable;
  final bool selected;
  // Set while this video is compressing.
  final double? progress;
  final CompressResult? result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final palette = context.palette;
    final textTheme = context.theme.textTheme;
    final bytes = ref.watch(photoSizeProvider(video.id)).value;
    final size = bytes == null ? '' : context.formatSize(bytes);
    final duration = video.duration;

    final String status;
    final Color statusColor;
    switch (result?.outcome) {
      case CompressOutcome.compressed:
        status = '$size → ${context.formatSize(result!.copyBytes)}';
        statusColor = palette.keep;
      case CompressOutcome.notSmaller:
        status = l10n.compressNotSmaller;
        statusColor = palette.tertiaryLabel;
      case CompressOutcome.failed:
        status = l10n.compressFailed;
        statusColor = palette.delete;
      case null:
        status = size;
        statusColor = palette.secondaryLabel;
    }

    return InkWell(
      onTap: selectable ? onTap : null,
      // Long press plays the video.
      onLongPress: () => showMediaViewer(context, video),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.xs),
              child: SizedBox.square(
                dimension: 52,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: palette.fill),
                    PhotoThumbnail(
                      photoId: video.id,
                      size: AppConfig.gridThumbnailSize,
                    ),
                    if (duration != null)
                      Positioned(
                        left: 3,
                        bottom: 3,
                        child: Frosted(
                          radius: 4,
                          blur: 6,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Text(
                            formatDuration(duration),
                            style: TextStyle(
                              color: palette.onPhoto,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat.yMMMd(context.localeTag).format(video.createdAt),
                    style: textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    status,
                    style: textTheme.bodySmall?.copyWith(color: statusColor),
                  ),
                  if (progress case final value?) ...[
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: value,
                      minHeight: 3,
                      borderRadius: BorderRadius.circular(2),
                      color: palette.accent,
                      backgroundColor: palette.track,
                    ),
                  ],
                ],
              ),
            ),
            if (selectable)
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 22,
                color: selected ? palette.accent : palette.tertiaryLabel,
              ),
          ],
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Frosted(
      radius: AppRadius.md,
      tint: palette.background.withValues(alpha: 0.85),
      borderColor: palette.border.withValues(alpha: 0.6),
      padding: const EdgeInsets.fromLTRB(11, 11, 11, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}
