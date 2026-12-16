import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:snap_sweep/shared/widgets/photo_thumbnail.dart';

import 'helpers.dart';

class _BytesGallery extends FakeGalleryService {
  @override
  Future<Uint8List?> thumbnail(String id, int size) async {
    thumbnailRequests.add(id);
    return Uint8List.fromList([1, 2, 3]);
  }
}

void main() {
  test('first load completes and later loads come from the cache', () async {
    final gallery = _BytesGallery();

    final first = await loadThumbnail(
      gallery,
      'a',
      300,
    ).timeout(const Duration(seconds: 1));
    final second = await loadThumbnail(gallery, 'a', 300);

    expect(first, isNotNull);
    expect(second, same(first));
    expect(gallery.thumbnailRequests, ['a']);
  });

  test('concurrent loads share one request', () async {
    final gallery = _BytesGallery();

    final results = await Future.wait([
      loadThumbnail(gallery, 'b', 300),
      loadThumbnail(gallery, 'b', 300),
    ]).timeout(const Duration(seconds: 1));

    expect(results[0], same(results[1]));
    expect(gallery.thumbnailRequests, ['b']);
  });
}
