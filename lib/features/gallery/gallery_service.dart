import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../filters/media_filter.dart';
import 'gallery_photo.dart';

enum GalleryAccess {
  granted,
  limited,
  denied,
  undetermined;

  bool get canBrowse => this == granted || this == limited;
}

enum CompressOutcome { compressed, notSmaller, failed }

// One video's compression: the saved copy's id and size when it worked.
@immutable
class CompressResult {
  const CompressResult(this.outcome, {this.copyId, this.copyBytes = 0});

  static const failed = CompressResult(CompressOutcome.failed);

  final CompressOutcome outcome;
  final String? copyId;
  final int copyBytes;
}

// Platform gallery access; faked in tests.
abstract interface class GalleryService {
  Future<GalleryAccess> checkAccess();
  Future<GalleryAccess> requestAccess();
  Future<void> openSettings();
  Future<List<GalleryPhoto>> randomPhotos(int count);

  // Premium filters: oldest first, paged so the gallery is never loaded whole.
  Future<int> count(MediaFilter filter);
  Future<List<GalleryPhoto>> page(
    MediaFilter filter, {
    required int start,
    required int size,
  });
  Future<CategorySummary> summary(MediaFilter filter);

  Future<Uint8List?> thumbnail(String id, int size);
  Future<int?> fileSize(String id);

  // Uncropped image at up to maxSide on its long side, for the full-screen viewer.
  Future<Uint8List?> fullImage(String id, {int maxSide = 2048});

  // Local file of a video for playback; downloads from iCloud when needed.
  Future<File?> videoFile(String id);

  // Shows the system confirmation; returns ids actually removed.
  Future<List<String>> deletePhotos(List<String> ids);

  // iOS and Android 11+; older Android has no gallery favorites.
  bool get supportsFavorites;

  // Adds to the gallery's Favorites; Android asks once for the whole batch.
  // Returns ids actually favorited.
  Future<List<String>> favoritePhotos(List<String> ids);

  // iOS and Android 11+.
  bool get supportsAlbums;

  // Names of the user's own albums, for suggestions (iOS only).
  Future<List<String>> albumNames();

  // iOS links photos into the album (no copies); Android moves them into
  // Pictures/<name> after one system confirmation. Returns how many made it.
  Future<int> addToAlbum(String name, List<String> ids);

  // iOS and Android 10+.
  bool get supportsCompression;

  // Saves a smaller copy (HEVC, at most 1080p) beside the original, which is
  // left alone. A copy under 20% smaller is dropped as notSmaller.
  Future<CompressResult> compressVideo(
    String id, {
    ValueChanged<double>? onProgress,
  });
}

// Overridden in main() with the real implementation.
final galleryServiceProvider = Provider<GalleryService>(
  (ref) => throw UnimplementedError('galleryServiceProvider not overridden'),
);
