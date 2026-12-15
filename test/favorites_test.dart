import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snap_sweep/features/gallery/gallery_service.dart';
import 'package:snap_sweep/features/quota/daily_quota.dart';
import 'package:snap_sweep/features/swipe/swipe_session.dart';

import 'helpers.dart';

void main() {
  // Runs the given swipes over the fake gallery's 3 photos.
  Future<FakeGalleryService> swipe(
    WidgetTester tester,
    List<String> tooltips, {
    bool favoritesSupported = true,
  }) async {
    final gallery = FakeGalleryService(access: GalleryAccess.granted)
      ..favoritesSupported = favoritesSupported;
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

  test('a favorite is kept, listed apart and uses the quota', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final container = ProviderContainer(overrides: await testOverrides());
    addTearDown(container.dispose);
    container.listen(swipeSessionProvider, (_, _) {});
    await container.read(swipeSessionProvider.future);
    final notifier = container.read(swipeSessionProvider.notifier);

    notifier
      ..decide(SwipeChoice.favorite)
      ..decide(SwipeChoice.delete);
    final session = container.read(swipeSessionProvider).requireValue;
    expect(session.toFavorite.map((p) => p.id), ['photo-0']);
    expect(session.toDelete.map((p) => p.id), ['photo-1']);
    expect(container.read(dailyQuotaProvider).used, 2);

    notifier
      ..undo()
      ..undo();
    expect(
      container.read(swipeSessionProvider).requireValue.toFavorite,
      isEmpty,
    );
  });

  testWidgets('favorites and deletions are applied together', (tester) async {
    final gallery = await swipe(tester, ['Favorite', 'Delete', 'Keep']);
    expect(find.text('1 photo will be added to Favorites.'), findsOneWidget);

    await tester.tap(find.text('Review 2'));
    await tester.pumpAndSettle();
    expect(find.text('1 photo to add to Favorites'), findsOneWidget);

    await tester.tap(find.text('Delete 1 photo (2.0 MB)'));
    await tester.pumpAndSettle();
    expect(gallery.favoritedIds, ['photo-0']);
    expect(gallery.deletedIds, ['photo-1']);
    expect(find.text('1 photo added to Favorites'), findsOneWidget);
  });

  testWidgets('only favorites: one neutral button, then home', (tester) async {
    final gallery = await swipe(tester, ['Favorite', 'Keep', 'Favorite']);
    await tester.tap(find.text('Review 2'));
    await tester.pumpAndSettle();
    expect(find.text('Review favorites'), findsOneWidget);

    await tester.tap(find.text('Add 2 photos to Favorites'));
    await tester.pumpAndSettle();
    expect(gallery.favoritedIds, ['photo-0', 'photo-2']);
    expect(gallery.deletedIds, isEmpty);
    expect(find.text('2 photos added to Favorites'), findsOneWidget);
    expect(find.text('Start cleaning'), findsOneWidget);
  });

  testWidgets('a cancelled delete does not favorite twice', (tester) async {
    final gallery = await swipe(tester, ['Favorite', 'Delete', 'Keep']);
    gallery.cancelDelete = true;
    await tester.tap(find.text('Review 2'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete 1 photo (2.0 MB)'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing was deleted.'), findsOneWidget);
    expect(find.text('1 photo to add to Favorites'), findsNothing);

    gallery.cancelDelete = false;
    await tester.tap(find.text('Delete 1 photo (2.0 MB)'));
    await tester.pumpAndSettle();
    expect(gallery.favoritedIds, ['photo-0']);
    expect(find.text('1 photo added to Favorites'), findsOneWidget);
  });

  testWidgets('no favorite button where the gallery has none', (tester) async {
    await swipe(tester, [], favoritesSupported: false);
    expect(find.byTooltip('Favorite'), findsNothing);
    expect(find.byTooltip('Keep'), findsOneWidget);
  });
}
