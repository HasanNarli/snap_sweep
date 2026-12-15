import 'package:flutter/foundation.dart';

@immutable
class CleanupResult {
  const CleanupResult({
    required this.photosDeleted,
    required this.bytesFreed,
    this.photosFavorited = 0,
    this.videosCompressed = 0,
    this.photosAddedToAlbum = 0,
    this.album,
  });

  final int photosDeleted;
  final int bytesFreed;
  final int photosFavorited;
  // Set after video compression; then photosDeleted counts the originals.
  final int videosCompressed;
  final int photosAddedToAlbum;
  final String? album;
}
