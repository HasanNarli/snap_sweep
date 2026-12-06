import 'package:flutter_test/flutter_test.dart';
import 'package:snap_sweep/features/ads/ad_service.dart';
import 'package:snap_sweep/features/gallery/gallery_service.dart';

import 'helpers.dart';

void main() {
  const today = '2026-10-04';

  testWidgets('swipes use the quota and undo refunds it', (tester) async {
    await tester.pumpWidget(testApp(await testOverrides(onboarded: true)));
    await tester.pumpAndSettle();
    expect(find.text('15 reviews available today'), findsOneWidget);

    await tester.tap(find.text('Start cleaning'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Keep'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('14 reviews available today'), findsOneWidget);
    expect(find.text('14 / 15'), findsOneWidget);
  });

  testWidgets('batch is capped by what is left today', (tester) async {
    final gallery = FakeGalleryService(
      access: GalleryAccess.granted,
      photoCount: 10,
    );
    await tester.pumpWidget(
      testApp(
        await testOverrides(
          gallery: gallery,
          onboarded: true,
          prefs: {'quota_day': today, 'quota_used': 13},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Batch of 2'), findsOneWidget);

    await tester.tap(find.text('Start cleaning'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 2'), findsOneWidget);
  });

  testWidgets('exhausted quota opens the out-of-swipes sheet', (tester) async {
    await tester.pumpWidget(
      testApp(
        await testOverrides(
          onboarded: true,
          prefs: {'quota_day': today, 'quota_used': 15},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('0 reviews available today'), findsOneWidget);
    expect(find.text('Get more'), findsOneWidget);

    await tester.tap(find.text('Start cleaning'));
    await tester.pumpAndSettle();
    expect(find.text("That's it for today"), findsOneWidget);
    // 10:00 -> midnight.
    expect(
      find.text('Your free reviews reset in 14h 0m. Want to keep going?'),
      findsOneWidget,
    );
    expect(find.text('Watch an ad for +10'), findsOneWidget);
    expect(find.text('Go unlimited with Pro'), findsOneWidget);
  });

  Future<FakeAdService> openOutOfSwipes(
    WidgetTester tester, {
    RewardOutcome outcome = RewardOutcome.earned,
    int adsWatched = 0,
  }) async {
    final ads = FakeAdService(outcome: outcome);
    await tester.pumpWidget(
      testApp(
        await testOverrides(
          ads: ads,
          onboarded: true,
          prefs: {
            'quota_day': today,
            // Everything used, including any bonus already earned.
            'quota_used': 15 + adsWatched * 10,
            'quota_bonus': adsWatched * 10,
            'quota_ads': adsWatched,
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start cleaning'));
    await tester.pumpAndSettle();
    return ads;
  }

  testWidgets('a watched ad adds swipes and starts a session', (tester) async {
    final ads = await openOutOfSwipes(tester);

    await tester.tap(find.text('Watch an ad for +10'));
    await tester.pumpAndSettle();
    expect(ads.shown, 1);
    expect(find.text('+10 reviews added'), findsOneWidget);
    // Fake gallery has 3 photos; the new batch fits in the bonus.
    expect(find.text('1 of 3'), findsOneWidget);
  });

  testWidgets('closing the ad early keeps the sheet open', (tester) async {
    await openOutOfSwipes(tester, outcome: RewardOutcome.dismissed);

    await tester.tap(find.text('Watch an ad for +10'));
    await tester.pumpAndSettle();
    expect(find.text("That's it for today"), findsOneWidget);
    expect(find.textContaining('No ad is available'), findsNothing);
  });

  testWidgets('a missing ad shows a message instead', (tester) async {
    await openOutOfSwipes(tester, outcome: RewardOutcome.unavailable);

    await tester.tap(find.text('Watch an ad for +10'));
    await tester.pumpAndSettle();
    expect(
      find.text('No ad is available right now. Please try again later.'),
      findsOneWidget,
    );
    expect(find.text("That's it for today"), findsOneWidget);
  });

  testWidgets('after two ads only Pro is offered', (tester) async {
    await openOutOfSwipes(tester, adsWatched: 2);

    expect(find.text('Watch an ad for +10'), findsNothing);
    expect(find.textContaining("You've used today's ad bonus"), findsOneWidget);
    expect(find.text('Go unlimited with Pro'), findsOneWidget);
  });
}
