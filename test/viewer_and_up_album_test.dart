import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snap_sweep/features/filters/media_filter.dart';
import 'package:snap_sweep/features/gallery/gallery_photo.dart';
import 'package:snap_sweep/features/gallery/gallery_service.dart';
import 'package:snap_sweep/features/swipe/photo_card.dart';
import 'package:snap_sweep/shared/widgets/photo_thumbnail.dart';

import 'helpers.dart';

void main() {
  Future<FakeGalleryService> openSwipe(
    WidgetTester tester, [
    FakeGalleryService? gallery,
  ]) async {
    final g = gallery ?? FakeGalleryService(access: GalleryAccess.granted);
    await tester.pumpWidget(
      testApp(await testOverrides(gallery: g, onboarded: true)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start cleaning'));
    await tester.pumpAndSettle();
    return g;
  }

  Future<void> closeViewer(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Close').last);
    await tester.pumpAndSettle();
  }

  testWidgets('tapping the card shows the whole photo', (tester) async {
    final gallery = await openSwipe(tester);

    await tester.tap(find.byType(PhotoCard).first);
    await tester.pumpAndSettle();
    expect(gallery.fullImageRequests, ['photo-0']);
    // The fake has no pixels, so the viewer says so.
    expect(find.text("Couldn't open this"), findsOneWidget);

    await closeViewer(tester);
    expect(find.text("Couldn't open this"), findsNothing);
    expect(find.text('1 of 3'), findsOneWidget);
  });

  testWidgets('long press in review shows the photo; tap still toggles', (
    tester,
  ) async {
    final gallery = await openSwipe(tester);
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();

    final tile = find
        .ancestor(
          of: find.byType(PhotoThumbnail).first,
          matching: find.byType(GestureDetector),
        )
        .first;
    await tester.longPress(tile);
    await tester.pumpAndSettle();
    expect(gallery.fullImageRequests, ['photo-0']);
    await closeViewer(tester);
    expect(find.text('Delete 1 photo (2.0 MB)'), findsOneWidget);
  });

  testWidgets('long press on a video in compress plays it', (tester) async {
    final gallery = FakeGalleryService(access: GalleryAccess.granted)
      ..compressionSupported = true
      ..categories[MediaCategory.largeVideos] = [
        GalleryPhoto(
          id: 'video-0',
          createdAt: DateTime(2024, 3, 1),
          duration: const Duration(minutes: 2),
        ),
      ];
    await tester.pumpWidget(
      testApp(
        await testOverrides(gallery: gallery, onboarded: true, premium: true),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Compress videos'), 200);
    await tester.ensureVisible(find.text('Compress videos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Compress videos'));
    await tester.pumpAndSettle();

    await tester.longPress(find.textContaining('Mar 1'));
    await tester.pumpAndSettle();
    expect(gallery.videoFileRequests, ['video-0']);
    await closeViewer(tester);
    // Long press does not pick the video.
    expect(find.text('Select videos to compress'), findsOneWidget);
  });

  testWidgets('up-swipes go to the chosen album instead of Favorites', (
    tester,
  ) async {
    final gallery = await openSwipe(tester);
    expect(find.text('Up: Favorites'), findsOneWidget);

    await tester.tap(find.text('Up: Favorites'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'Trip');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Up: Trip'), findsOneWidget);

    for (final tooltip in ['Trip', 'Delete', 'Keep']) {
      await tester.tap(find.byTooltip(tooltip));
      await tester.pumpAndSettle();
    }
    expect(find.text('1 photo → Trip'), findsOneWidget);

    await tester.tap(find.text('Review 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete 1 photo (2.0 MB)'));
    await tester.pumpAndSettle();
    expect(gallery.albums, {
      'Trip': ['photo-0'],
    });
    expect(gallery.favoritedIds, isEmpty);
    expect(gallery.deletedIds, ['photo-1']);
  });

  testWidgets('the album can be switched back to Favorites', (tester) async {
    final gallery = await openSwipe(tester);
    await tester.tap(find.text('Up: Favorites'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Summer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Up: Summer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to Favorites instead'));
    await tester.pumpAndSettle();
    expect(find.text('Up: Favorites'), findsOneWidget);

    await tester.tap(find.byTooltip('Favorite'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add 1 photo to Favorites'));
    await tester.pumpAndSettle();
    expect(gallery.favoritedIds, ['photo-0']);
    expect(gallery.albums, isEmpty);
  });
}
