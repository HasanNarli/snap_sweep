import 'package:flutter_test/flutter_test.dart';
import 'package:snap_sweep/features/filters/media_filter.dart';
import 'package:snap_sweep/features/gallery/gallery_photo.dart';
import 'package:snap_sweep/features/gallery/gallery_service.dart';

import 'helpers.dart';

void main() {
  FakeGalleryService galleryWithVideos({bool supported = true}) =>
      FakeGalleryService(access: GalleryAccess.granted)
        ..compressionSupported = supported
        ..categories[MediaCategory.largeVideos] = [
          for (var i = 0; i < 3; i++)
            GalleryPhoto(
              id: 'video-$i',
              createdAt: DateTime(2024, 3, i + 1),
              duration: const Duration(minutes: 2),
            ),
        ];

  Future<void> openHome(
    WidgetTester tester,
    FakeGalleryService gallery, {
    bool premium = true,
  }) async {
    await tester.pumpWidget(
      testApp(
        await testOverrides(
          gallery: gallery,
          onboarded: true,
          premium: premium,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openCompress(WidgetTester tester) async {
    await tester.scrollUntilVisible(find.text('Compress videos'), 200);
    await tester.ensureVisible(find.text('Compress videos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Compress videos'));
    await tester.pumpAndSettle();
  }

  Future<void> pick(WidgetTester tester, List<int> days) async {
    for (final day in days) {
      await tester.tap(find.textContaining('Mar $day'));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('compresses, then deletes the originals', (tester) async {
    final gallery = galleryWithVideos();
    await openHome(tester, gallery);
    await openCompress(tester);
    expect(find.text('Select videos to compress'), findsOneWidget);
    await pick(tester, [1, 2, 3]);

    await tester.tap(find.text('Compress 3 videos'));
    await tester.pumpAndSettle();
    expect(gallery.compressedIds, ['video-0', 'video-1', 'video-2']);
    expect(find.text('3 videos compressed'), findsOneWidget);
    expect(find.textContaining('→'), findsNWidgets(3));

    await tester.tap(find.text('Delete 3 originals'));
    await tester.pumpAndSettle();
    expect(gallery.deletedIds, ['video-0', 'video-1', 'video-2']);
    expect(find.text('Nice and clean'), findsOneWidget);
    expect(find.text('3 videos compressed'), findsOneWidget);
  });

  testWidgets('only real savings count', (tester) async {
    final gallery = galleryWithVideos()
      ..compressOutcomes['video-1'] = CompressOutcome.notSmaller
      ..compressOutcomes['video-2'] = CompressOutcome.failed;
    await openHome(tester, gallery);
    await openCompress(tester);
    await pick(tester, [1, 2, 3]);
    await tester.tap(find.text('Compress 3 videos'));
    await tester.pumpAndSettle();

    expect(find.text('Already compact'), findsOneWidget);
    expect(find.text("Couldn't compress"), findsOneWidget);
    await tester.tap(find.text('Delete 1 original'));
    await tester.pumpAndSettle();
    expect(gallery.deletedIds, ['video-0']);
  });

  testWidgets('only picked videos are compressed', (tester) async {
    final gallery = galleryWithVideos();
    await openHome(tester, gallery);
    await openCompress(tester);

    await pick(tester, [1, 2, 3, 2]);
    await tester.tap(find.text('Compress 2 videos'));
    await tester.pumpAndSettle();
    expect(gallery.compressedIds, ['video-0', 'video-2']);
  });

  testWidgets('keeping the originals changes nothing else', (tester) async {
    final gallery = galleryWithVideos();
    await openHome(tester, gallery);
    await openCompress(tester);
    await pick(tester, [1, 2, 3]);
    await tester.tap(find.text('Compress 3 videos'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Keep originals'));
    await tester.pumpAndSettle();
    expect(gallery.deletedIds, isEmpty);
    // Back on home, which keeps its scroll position.
    await tester.scrollUntilVisible(find.text('Start cleaning'), -200);
    expect(find.text('Start cleaning'), findsOneWidget);
  });

  testWidgets('nothing smaller: nothing to delete', (tester) async {
    final gallery = galleryWithVideos();
    for (final id in ['video-0', 'video-1', 'video-2']) {
      gallery.compressOutcomes[id] = CompressOutcome.notSmaller;
    }
    await openHome(tester, gallery);
    await openCompress(tester);
    await pick(tester, [1, 2, 3]);
    await tester.tap(find.text('Compress 3 videos'));
    await tester.pumpAndSettle();

    expect(
      find.text('None of these videos got smaller. Nothing was changed.'),
      findsOneWidget,
    );
    expect(find.text('Delete 3 originals'), findsNothing);
    expect(find.text('Back to home'), findsOneWidget);
  });

  testWidgets('free users see the paywall first', (tester) async {
    await openHome(tester, galleryWithVideos(), premium: false);
    await openCompress(tester);
    expect(find.text('Seçki Pro'), findsOneWidget);
  });

  testWidgets('hidden where the device cannot compress', (tester) async {
    await openHome(tester, galleryWithVideos(supported: false));
    await tester.scrollUntilVisible(find.text('Date range'), 200);
    expect(find.text('Compress videos'), findsNothing);
  });
}
