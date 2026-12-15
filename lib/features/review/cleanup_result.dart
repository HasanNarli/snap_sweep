import 'package:flutter/foundation.dart';

@immutable
class CleanupResult {
  const CleanupResult({
    required this.photosDeleted,
    required this.bytesFreed,
    this.photosFavorited = 0,
    this.videosCompressed = 0,
  });

  final int photosDeleted;
  final int bytesFreed;
  final int photosFavorited;
  // Set after video compression; then photosDeleted counts the originals.
  final int videosCompressed;
}
