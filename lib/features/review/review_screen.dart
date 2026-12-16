import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../core/extensions/context_x.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/frosted.dart';
import '../../shared/widgets/grouped_section.dart';
import '../../shared/widgets/photo_thumbnail.dart';
import '../../shared/widgets/round_icon_button.dart';
import '../filters/category_summary_provider.dart';
import '../gallery/gallery_photo.dart';
import '../gallery/gallery_service.dart';
import '../gallery/photo_size_provider.dart';
import '../stats/cleanup_stats.dart';
import '../swipe/swipe_session.dart';
import '../viewer/media_viewer.dart';
import 'album_sheet.dart';
import 'cleanup_result.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  // Photos the user chose to keep after all.
  final _kept = <String>{};
  // Favorites the user took back.
  final _unfavorited = <String>{};
  bool _busy = false;
  // Favorites are applied once, even if the delete step is cancelled.
  int? _favorited;
  // Album for the kept photos, chosen by the user; filled in once.
  String? _album;
  int? _albumAdded;

  Future<void> _pickAlbum() async {
    final name = await showAlbumSheet(context, initial: _album);
    if (name == null || !mounted) return;
    setState(() => _album = name.isEmpty ? null : name);
  }

  void _toggle(Set<String> set, String id) {
    HapticFeedback.selectionClick();
    setState(() {
      if (!set.remove(id)) set.add(id);
    });
  }

  void _toggleAll(List<GalleryPhoto> marked) => setState(() {
    if (_kept.isEmpty) {
      _kept.addAll(marked.map((photo) => photo.id));
    } else {
      _kept.clear();
    }
  });

  Future<void> _apply(
    List<GalleryPhoto> toDelete,
    List<GalleryPhoto> favoritePhotos,
    List<GalleryPhoto> albumPhotos,
  ) async {
    var toFavorite = favoritePhotos;
    var toAlbum = albumPhotos;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final gallery = ref.read(galleryServiceProvider);
    setState(() => _busy = true);

    final upAlbum = ref.read(swipeSessionProvider).value?.upAlbum;
    if (upAlbum != null) {
      // Up-swipes were sent to an album: they take the album step below.
      _album = upAlbum;
      toAlbum = toFavorite;
      toFavorite = const [];
    }

    if (_favorited == null && toFavorite.isNotEmpty) {
      try {
        final done = await gallery.favoritePhotos([
          for (final photo in toFavorite) photo.id,
        ]);
        if (done.isNotEmpty) _favorited = done.length;
      } on Exception {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.reviewFavoritesFailed)),
        );
      }
      if (!mounted) return;
    }
    final favorited = _favorited ?? 0;

    final album = _album;
    if (album != null && _albumAdded == null && toAlbum.isNotEmpty) {
      try {
        final added = await gallery.addToAlbum(album, [
          for (final photo in toAlbum) photo.id,
        ]);
        if (added > 0) _albumAdded = added;
      } on Exception {
        // Reported below like a cancelled confirmation.
      }
      if (!mounted) return;
      if (_albumAdded == null) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.albumFailed)));
      }
    }
    final albumAdded = _albumAdded ?? 0;

    if (toDelete.isEmpty) {
      if (favorited == 0 && albumAdded == 0) {
        setState(() => _busy = false);
        return;
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            albumAdded > 0
                ? l10n.albumDone(albumAdded, album!)
                : l10n.reviewFavoritesDone(favorited),
          ),
        ),
      );
      context.go(AppRoutes.home);
      return;
    }

    final ids = [for (final photo in toDelete) photo.id];
    // Read sizes before the files are gone.
    final sizes = await Future.wait(
      ids.map((id) => ref.read(photoSizeProvider(id).future)),
    );
    final sizeById = Map.fromIterables(ids, sizes);

    List<String> deleted;
    try {
      deleted = await gallery.deletePhotos(ids);
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(l10n.reviewDeleteFailed)));
      if (mounted) setState(() => _busy = false);
      return;
    }
    if (!mounted) return;

    if (deleted.isEmpty) {
      setState(() => _busy = false);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.reviewDeleteCancelled)),
      );
      return;
    }

    final freed = deleted.fold<int>(0, (sum, id) => sum + (sizeById[id] ?? 0));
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
        photosFavorited: favorited,
        photosAddedToAlbum: albumAdded,
        album: album,
      ),
    );
  }

  Widget _grid(
    List<GalleryPhoto> photos, {
    required bool favorite,
    String? album,
  }) {
    final skipped = favorite ? _unfavorited : _kept;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
      ),
      itemCount: photos.length,
      itemBuilder: (context, index) {
        final photo = photos[index];
        return _ReviewTile(
          photo: photo,
          favorite: favorite,
          toAlbum: album != null,
          selected: !skipped.contains(photo.id),
          onTap: _busy ? null : () => _toggle(skipped, photo.id),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final textTheme = context.theme.textTheme;
    final session = ref.watch(swipeSessionProvider).value;
    final marked = session?.toDelete ?? const <GalleryPhoto>[];
    final favorites = _favorited == null
        ? session?.toFavorite ?? const <GalleryPhoto>[]
        : const <GalleryPhoto>[];
    final selected = [
      for (final photo in marked)
        if (!_kept.contains(photo.id)) photo,
    ];
    final favoriteSelected = [
      for (final photo in favorites)
        if (!_unfavorited.contains(photo.id)) photo,
    ];
    final sizes = [
      for (final photo in selected)
        ref.watch(photoSizeProvider(photo.id)).value,
    ];
    final totalBytes = sizes.every((size) => size != null)
        ? sizes.fold<int>(0, (sum, size) => sum + size!)
        : null;
    final totalText = totalBytes == null
        ? null
        : context.formatSize(totalBytes);
    final keptPhotos = _albumAdded == null
        ? session?.kept ?? const <GalleryPhoto>[]
        : const <GalleryPhoto>[];
    final albums = ref.read(galleryServiceProvider).supportsAlbums;
    // Up-swipes sent to an album; then the kept-photos album row is hidden.
    final upAlbum = session?.upAlbum;
    final album = albums && keptPhotos.isNotEmpty && upAlbum == null
        ? _album
        : null;
    final empty =
        marked.isEmpty &&
        favorites.isEmpty &&
        (!albums || keptPhotos.isEmpty || upAlbum != null);

    final String actionLabel;
    var destructive = false;
    IconData actionIcon = Icons.delete_outline_rounded;
    if (selected.isNotEmpty) {
      destructive = true;
      actionLabel = [
        l10n.reviewDeleteAction(selected.length),
        if (totalText != null) '($totalText)',
      ].join(' ');
    } else if (favoriteSelected.isNotEmpty) {
      actionIcon = upAlbum == null
          ? Icons.favorite_rounded
          : Icons.photo_album_outlined;
      actionLabel = upAlbum == null
          ? l10n.reviewFavoriteAction(favoriteSelected.length)
          : l10n.albumAction(favoriteSelected.length, upAlbum);
    } else if (album != null) {
      actionIcon = Icons.photo_album_outlined;
      actionLabel = l10n.albumAction(keptPhotos.length, album);
    } else {
      destructive = true;
      actionLabel = l10n.reviewNothingSelected;
    }
    final canApply =
        !_busy &&
        (selected.isNotEmpty || favoriteSelected.isNotEmpty || album != null);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              title: marked.isNotEmpty
                  ? l10n.reviewTitle
                  : favorites.isNotEmpty
                  ? upAlbum ?? l10n.reviewFavoritesTitle
                  : l10n.reviewKeptTitle,
              selected: selected.length,
              total: marked.length,
              allSelected: _kept.isEmpty,
              onToggleAll: marked.isEmpty ? null : () => _toggleAll(marked),
            ),
            Divider(color: palette.border.withValues(alpha: 0.6)),
            Expanded(
              child: empty
                  ? Center(
                      child: Text(
                        l10n.reviewEmpty,
                        style: textTheme.bodyMedium,
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
                      children: [
                        if (marked.isNotEmpty) ...[
                          _Summary(selected: selected.length, size: totalText),
                          _grid(marked, favorite: false),
                        ],
                        if (favorites.isNotEmpty) ...[
                          _FavoritesSummary(
                            count: favoriteSelected.length,
                            album: upAlbum,
                          ),
                          _grid(favorites, favorite: true, album: upAlbum),
                        ],
                        if (albums &&
                            keptPhotos.isNotEmpty &&
                            upAlbum == null) ...[
                          const SizedBox(height: AppSpacing.page),
                          GroupedSection(
                            children: [
                              GroupedRow(
                                icon: Icons.photo_album_outlined,
                                title: album == null
                                    ? l10n.albumAdd
                                    : l10n.albumChosen(
                                        keptPhotos.length,
                                        album,
                                      ),
                                subtitle: album == null
                                    ? l10n.albumKeptHint(keptPhotos.length)
                                    : null,
                                onTap: _busy ? null : _pickAlbum,
                              ),
                            ],
                          ),
                        ],
                        if (marked.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.page),
                          const _TrashNote(),
                        ],
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          l10n.reviewHint,
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                            color: palette.tertiaryLabel,
                          ),
                        ),
                      ],
                    ),
            ),
            if (!empty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  0,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: _ActionPanel(
                  label: actionLabel,
                  icon: actionIcon,
                  destructive: destructive,
                  busy: _busy,
                  onApply: canApply
                      ? () => _apply(
                          selected,
                          favoriteSelected,
                          album == null ? const [] : keptPhotos,
                        )
                      : null,
                  onKeepAll: _busy ? null : () => context.go(AppRoutes.home),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.selected,
    required this.total,
    required this.allSelected,
    required this.onToggleAll,
  });

  final String title;
  final int selected;
  final int total;
  final bool allSelected;
  final VoidCallback? onToggleAll;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final textTheme = context.theme.textTheme;
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        child: Row(
          children: [
            RoundIconButton(
              icon: Icons.arrow_back_ios_new_rounded,
              color: palette.label,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              size: 40,
              iconSize: 18,
              plain: true,
              onPressed: () => context.pop(),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title, style: textTheme.titleMedium),
                  if (total > 0)
                    Text(
                      l10n.reviewSelectedOf(selected, total),
                      style: textTheme.labelMedium?.copyWith(
                        fontSize: 11,
                        color: palette.tertiaryLabel,
                      ),
                    ),
                ],
              ),
            ),
            if (onToggleAll != null)
              TextButton(
                onPressed: onToggleAll,
                child: Text(
                  allSelected ? l10n.reviewDeselectAll : l10n.reviewSelectAll,
                  style: TextStyle(color: palette.label),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.selected, required this.size});

  final int selected;
  final String? size;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final textTheme = context.theme.textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 12),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: palette.delete,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              l10n.reviewPhotosSelected(selected),
              style: textTheme.bodyMedium?.copyWith(fontSize: 13),
            ),
          ),
          if (size != null)
            Text(
              l10n.reviewMarkedSize(size!),
              style: textTheme.labelMedium?.copyWith(
                color: palette.tertiaryLabel,
              ),
            ),
        ],
      ),
    );
  }
}

class _FavoritesSummary extends StatelessWidget {
  const _FavoritesSummary({required this.count, this.album});

  final int count;
  // Set when up-swipes go to this album instead of Favorites.
  final String? album;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 20, 6, 12),
      child: Row(
        children: [
          Icon(
            album == null ? Icons.favorite_rounded : Icons.photo_album_rounded,
            size: 12,
            color: palette.favorite,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              album == null
                  ? context.l10n.reviewFavoritesSection(count)
                  : context.l10n.albumChosen(count, album!),
              style: context.theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewTile extends ConsumerWidget {
  const _ReviewTile({
    required this.photo,
    required this.selected,
    required this.onTap,
    this.favorite = false,
    this.toAlbum = false,
  });

  final GalleryPhoto photo;
  final bool selected;
  final VoidCallback? onTap;
  // Favorite tiles show a heart (an album icon with toAlbum) and no size.
  final bool favorite;
  final bool toAlbum;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final bytes = ref.watch(photoSizeProvider(photo.id)).value;
    final label = !selected
        ? context.l10n.reviewKept
        : favorite || bytes == null
        ? null
        : context.formatSize(bytes);

    return GestureDetector(
      onTap: onTap,
      // Tap toggles; long press shows the whole photo.
      onLongPress: () => showMediaViewer(context, photo),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xs),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: palette.fill),
            PhotoThumbnail(
              photoId: photo.id,
              size: AppConfig.gridThumbnailSize,
            ),
            AnimatedOpacity(
              opacity: selected ? 1 : 0,
              duration: const Duration(milliseconds: 150),
              child: ColoredBox(color: palette.photoDim),
            ),
            Positioned(
              top: 6,
              right: 6,
              child: selected
                  ? Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: favorite ? palette.favorite : palette.delete,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        favorite
                            ? toAlbum
                                  ? Icons.photo_album_rounded
                                  : Icons.favorite_rounded
                            : Icons.check_rounded,
                        size: 12,
                        color: palette.onSolid,
                      ),
                    )
                  : Frosted(
                      tint: palette.photoGlassSubtle,
                      borderColor: palette.photoGlassSubtleBorder,
                      blur: 6,
                      child: const SizedBox.square(dimension: 18),
                    ),
            ),
            if (label != null)
              Positioned(
                left: 6,
                bottom: 4,
                child: Frosted(
                  radius: 4,
                  blur: 6,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 3,
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      color: palette.onPhoto,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      height: 1,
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

class _TrashNote extends StatelessWidget {
  const _TrashNote();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final base = TextStyle(
      fontSize: 12,
      height: 1.42,
      color: palette.secondaryLabel,
    );
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: palette.card(radius: AppRadius.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: palette.fill,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.info_outline_rounded,
              size: 13,
              color: palette.secondaryLabel,
            ),
          ),
          const SizedBox(width: AppSpacing.sm + 4),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: base,
                children: [
                  TextSpan(text: l10n.reviewTrashNotePrefix),
                  TextSpan(
                    text: l10n.reviewTrashNoteBold,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: palette.label,
                    ),
                  ),
                  TextSpan(text: l10n.reviewTrashNoteSuffix),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionPanel extends StatelessWidget {
  const _ActionPanel({
    required this.label,
    required this.icon,
    required this.destructive,
    required this.busy,
    required this.onApply,
    required this.onKeepAll,
  });

  final String label;
  final IconData icon;
  // Red when it deletes; ink when it only favorites or files into an album.
  final bool destructive;
  final bool busy;
  // Adds favorites, then deletes; one button for both.
  final VoidCallback? onApply;
  final VoidCallback? onKeepAll;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final background = destructive ? palette.delete : palette.cta;
    final foreground = destructive ? palette.onSolid : palette.onCta;

    // No drop shadow: it would show through the translucent panel.
    return Frosted(
      radius: AppRadius.md,
      tint: palette.background.withValues(alpha: 0.85),
      borderColor: palette.border.withValues(alpha: 0.6),
      padding: const EdgeInsets.fromLTRB(11, 11, 11, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: background,
              foregroundColor: foreground,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
            ),
            onPressed: onApply,
            icon: busy
                ? SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: foreground,
                    ),
                  )
                : Icon(icon, size: 18),
            label: Text(label),
          ),
          TextButton(
            onPressed: onKeepAll,
            child: Text(
              l10n.reviewKeepAll,
              style: TextStyle(color: palette.tertiaryLabel, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
