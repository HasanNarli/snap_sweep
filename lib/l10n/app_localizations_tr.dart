// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Seçki';

  @override
  String get comingSoon => 'Çok yakında';

  @override
  String get backToHome => 'Ana sayfaya dön';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get close => 'Kapat';

  @override
  String get notNow => 'Şimdi değil';

  @override
  String get privacyFootnote => 'Fotoğrafların cihazından asla çıkmaz';

  @override
  String get onboardingTitle => 'Yer aç.\nAnılarını koru.';

  @override
  String get onboardingSubtitle =>
      'Unutulmuş fotoğraflarını hızlıca kaydırarak gözden geçir.';

  @override
  String get onboardingTriageTitle => 'Zahmetsiz ayıklama';

  @override
  String get onboardingTriageBody =>
      'Tutmak için sağa, silmek için sola kaydır';

  @override
  String get onboardingUndoTitle => 'Yanlışlıkla hiçbir şey silinmez';

  @override
  String get onboardingUndoBody =>
      'Seçimlerini gözden geçir, istediğini geri al';

  @override
  String get onboardingStorageTitle => 'Anında yer kazan';

  @override
  String get onboardingStorageBody => 'Boşalttığın alanı anbean takip et';

  @override
  String get onboardingAllow => 'Fotoğraflara erişim ver';

  @override
  String get permissionTitle => 'Fotoğraflarına erişim izni ver';

  @override
  String get permissionBody =>
      'Seçki\'nin fotoğraflarını gösterebilmesi için galeri erişimi gerekiyor. Fotoğrafların telefonundan asla çıkmaz.';

  @override
  String get permissionAllow => 'Erişim ver';

  @override
  String get limitedAccessBody =>
      'Seçki yalnızca seçtiğin fotoğrafları görebiliyor.';

  @override
  String get limitedAccessAction => 'Tümüne izin ver';

  @override
  String get greetingMorning => 'Günaydın';

  @override
  String get greetingAfternoon => 'İyi günler';

  @override
  String get greetingEvening => 'İyi akşamlar';

  @override
  String get homeStorageReclaimed => 'Kazanılan alan';

  @override
  String homeThisWeek(String size) {
    return 'Bu hafta +$size';
  }

  @override
  String get homeCleaned => 'Silinen';

  @override
  String homeCleanedValue(int count) {
    return '$count fotoğraf';
  }

  @override
  String get homeSessions => 'Oturum';

  @override
  String get homeAverageSize => 'Ort. boyut';

  @override
  String get homeDailySession => 'Günlük oturum';

  @override
  String homeResetsIn(int hours, int minutes) {
    return '$hours sa $minutes dk sonra yenilenir';
  }

  @override
  String homeReviewsAvailable(int count) {
    return 'Bugün $count fotoğraf hakkın var';
  }

  @override
  String get homeStartCleaning => 'Temizliğe başla';

  @override
  String homeBatchOf(int count) {
    return '$count fotoğraf';
  }

  @override
  String get homeGetMore => 'Daha fazla al';

  @override
  String get homeSmartCategories => 'Akıllı kategoriler';

  @override
  String get outOfSwipesTitle => 'Bugünlük bu kadar';

  @override
  String outOfSwipesBody(int hours, int minutes) {
    return 'Ücretsiz hakların $hours sa $minutes dk sonra yenilenir. Devam etmek ister misin?';
  }

  @override
  String get outOfSwipesGoPro => 'Pro ile sınırsız temizle';

  @override
  String get pro => 'Pro';

  @override
  String get soon => 'Yakında';

  @override
  String get proCardTitle => 'Sınırsız temizlik';

  @override
  String get proCardBody =>
      'Günlük sınırı kaldır, akıllı kategorilerin kilidini aç.';

  @override
  String get upgrade => 'Yükselt';

  @override
  String get categoryScreenshots => 'Ekran görüntüleri';

  @override
  String get categoryScreenshotsHint => 'Fişler, capsler, eski yazışmalar';

  @override
  String get categoryVideos => 'Büyük videolar';

  @override
  String get categoryVideosHint => 'En çok yer kaplayanlar';

  @override
  String get categoryScreenRecordings => 'Ekran kayıtları';

  @override
  String get categoryScreenRecordingsHint => 'Unutulmuş kayıtlar';

  @override
  String get categoryDateRange => 'Tarih aralığı';

  @override
  String get categoryDateRangeHint => 'Bir ayı ya da tatili temizle';

  @override
  String get categoryDuplicates => 'Kopya ve benzerler';

  @override
  String get categoryDuplicatesHint => 'İkiz kareler ve seri çekimler';

  @override
  String get categoryBlurry => 'Bulanık fotoğraflar';

  @override
  String get categoryBlurryHint => 'Odak dışı ve titrek kareler';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsRestore => 'Satın alımları geri yükle';

  @override
  String get settingsPrivacy => 'Gizlilik politikası';

  @override
  String get settingsRate => 'Seçki\'yi puanla';

  @override
  String get settingsContact => 'Bize ulaş';

  @override
  String swipeCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get swipeSubtitle => 'Bugünün fotoğrafları';

  @override
  String get swipeFinish => 'Bitir';

  @override
  String get swipeDelete => 'Sil';

  @override
  String get swipeKeep => 'Tut';

  @override
  String get swipeUndo => 'Geri al';

  @override
  String swipeMarkedToast(String size) {
    return 'İşaretlendi • $size';
  }

  @override
  String get swipeNoPhotos => 'Galerinde fotoğraf bulunamadı';

  @override
  String get swipeLoadError => 'Fotoğraflar yüklenemedi';

  @override
  String get swipeDoneTitle => 'Hepsi bu kadar';

  @override
  String swipeMarkedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotoğraf silinmek üzere işaretlendi.',
      zero: 'Tüm fotoğrafları tuttun.',
    );
    return '$_temp0';
  }

  @override
  String swipeReviewAction(int count) {
    return '$count fotoğrafı gözden geçir';
  }

  @override
  String get reviewTitle => 'Silinecekler';

  @override
  String get reviewEmpty => 'Silinecek fotoğraf yok';

  @override
  String reviewSelectedOf(int selected, int total) {
    return '$total fotoğraftan $selected seçili';
  }

  @override
  String reviewPhotosSelected(int count) {
    return '$count fotoğraf seçili';
  }

  @override
  String reviewMarkedSize(String size) {
    return '$size silinecek';
  }

  @override
  String get reviewSelectAll => 'Tümünü seç';

  @override
  String get reviewDeselectAll => 'Seçimi kaldır';

  @override
  String get reviewKept => 'Tutuldu';

  @override
  String get reviewTrashNotePrefix => 'Fotoğraflar galerinin ';

  @override
  String get reviewTrashNoteBold => 'Son Silinenler';

  @override
  String get reviewTrashNoteSuffix =>
      ' klasörüne gider. Genellikle 30 gün içinde geri alabilirsin.';

  @override
  String get reviewHint => 'Korumak istediğin fotoğrafa dokun';

  @override
  String reviewDeleteAction(int count) {
    return '$count fotoğrafı sil';
  }

  @override
  String get reviewKeepAll => 'Hepsini tut';

  @override
  String get reviewNothingSelected => 'Seçili fotoğraf yok';

  @override
  String get reviewDeleteCancelled => 'Hiçbir şey silinmedi.';

  @override
  String get reviewDeleteFailed =>
      'Fotoğraflar silinemedi. Lütfen tekrar dene.';

  @override
  String get resultTitle => 'Tertemiz';

  @override
  String get resultFreed => 'alan boşaltıldı';

  @override
  String resultDeletedCount(int count) {
    return '$count fotoğraf silindi';
  }

  @override
  String get resultRestoreHint =>
      'Fikrini mi değiştirdin? Silinen fotoğrafları genellikle 30 gün boyunca galerinin çöp kutusundan geri alabilirsin.';

  @override
  String categorySummary(int count, String size) {
    return '$count öğe • $size';
  }

  @override
  String categoryLargeVideosSummary(int count, String size) {
    return '50 MB üstü $count video • $size';
  }

  @override
  String get swipeCategoryEmpty => 'Burada temizlenecek bir şey yok';

  @override
  String get paywallTitle => 'Seçki Pro';

  @override
  String get paywallSubtitle =>
      'Dilediğin kadar temizle. Her şey yine telefonunda kalır.';

  @override
  String get paywallUnlimited => 'Sınırsız temizlik';

  @override
  String get paywallUnlimitedHint => 'Günlük sınır yok';

  @override
  String get paywallCategories => 'Akıllı kategoriler';

  @override
  String get paywallCategoriesHint =>
      'WhatsApp, ekran görüntüsü, video ve tarih';

  @override
  String get planYearly => 'Yıllık';

  @override
  String get planYearlyHint => 'Yılda bir kez ödenir';

  @override
  String planPerMonth(String price) {
    return 'Aylık $price, yıllık ödenir';
  }

  @override
  String get planLifetime => 'Ömür boyu';

  @override
  String get planLifetimeHint => 'Bir kez öde, hep senin olsun';

  @override
  String get paywallContinue => 'Devam et';

  @override
  String get paywallRenewNote =>
      'Mağaza hesabının ayarlarından iptal edene kadar her yıl yenilenir.';

  @override
  String get paywallLifetimeNote => 'Tek seferlik ödeme. Abonelik yok.';

  @override
  String get paywallUnavailable => 'Satın alma şu an kullanılamıyor.';

  @override
  String get purchaseWelcome => 'Pro\'ya hoş geldin';

  @override
  String get purchaseFailed => 'Satın alma tamamlanamadı. Lütfen tekrar dene.';

  @override
  String get restoreNone => 'Önceki bir satın alma bulunamadı.';

  @override
  String get restoreDone => 'Satın alman geri yüklendi';

  @override
  String get homeUnlimited => 'Pro ile sınırsız inceleme';

  @override
  String get termsOfUse => 'Kullanım Koşulları';

  @override
  String get swipeFavorite => 'Favori';

  @override
  String get swipeFavoriteToast => 'Favorilere eklenecek';

  @override
  String swipeFavoriteCount(int count) {
    return '$count fotoğraf favorilere eklenecek.';
  }

  @override
  String get reviewFavoritesTitle => 'Favoriler';

  @override
  String reviewFavoritesSection(int count) {
    return '$count fotoğraf favorilere eklenecek';
  }

  @override
  String reviewFavoriteAction(int count) {
    return '$count fotoğrafı favorilere ekle';
  }

  @override
  String reviewFavoritesDone(int count) {
    return '$count fotoğraf favorilere eklendi';
  }

  @override
  String get reviewFavoritesFailed => 'Fotoğraflar favorilere eklenemedi.';

  @override
  String resultFavoritedCount(int count) {
    return '$count fotoğraf favorilere eklendi';
  }

  @override
  String get categoryWhatsApp => 'WhatsApp';

  @override
  String get categoryWhatsAppHint => 'Sohbetlerden gelen fotoğraf ve videolar';

  @override
  String get compressTitle => 'Videoları sıkıştır';

  @override
  String get compressHint => 'Silmeden yer aç';

  @override
  String get compressIntro =>
      'Büyük videolar telefonunda, en fazla 1080p olarak yeniden kodlanır. Her kopya tarihini ve konumunu korur; orijinaller sen silene kadar kalır.';

  @override
  String get compressEmpty => '50 MB üstü video yok';

  @override
  String get compressPick => 'Sıkıştırılacak videoları seç';

  @override
  String compressAction(int count) {
    return '$count videoyu sıkıştır';
  }

  @override
  String compressRunning(int current, int total) {
    return '$total videodan $current. sıkıştırılıyor';
  }

  @override
  String get compressStop => 'Bu videodan sonra dur';

  @override
  String get compressKeepOpen => 'Bitene kadar Seçki\'yi açık tut.';

  @override
  String get compressNotSmaller => 'Zaten küçük';

  @override
  String get compressFailed => 'Sıkıştırılamadı';

  @override
  String compressDoneTitle(int count) {
    return '$count video sıkıştırıldı';
  }

  @override
  String compressDoneBody(String size) {
    return 'Orijinalleri silerek $size yer aç. 30 gün boyunca Son Silinenler\'de kalırlar.';
  }

  @override
  String get compressNothingSaved =>
      'Bu videoların hiçbiri küçülmedi. Hiçbir şey değişmedi.';

  @override
  String compressDeleteOriginals(int count) {
    return '$count orijinali sil';
  }

  @override
  String get compressKeepOriginals => 'Orijinalleri tut';

  @override
  String resultCompressedCount(int count) {
    return '$count video sıkıştırıldı';
  }

  @override
  String get paywallCompress => 'Video sıkıştırma';

  @override
  String get paywallCompressHint => 'Silmeden yer aç';

  @override
  String get viewerFailed => 'Açılamadı';

  @override
  String get favoritesName => 'Favoriler';

  @override
  String swipeUpTarget(String name) {
    return 'Yukarı: $name';
  }

  @override
  String swipeAlbumToast(String name) {
    return '$name albümüne eklenecek';
  }

  @override
  String get albumUseFavorites => 'Albüm yerine favorilere ekle';

  @override
  String get albumAdd => 'Albüme ekle';

  @override
  String albumKeptHint(int count) {
    return 'Tuttuğun $count fotoğraf';
  }

  @override
  String albumChosen(int count, String name) {
    return '$count fotoğraf → $name';
  }

  @override
  String get albumSheetHint => 'Bir albüm seç ya da yeni bir ad yaz.';

  @override
  String get albumSheetField => 'Albüm adı';

  @override
  String get albumSheetExample => 'ör. Kapadokya 2026';

  @override
  String albumSheetAndroidNote(String name) {
    return 'Android\'de fotoğraflar Pictures/$name klasörüne taşınır.';
  }

  @override
  String get albumSheetDone => 'Tamam';

  @override
  String get albumRemove => 'Albüme ekleme';

  @override
  String albumAction(int count, String name) {
    return '$count fotoğrafı $name albümüne ekle';
  }

  @override
  String albumDone(int count, String name) {
    return '$count fotoğraf $name albümüne eklendi';
  }

  @override
  String get albumFailed => 'Fotoğraflar albüme eklenemedi.';

  @override
  String get reviewKeptTitle => 'Tutulanlar';
}
