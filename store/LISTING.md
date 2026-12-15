# Store listing

Copy-paste source for App Store Connect and Google Play Console. Turkish (TR)
is the primary language, English (EN) the second. Character counts are checked
against each field's limit. Prices are left out of the copy on purpose; the
stores show them.

Screenshots: `store/ios/<lang>/` (App Store, iPhone 6.9") and
`store/android/<lang>/` (Play, plus `feature_graphic.png`). Rebuild with
`tool/store/README.md` once real prices are set.

Links used below:

- Support: https://hasannarli.github.io/snap_sweep/
- Privacy policy: https://hasannarli.github.io/snap_sweep/privacy.html
- Terms of use: https://hasannarli.github.io/snap_sweep/terms.html
- Support email: hasannarli1905@gmail.com

---

## App Store Connect

| Field | TR | EN |
|---|---|---|
| Name (30) | SnapSweep: Galeri Temizle | SnapSweep: Photo Cleaner |
| Subtitle (30) | Kaydır, sil, yer aç | Swipe to free up space |
| Primary category | Fotoğraf ve Video | Photo & Video |
| Secondary category | Araçlar | Utilities |
| Support URL | Support link above | Support link above |
| Privacy policy URL | Privacy link above | Privacy link above |
| Copyright | 2026 Hasan Narlı | 2026 Hasan Narlı |

Keywords (100, comma-separated, no spaces; words already in the name or
subtitle are left out because Apple indexes those anyway):

- TR: `fotoğraf,depolama,hafıza,temizleyici,ekran görüntüsü,video,albüm,düzenle,boş alan,resim`
- EN: `gallery,clean,storage,delete,photos,screenshots,videos,camera roll,declutter,organize,album,memory`

Promotional text (170, can be changed without a new release):

- TR: Fotoğraflarını tek tek kaydır: sola sil, sağa tut. Silmeden önce hepsini gözden geçir, boşalan alanı gör. Reklam yok, fotoğrafların telefonundan çıkmaz.
- EN: Swipe through your photos: left to delete, right to keep. Review before anything goes, see the space you free. No ads, and your photos never leave your phone.

What's new (1.0):

- TR: SnapSweep'in ilk sürümü. Keyifli temizlikler!
- EN: The first release of SnapSweep. Happy cleaning!

### Description (TR)

```
Galerin dolup taştı ama hangi fotoğrafı sileceğine karar vermek yorucu mu? SnapSweep fotoğraflarını tek tek önüne getirir: sola kaydır sil, sağa kaydır tut. Birkaç dakikada telefonunda yer açarsın.

NASIL ÇALIŞIR
• Kaydır: Galerinden rastgele seçilen fotoğraflar kart kart gelir. Sola kaydır sil, sağa kaydır tut. Yanlış mı kaydırdın? Tek dokunuşla geri al.
• Gözden geçir: Oturum sonunda işaretlediklerini bir arada görürsün. İstediğini koru, gerisini tek onayla sil.
• Yer aç: Silinen fotoğraflar galerinin "Son Silinenler" klasörüne gider; genellikle 30 gün içinde geri alabilirsin. Ne kadar yer açtığını ana ekranda takip edersin.

GİZLİLİĞİN ÖNCE GELİR
• Fotoğrafların telefonundan asla çıkmaz. Sunucu yok, yükleme yok, hesap yok.
• Hiç reklam yok, takip yok.

ÜCRETSİZ
• Her gün 20 fotoğraf. Hakların her gece yarısı yenilenir.

SNAPSWEEP PRO
• Sınırsız temizlik: günlük sınır yok.
• Akıllı kategoriler: ekran görüntüleri, büyük videolar, ekran kayıtları ve seçtiğin tarih aralığı.
• Yıllık abonelik veya tek seferlik ömür boyu satın alma.

Türkçe ve İngilizce, açık ve koyu tema.

Yıllık abonelik, dönem bitiminden en az 24 saat önce iptal edilmezse otomatik olarak yenilenir. Ödeme, satın almayı onayladığında Apple hesabından alınır. Aboneliğini App Store hesap ayarlarından yönetebilir ve iptal edebilirsin.

Kullanım Koşulları: https://hasannarli.github.io/snap_sweep/terms.html
Gizlilik Politikası: https://hasannarli.github.io/snap_sweep/privacy.html
```

### Description (EN)

```
Is your gallery overflowing, but deciding what to delete feels like a chore? SnapSweep shows you your photos one at a time: swipe left to delete, right to keep. Free up space in minutes.

HOW IT WORKS
• Swipe: Random photos from your gallery come up as cards. Left to delete, right to keep. Swiped the wrong way? Undo with one tap.
• Review: At the end of a session you see everything you marked. Keep any you like, delete the rest with one confirmation.
• Free up space: Deleted photos go to your gallery's "Recently Deleted" folder, where you can usually recover them for 30 days. Track how much space you've freed on the home screen.

YOUR PRIVACY COMES FIRST
• Your photos never leave your phone. No server, no upload, no account.
• No ads, no tracking.

FREE
• 20 photos every day. Your reviews renew every midnight.

SNAPSWEEP PRO
• Unlimited cleaning: no daily limit.
• Smart categories: screenshots, large videos, screen recordings and any date range you pick.
• Yearly subscription or a one-time lifetime purchase.

Turkish and English, light and dark themes.

The yearly subscription renews automatically unless cancelled at least 24 hours before the end of the current period. Payment is charged to your Apple account when you confirm the purchase. You can manage and cancel your subscription in your App Store account settings.

Terms of Use: https://hasannarli.github.io/snap_sweep/terms.html
Privacy Policy: https://hasannarli.github.io/snap_sweep/privacy.html
```

### In-app purchases

| | Yearly | Lifetime |
|---|---|---|
| Type | Auto-renewable subscription | Non-consumable |
| Product ID (suggested) | `snapsweep_pro_yearly` | `snapsweep_pro_lifetime` |
| Subscription group | SnapSweep Pro | – |
| Display name TR (30) | SnapSweep Pro Yıllık | SnapSweep Pro Ömür Boyu |
| Display name EN (30) | SnapSweep Pro Yearly | SnapSweep Pro Lifetime |
| Description TR (45) | Sınırsız temizlik ve akıllı kategoriler | Bir kez öde, Pro hep senin olsun |
| Description EN (45) | Unlimited cleaning and smart categories | Pay once, keep Pro forever |

In RevenueCat, attach both products to the `premium` entitlement and add them to
the current offering as the `annual` and `lifetime` packages. Use the same
product IDs in Google Play.

### App Privacy

Data collected: **Purchases → Purchase History** only (through RevenueCat).

| Question | Answer |
|---|---|
| Uses | App Functionality, Analytics |
| Linked to the user's identity | No (the app uses RevenueCat's anonymous user IDs) |
| Used for tracking | No |

Everything else (contact info, location, identifiers, usage data, diagnostics,
photos) is **not collected**: photos are only read on the device.

### Age rating

Answer "None" to every content question. Result: 4+.

### App Review notes

```
SnapSweep helps users delete unwanted photos. It needs photo library access to show photos and delete the ones the user marks. Nothing is uploaded; there is no server, no login and no ads.

How to test:
1. Allow photo access on the first screen.
2. Tap "Start cleaning", swipe left on a few photos (marked for deletion) and right on others.
3. Tap "Finish" or review at the end; tap "Delete". iOS shows its own confirmation and the photos move to Recently Deleted.

Pro: open the paywall from "Upgrade" on the home screen or from any smart category. Both the yearly subscription and the lifetime purchase can be tested with a sandbox account; "Restore purchases" is in Settings (top-right icon on the home screen).
```

Export compliance: already answered in `Info.plist` (`ITSAppUsesNonExemptEncryption = NO`).

---

## Google Play Console

| Field | TR | EN |
|---|---|---|
| App name (30) | SnapSweep: Galeri Temizle | SnapSweep: Photo Cleaner |
| Short description (80) | Fotoğraflarını kaydırarak temizle, telefonunda yer aç. Reklam yok. | Swipe through your photos, delete the clutter, free up space. No ads. |
| Full description (4000) | TR description above, replacing "Apple hesabından" with "Google Play hesabından" and "App Store hesap ayarlarından" with "Google Play hesap ayarlarından" | EN description above, replacing "Apple account" with "Google Play account" and "App Store account settings" with "Google Play account settings" |
| Category | Fotoğrafçılık | Photography |
| Contact email | Support email above | Support email above |
| Website | Support link above | Support link above |
| Privacy policy | Privacy link above | Privacy link above |

### App content

| Section | Answer |
|---|---|
| Ads | No, the app does not contain ads |
| App access | **Yes, restricted parts:** Pro is paid (Play's form lists subscriptions and one-time products as restricted). No login; leave credentials empty and use the reviewer instructions below |
| Target audience | 18 and over (keeps the app out of Families policy requirements) |
| Content rating (IARC) | Utility; answer "No" to every content question. Expected: PEGI 3 / Everyone |
| News app | No |
| Government app | No |
| Financial features | No |
| Health | No |

### App access: reviewer instructions

Instruction name: `SnapSweep Pro features` (Play allows 500 characters)

```
No login needed. Everything is free except Pro. Free: 20 photos/day. Tap "Start cleaning", swipe left to mark for deletion, right to keep, then "Finish" to review and delete (Android asks to confirm). Pro, bought via Google Play Billing (yearly or lifetime), removes the daily limit and unlocks smart categories (Screenshots, Large videos, Screen recordings, Date range). Open it from "Upgrade" on home or by tapping a category. "Restore purchases" is in Settings (top-right icon).
```

### Data safety

| Question | Answer |
|---|---|
| Does the app collect or share required user data? | Yes |
| Is all collected data encrypted in transit? | Yes |
| Can users request that their data be deleted? | Yes, by email to the support address (delete the customer in RevenueCat) |

Data types: **Financial info → Purchase history** only.

| Question | Answer |
|---|---|
| Collected or shared | Collected (not shared) |
| Processed ephemerally | No |
| Required or optional | Required |
| Purposes | App functionality, Analytics |

Photos and videos are **not** collected: the app reads them only on the device.

### Photo and video permissions declaration

Play asks apps that request `READ_MEDIA_IMAGES` / `READ_MEDIA_VIDEO` why they
need broad access. Suggested answer:

```
SnapSweep is a photo gallery cleaner. Its core purpose is to show the user's photos and videos one by one so the user can decide which to keep and which to delete, then delete the chosen items in bulk. It also groups screenshots, large videos and screen recordings across the whole library so they can be cleaned. This requires reading and deleting media across the entire library, which the system photo picker cannot do. All processing happens on the device; nothing is uploaded.
```
