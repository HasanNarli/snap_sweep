import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snap_sweep/features/gallery/gallery_service.dart';

import 'helpers.dart';

void main() {
  // Runs the given swipes over the fake gallery's 3 photos.
  Future<FakeGalleryService> swipe(
    WidgetTester tester,
    List<String> tooltips, {
    bool albumsSupported = true,
  }) async {
    // Taller than the default window, so the album sheet fits.
    tester.view
      ..physicalSize = const Size(800, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final gallery = FakeGalleryService(access: GalleryAccess.granted)
      ..albumsSupported = albumsSupported;
    await tester.pumpWidget(
      testApp(await testOverrides(gallery: gallery, onboarded: true)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start cleaning'));
    await tester.pumpAndSettle();
    for (final tooltip in tooltips) {
      await tester.tap(find.byTooltip(tooltip));
      await tester.pumpAndSettle();
    }
    return gallery;
  }

  // Review builds lazily; scroll the row in before touching it.
  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('kept photos go into a new album before deleting', (
    tester,
  ) async {
    final gallery = await swipe(tester, ['Favorite', 'Delete', 'Keep']);
    await tester.tap(find.text('Review 2'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('The 2 photos you kept'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('The 2 photos you kept'), findsOneWidget);

    await tapVisible(tester, find.text('Add to an album'));
    expect(find.text('Summer'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Lisbon 2026');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('2 photos → Lisbon 2026'), findsOneWidget);

    await tapVisible(tester, find.text('Delete 1 photo (2.0 MB)'));
    expect(gallery.favoritedIds, ['photo-0']);
    expect(gallery.albums, {
      'Lisbon 2026': ['photo-0', 'photo-2'],
    });
    expect(gallery.deletedIds, ['photo-1']);
    expect(find.text('2 photos added to Lisbon 2026'), findsOneWidget);
  });

  testWidgets('only kept photos: file them into an existing album', (
    tester,
  ) async {
    final gallery = await swipe(tester, ['Keep', 'Keep', 'Keep']);
    await tester.tap(find.text('Review 3'));
    await tester.pumpAndSettle();

    await tapVisible(tester, find.text('Add to an album'));
    await tester.tap(find.text('Summer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    await tapVisible(tester, find.text('Add 3 photos to Summer'));
    expect(gallery.albums['Summer'], ['photo-0', 'photo-1', 'photo-2']);
    expect(gallery.deletedIds, isEmpty);
    expect(find.text('3 photos added to Summer'), findsOneWidget);
  });

  testWidgets('an album can be dropped again', (tester) async {
    final gallery = await swipe(tester, ['Delete', 'Keep', 'Keep']);
    await tester.tap(find.text('Review 1'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Add to an album'));
    await tester.enterText(find.byType(TextField), 'Trip');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    await tapVisible(tester, find.text('2 photos → Trip'));
    await tester.tap(find.text("Don't add to an album"));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Delete 1 photo (2.0 MB)'));
    expect(gallery.albums, isEmpty);
    expect(gallery.deletedIds, ['photo-0']);
  });

  testWidgets('no album option where the gallery has none', (tester) async {
    await swipe(tester, ['Keep', 'Keep', 'Keep'], albumsSupported: false);
    expect(find.text('Back to home'), findsOneWidget);
  });
}
