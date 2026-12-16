# Seçki

App name **Seçki** (store name "Seçki: Galeri Temizle"), renamed from SnapSweep in Dec 2026. Code identifiers keep the old ASCII name on purpose: repo `snap_sweep`, bundle/package `com.hasannarli.snapsweep`, `SnapSweepApp`, channel `snapsweep/media`, product ids `snapsweep_pro_*`. Only user-facing text says Seçki.

Tinder-style photo gallery cleaner (Flutter, Android + iOS).
Repo: https://github.com/HasanNarli/snap_sweep

## Project rules

- **Everything in English:** variables, functions, classes, files, folders, architecture names, comments, commit messages, branch names, docs. No Turkish identifiers anywhere in code.
- **Comments:** short, one-line comments where they help. No long comment blocks.
- **User-facing text** is the only exception: it is localized (TR + EN) via ARB files, never hard-coded in widgets.
- **Chat with the user in Turkish.**
- **Work autonomously:** the user may leave mid-task. Don't stop to ask for routine permissions or confirmations; finish the task, verify it (`flutter analyze`, build/tests), then report. Ask only for real product decisions.
- **Never commit or push on your own.** Leave changes uncommitted so the user can review them; commit/push only when the user explicitly asks.

## Product decisions

- **Swipe:** left = delete, right = keep. Swiping does not delete immediately; the photo is added to a "to delete" list.
- **Batch delete:** At the end of a session a "Review" screen lists the marked photos; one system confirmation deletes them all. Undo button available while swiping.
- **Free tier:** 20 random photos per day (ungrouped, from the whole gallery), resetting at local midnight. No ads of any kind (decided Dec 2026: ad revenue in TR is negligible and hurts the experience).
- **Premium (subscription):** Unlimited swipes + filters: screenshots, screen recordings, videos, date range. Similar/duplicate detection deferred to v1.1.
- **Premium filters:** a category is one continuous session (no batches, no quota), oldest first, loaded 50 at a time. "Large videos" = videos of 50 MB or more. Home shows each category's count and size.
- **Pricing:** Yearly + lifetime (one-time). NO weekly plan. Competitive TR pricing; exact TRY prices set near release.
- **Positioning:** "Your photos never leave your phone" (no server), show freed space (MB/GB), no ads for anyone.
- **Permissions:** Request full gallery access; handle limited (iOS "selected photos", Android 14 partial) and denied states properly.

## Design language

- **Source of truth:** the user's Stitch design in Figma: https://www.figma.com/design/2ww8YFJYfyUuVyIfxpNyh2 (frames: Onboarding 1:2, Home 1:69, Swipe 1:248, Review 1:328). Read it via Figma MCP before changing a screen.
- **Direction:** warm, editorial, calm premium. Light from the design; dark is a derived warm twin. Follows system mode.
- **Font:** SF Pro (system font) on iOS; Inter 300–700 on Android (bundled in `assets/fonts`, OFL), since SF Pro's license forbids non-Apple platforms. Big light numerals (e.g. "1.2 GB"); text styles live in `AppTheme._textTheme`.
- **Colors:** semantic tokens in `AppPalette` (background #F9F8F5, surface, border #EBE6DF, fill #F4F1EB, track, label #1A1A1A, secondary #7A756D, tertiary, accent brown #8A5A36, accentSoft, delete #E03838, keep #10B981). Primary buttons are ink (`cta`), inverted in dark. Never hard-code colors in widgets.
- **Components:** white cards with hairline borders (`palette.card()`), grouped lists (`GroupedSection`/`GroupedRow`/`IconTile`/`TagLabel`), `Frosted` pills, `RoundIconButton`.
- **No bottom tab bar** (keeps the screen count low and the swipe screen immersive).
- **Not in v1:** duplicate/blurry detection is shown as "Soon" rows only; never claim it in copy.
- **Motion & feel:** Cupertino page transitions and bouncing scroll on both platforms, haptics on decisions.
- **Restraint:** simple iOS look built from cards and sheets, warm brown/beige/amber palette, premium but quiet. Not a flashy "AI app": no gradients-for-show, no decorative or looping animation, no wall of text. Short copy, one clear action per screen.
- **Performance first, always:** smooth scrolling and swiping beat visual extras; never add an effect that costs frames.

## Screens (keep the count minimal)

1. **Onboarding + permission** – photo stack hero, "Clear space. Keep memories.", 3 feature rows, "Allow Photo Access" / "Not Now"; permission screen when denied.
2. **Home** – greeting, storage reclaimed card (+this week chip, cleaned/sessions/avg size), daily session card (resets countdown, progress, "Start cleaning"), smart categories (Pro locked; duplicates/blurry "Soon"), upgrade card.
3. **Swipe** – "7 of 20" header, 4:5 card with frosted date • size pill, delete/undo/keep controls, "Marked • 4.2 MB" toast, "Finish".
4. **Review & delete** – grid with per-photo size labels and Kept state, select/deselect all, trash note, "Delete 10 photos (216.7 MB)" + "Keep all", then result screen.
5. **Paywall** – Phase 6.
- **Settings** – bottom sheet: restore purchases, privacy policy, rate app, contact.

Out of swipes: bottom sheet → reset countdown, [Premium: unlimited] / [Not now].

## Tech stack

- `photo_manager` – permissions, asset listing, thumbnails, deletion
- `flutter_card_swiper` – card stack
- `flutter_riverpod` – state management
- `shared_preferences` – daily swipe counter, stats
- `purchases_flutter` (RevenueCat) – subscriptions behind `PurchaseService` (faked in tests). Entitlement id `premium`; the current offering's `annual` and `lifetime` packages feed the paywall. API keys come from `env/local.json` (`REVENUECAT_IOS_KEY`, `REVENUECAT_ANDROID_KEY`); without them the app runs as free tier.
- **Flutter version:** 3.47.x (CI pins 3.47.9). 3.50 deprecates `package:flutter/material.dart`; migrating to `material_ui` is a separate task.
- Localization: TR + EN from the start (`flutter_localizations` + ARB)
- Random pick: never load the whole gallery into memory; get the total count, fetch assets at random indexes.

## Roadmap

- [x] Phase 0 – Foundation: theme, folder structure, routing, TR/EN
- [x] Phase 1 – Onboarding + permission (full/limited/denied)
- [x] Phase 2 – Swipe screen: random daily batch, swipe, undo, to-delete list
- [x] Phase 3 – Review & batch delete, freed space, result screen
- [x] Phase 4 – Home: daily swipes, stats, locked categories
- [x] Phase 5 – Polish: icon, splash, real-device testing, large-gallery performance
- [ ] Phase 6 – Premium (RevenueCat) + paywall + filters
- [ ] Phase 7 – Release: privacy policy, store assets, Android first then iOS
- [ ] v1.1 – Similar/duplicate photo detection

Tick the box when a phase is done.

## Dev environment

- Windows (Android) + Mac (iOS build/test).
- Design: Google Stitch → Figma; if a Figma link is given, read it via Figma MCP and implement in Flutter.
- Bundle ID: `com.hasannarli.snapsweep` (iOS and Android)
- Website: `docs/` served by GitHub Pages at https://hasannarli.github.io/snap_sweep/ (support, privacy policy, terms; TR + EN on one page each). The app links to it via `AppConfig`; support email `AppConfig.supportEmail`.
- Build flags: `env/local.json` (git-ignored; template `env/local.example.json`) via `--dart-define-from-file`. `FORCE_PREMIUM: true` unlocks premium in debug/profile builds; release builds ignore it. For TestFlight, build with `--dart-define=TESTER_PRO=true`: Pro unlocks only when iOS reports a TestFlight install (sandbox receipt), so the same build stays locked if sent to the App Store. VS Code launch configs in `.vscode/launch.json` pass the file.
- Claude Code permissions: safe shared rules in `.claude/settings.json` (destructive git commands denied); broad personal allows go in the git-ignored `.claude/settings.local.json`.
