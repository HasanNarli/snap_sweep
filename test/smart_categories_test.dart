import 'package:flutter_test/flutter_test.dart';
import 'package:snap_sweep/features/filters/media_filter.dart';
import 'package:snap_sweep/features/gallery/gallery_photo.dart';
import 'package:snap_sweep/features/gallery/gallery_service.dart';

import 'helpers.dart';

void main() {
  FakeGalleryService galleryWithScreenshots() =>
      FakeGalleryService(access: GalleryAccess.granted)
        ..categories[MediaCategory.screenshots] = [
          for (var i = 0; i < 120; i++)
            GalleryPhoto(id: 'shot-$i', createdAt: DateTime(2025, 1, 1)),
        ];

  Future<void> openHome(WidgetTester tester, {required bool premium}) async {
    await tester.pumpWidget(
      testApp(
        await testOverrides(
          gallery: galleryWithScreenshots(),
          onboarded: true,
          premium: premium,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Screenshots'), 200);
    // Fully on screen so taps land on the row.
    await tester.ensureVisible(find.text('Screenshots'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows real counts and sizes', (tester) async {
    await openHome(tester, premium: false);
    expect(find.text('120 items • 240 MB'), findsOneWidget);
  });

  testWidgets('free users see the paywall', (tester) async {
    await openHome(tester, premium: false);
    await tester.tap(find.text('Screenshots'));
    await tester.pumpAndSettle();
    expect(find.text('SnapSweep Pro'), findsOneWidget);
  });

  testWidgets('premium opens the whole category', (tester) async {
    await openHome(tester, premium: true);
    await tester.tap(find.text('Screenshots'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 120'), findsOneWidget);
    expect(find.text('Screenshots'), findsOneWidget);
  });

  testWidgets('WhatsApp media is its own category, listed first', (
    tester,
  ) async {
    final gallery = FakeGalleryService(access: GalleryAccess.granted)
      ..categories[MediaCategory.whatsapp] = [
        for (var i = 0; i < 30; i++)
          GalleryPhoto(id: 'wa-$i', createdAt: DateTime(2024, 6, 1)),
      ];
    await tester.pumpWidget(
      testApp(
        await testOverrides(gallery: gallery, onboarded: true, premium: true),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('WhatsApp'), 200);
    await tester.ensureVisible(find.text('WhatsApp'));
    await tester.pumpAndSettle();
    expect(find.textContaining('30 items • '), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('WhatsApp')).dy,
      lessThan(tester.getTopLeft(find.text('Screenshots')).dy),
    );

    await tester.tap(find.text('WhatsApp'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 30'), findsOneWidget);
  });

  testWidgets('an empty WhatsApp category explains itself', (tester) async {
    await tester.pumpWidget(
      testApp(await testOverrides(onboarded: true, premium: true)),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('WhatsApp'), 200);
    expect(find.text('Photos and videos from your chats'), findsOneWidget);
  });
}
