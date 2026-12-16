import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions/context_x.dart';
import '../../features/gallery/gallery_service.dart';

// Recently loaded thumbnails (LRU), so a card coming to the front paints its photo on the first frame.
final _cache = <String, Uint8List>{};
final _pending = <String, Future<Uint8List?>>{};
const _cacheSize = 24;

String _cacheKey(String id, int size) => '$id@$size';

Uint8List? _cached(String key) {
  final hit = _cache.remove(key);
  if (hit != null) _cache[key] = hit;
  return hit;
}

// Loads a thumbnail once; concurrent and repeated requests share the result.
Future<Uint8List?> loadThumbnail(GalleryService gallery, String id, int size) {
  final key = _cacheKey(id, size);
  final hit = _cached(key);
  if (hit != null) return SynchronousFuture(hit);
  return _pending[key] ??= gallery
      .thumbnail(id, size)
      .then((bytes) {
        if (bytes != null) {
          _cache[key] = bytes;
          if (_cache.length > _cacheSize) _cache.remove(_cache.keys.first);
        }
        return bytes;
      })
      .whenComplete(() {
        // Block body: returning the removed future would make this wait on itself.
        _pending.remove(key);
      });
}

// Warms the cache for a photo that is about to be shown.
void preloadThumbnail(WidgetRef ref, String id, int size) {
  loadThumbnail(ref.read(galleryServiceProvider), id, size).ignore();
}

// Loads a gallery thumbnail by asset id and fills its box.
class PhotoThumbnail extends ConsumerStatefulWidget {
  const PhotoThumbnail({super.key, required this.photoId, required this.size});

  final String photoId;
  final int size;

  @override
  ConsumerState<PhotoThumbnail> createState() => _PhotoThumbnailState();
}

class _PhotoThumbnailState extends ConsumerState<PhotoThumbnail> {
  late Future<Uint8List?> _bytes;

  @override
  void initState() {
    super.initState();
    _bytes = _load();
  }

  @override
  void didUpdateWidget(PhotoThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photoId != widget.photoId || oldWidget.size != widget.size) {
      _bytes = _load();
    }
  }

  Future<Uint8List?> _load() => loadThumbnail(
    ref.read(galleryServiceProvider),
    widget.photoId,
    widget.size,
  );

  @override
  Widget build(BuildContext context) {
    final key = _cacheKey(widget.photoId, widget.size);
    // Keyed by photo so a reused widget never shows the previous photo's bytes.
    return FutureBuilder(
      key: ValueKey(key),
      future: _bytes,
      initialData: _cache[key],
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes != null) {
          return Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true);
        }
        return ColoredBox(
          color: context.palette.fill,
          child: snapshot.connectionState == ConnectionState.done
              ? Icon(
                  Icons.broken_image_outlined,
                  color: context.palette.tertiaryLabel,
                )
              : null,
        );
      },
    );
  }
}
