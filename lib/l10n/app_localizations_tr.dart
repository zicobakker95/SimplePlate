// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'PlateSimple';

  @override
  String get cancel => 'İptal';

  @override
  String get save => 'Kaydet';

  @override
  String get delete => 'Sil';

  @override
  String get update => 'Güncelle';

  @override
  String get reset => 'Sıfırla';

  @override
  String get remove => 'Kaldır';

  @override
  String get edit => 'Düzenle';

  @override
  String get add => 'Ekle';

  @override
  String get logAction => 'Kaydet';

  @override
  String get getStarted => 'Başla';

  @override
  String get continueLabel => 'Devam';

  @override
  String get letsGo => 'Hadi başlayalım!';

  @override
  String get skipForNow => 'Şimdilik atla';

  @override
  String get openSettings => 'Ayarları aç';

  @override
  String get tryAgain => 'Tekrar dene';

  @override
  String get navToday => 'Bugün';

  @override
  String get navHistory => 'Geçmiş';

  @override
  String get navGoals => 'Hedefler';

  @override
  String get macroCalories => 'Kalori';

  @override
  String get macroProtein => 'Protein';

  @override
  String get macroCarbs => 'Karb.';

  @override
  String get macroFat => 'Yağ';

  @override
  String get fieldCalories => 'Kalori';

  @override
  String get fieldProtein => 'Protein';

  @override
  String get fieldCarbohydrates => 'Karbonhidrat';

  @override
  String get fieldFat => 'Yağ';

  @override
  String get fieldDailyCalories => 'Günlük kalori';

  @override
  String get fieldProteinPct => 'Protein %';

  @override
  String get fieldCarbsPct => 'Karbonhidrat %';

  @override
  String get fieldFatPct => 'Yağ %';

  @override
  String get calculatedCalories => 'Hesaplanan kalori';

  @override
  String get goalModeManual => 'Manuel';

  @override
  String get goalModePercent => '% → Makrolar';

  @override
  String get goalModeMacros => 'Makrolar → kcal';

  @override
  String get goalModeManualDesc => 'Kalori ve makro gramlarını doğrudan gir.';

  @override
  String get goalModePercentDesc =>
      'Toplam kaloriyi ve yüzde dağılımını gir, gramlar anında hesaplanır.';

  @override
  String get goalModeMacrosDesc =>
      'Makro gramlarını gir, toplam kalori anında hesaplanır.';

  @override
  String get pctTotalOk => 'Yüzdelerin toplamı %100 ✓';

  @override
  String pctTotalOff(int sum) {
    return 'Yüzdelerin toplamı %$sum (%100 olmalı)';
  }

  @override
  String pctHintProtein(int grams) {
    return '  → $grams g protein';
  }

  @override
  String pctHintCarbs(int grams) {
    return '  → $grams g karbonhidrat';
  }

  @override
  String pctHintFat(int grams) {
    return '  → $grams g yağ';
  }

  @override
  String get welcomeTitle => 'PlateSimple\'a hoş geldin';

  @override
  String get welcomeSubtitle =>
      'Hızlı ve sade kalori takibi.\nÜcretsiz barkod tarama. Gereksiz kalabalık yok.';

  @override
  String get onbSetGoalsTitle => 'Günlük hedeflerini belirle';

  @override
  String get onbSetGoalsSubtitle =>
      'Bunları istediğin zaman Hedefler bölümünden değiştirebilirsin.';

  @override
  String get onbStayOnTrackTitle => 'Düzenini koru';

  @override
  String get onbStayOnTrackBody =>
      'Öğünlerini kaydetmeyi hatırlatabilmemiz ve serini koruyabilmen için bildirimlere izin ver.';

  @override
  String get goalsDailyTargets => 'Günlük beslenme hedefleri';

  @override
  String get goalsChooseHow => 'Hedeflerini nasıl belirlemek istediğini seç.';

  @override
  String get goalsCalcTdee => 'TDEE / BMI ile hesapla';

  @override
  String get goalsSaveBtn => 'Hedefleri kaydet';

  @override
  String get goalsSavedSnack => 'Hedefler kaydedildi!';

  @override
  String get waterTrackingTitle => 'Su takibi';

  @override
  String get waterTrackingSubtitle =>
      'Günlük su tüketimini ana ekranda takip et.';

  @override
  String get waterShowTracker => 'Su takibini göster';

  @override
  String get waterShowTrackerSub => 'Bugün ekranında su kartını gösterir';

  @override
  String get waterDailyGoal => 'Günlük hedef';

  @override
  String get waterGlassesUnit => 'bardak';

  @override
  String get water => 'Su';

  @override
  String waterCount(int glasses, int goal) {
    return '$glasses / $goal bardak';
  }

  @override
  String get resetWaterTitle => 'Su sıfırlansın mı?';

  @override
  String get resetWaterBody => 'Bugünkü su sayısı 0\'a döndürülsün mü?';

  @override
  String get reminderTitle => 'Günlük hatırlatıcı';

  @override
  String get reminderSubtitle =>
      'Öğünlerini kaydetmen için günlük küçük bir hatırlatma al.';

  @override
  String get reminderEnable => 'Hatırlatıcıyı aç';

  @override
  String get reminderEnableSub => 'Günlük bildirim gönderir';

  @override
  String get reminderTimeLabel => 'Hatırlatma saati';

  @override
  String get feedbackTitle => 'Geri bildirim';

  @override
  String get feedbackBody =>
      'Ben bağımsız bir geliştiriciyim ve geri bildirimin PlateSimple\'ı daha iyi yapmama yardımcı oluyor. Bir dakikadan az sürer!';

  @override
  String get feedbackShare => 'Geri bildirim gönder';

  @override
  String get rateApp => 'PlateSimple\'ı değerlendir';

  @override
  String get rateAppSub =>
      'Bir yorum, başkalarının PlateSimple\'ı bulmasına yardımcı olur';

  @override
  String get dataExportTitle => 'Yedekleme ve dışa aktarma';

  @override
  String get dataExportSubtitle =>
      'Verilerin bu cihazda kalır. Güvenli bir yerde bir kopyasını sakla.';

  @override
  String get exportCsv => 'CSV olarak dışa aktar';

  @override
  String get exportCsvSub => 'Elektronik tabloyla uyumlu biçim';

  @override
  String get aboutTitle => 'PlateSimple hakkında';

  @override
  String get moreFromZiba => 'ZiBa\'dan daha fazlası';

  @override
  String appVersion(String version) {
    return 'Sürüm $version';
  }

  @override
  String get foodDataCredit =>
      'Gıda verileri Open Food Facts\'ten (openfoodfacts.org) alınır: herkesin katkıda bulunduğu açık bir veritabanı.';

  @override
  String get premiumBannerUpgradeTitle => 'Premium\'a geç';

  @override
  String get premiumBannerMemberTitle => 'Premium üyesisin';

  @override
  String get premiumBannerUpgradeSub =>
      'Haftalık analizler · Kilo trendi · Sağlık senkronu · Reklamsız';

  @override
  String get premiumBannerMemberSub =>
      'Haftalık analizler · Kilo trendi · Sağlık senkronu · Reklamsız';

  @override
  String get tdeeTitle => 'TDEE hesaplayıcı';

  @override
  String get tdeeSubtitle =>
      'Toplam Günlük Enerji Harcamanı (TDEE) hesaplamak ve kalori hedefini otomatik ayarlamak için bilgilerini gir.';

  @override
  String get sexMale => 'Erkek';

  @override
  String get sexFemale => 'Kadın';

  @override
  String get fieldAge => 'Yaş';

  @override
  String get fieldHeight => 'Boy';

  @override
  String get fieldWeight => 'Kilo';

  @override
  String get unitYears => 'yıl';

  @override
  String get activityLevelLabel => 'Aktivite düzeyi';

  @override
  String get goalLabel => 'Hedef';

  @override
  String get calculate => 'Hesapla';

  @override
  String get tdeeInvalid => 'Lütfen tüm alanlara geçerli değerler gir.';

  @override
  String get yourResults => 'Sonuçların';

  @override
  String get bmrLabel => 'BMR (bazal metabolizma hızı)';

  @override
  String get tdeeMaintenance => 'TDEE (koruma)';

  @override
  String get tdeeNoteUnderweight =>
      'Kilon zaten biraz düşük, bu yüzden bu hedef onu azaltmak yerine koruyor.';

  @override
  String get tdeeNoteMinor =>
      'Hâlâ büyüme çağındasın, bu yüzden bu hedef kaloriyi kısmak yerine ihtiyacını karşılıyor.';

  @override
  String get bmiLabel => 'BMI';

  @override
  String get suggestedGoals => 'Önerilen hedefler';

  @override
  String get applyGoals => 'Bu hedefleri uygula';

  @override
  String get tdeeAppliedSnack => 'Hedefler TDEE hesaplayıcıdan güncellendi!';

  @override
  String get activitySedentary => 'Hareketsiz (az veya hiç egzersiz yok)';

  @override
  String get activityLight => 'Hafif aktif (haftada 1–3 gün)';

  @override
  String get activityModerate => 'Orta derecede aktif (haftada 3–5 gün)';

  @override
  String get activityVery => 'Çok aktif (haftada 6–7 gün)';

  @override
  String get activityExtra => 'Son derece aktif (fiziksel iş + antrenman)';

  @override
  String get goalLose => 'Kilo ver';

  @override
  String get goalMaintain => 'Kiloyu koru';

  @override
  String get goalGain => 'Kilo al';

  @override
  String get bmiUnderweight => 'Zayıf';

  @override
  String get bmiNormal => 'Normal kilo';

  @override
  String get bmiOverweight => 'Fazla kilolu';

  @override
  String get bmiObese => 'Obez';

  @override
  String get todayShareTooltip => 'Gününü paylaş';

  @override
  String get todayCopyTooltip => 'Dünkü öğünleri kopyala';

  @override
  String get logFood => 'Yemek kaydet';

  @override
  String get emptyTodayTitle => 'Bugün henüz bir şey kaydedilmedi';

  @override
  String get emptyTodayBody =>
      'Kalori ve makro takibine başlamak için ilk öğününü kaydet.';

  @override
  String get copyYesterdayTitle => 'Dün kopyalansın mı?';

  @override
  String copyYesterdayBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dünden bugüne $count öğe kopyalansın mı?',
      one: 'Dünden bugüne 1 öğe kopyalansın mı?',
    );
    return '$_temp0';
  }

  @override
  String get copyYesterdayNone => 'Dün hiç kayıt yapılmadı.';

  @override
  String get copyAction => 'Kopyala';

  @override
  String copiedSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dünden $count öğe kopyalandı.',
      one: 'Dünden 1 öğe kopyalandı.',
    );
    return '$_temp0';
  }

  @override
  String get kcalEaten => 'kcal alındı';

  @override
  String get netKcal => 'net kcal';

  @override
  String kcalLeft(int n) {
    return '$n kaldı';
  }

  @override
  String kcalOver(int n) {
    return '$n fazla';
  }

  @override
  String kcalBurnedLine(int n) {
    return '−$n yakıldı';
  }

  @override
  String get bodyWeight => 'Vücut kilosu';

  @override
  String get notLoggedToday => 'Bugün kaydedilmedi';

  @override
  String get logWeight => 'Kilo kaydet';

  @override
  String get weightInvalid => 'Geçerli bir kilo gir.';

  @override
  String weightSubtitleToday(String kg) {
    return '$kg  ·  bugün kaydedildi';
  }

  @override
  String weightSubtitleDate(String kg, String date) {
    return '$kg  ·  kaydedildi: $date';
  }

  @override
  String get healthSync => 'Sağlık senkronu';

  @override
  String get healthConnectApple =>
      'Yakılan kalorileri almak ve beslenme verilerini senkronize etmek için Apple Health\'i bağla.';

  @override
  String get healthConnectGoogle =>
      'Yakılan kalorileri almak ve beslenme verilerini senkronize etmek için Health Connect\'i bağla.';

  @override
  String get connectHealth => 'Sağlık\'ı bağla';

  @override
  String get healthDeniedIos =>
      'Erişim vermek için Ayarlar → Gizlilik ve Güvenlik → Sağlık → PlateSimple yolunu izle.';

  @override
  String get healthDeniedAndroid =>
      'Health Connect\'i açıp PlateSimple\'a izin ver.';

  @override
  String get statSteps => 'Adım';

  @override
  String get statBurned => 'Yakılan';

  @override
  String get syncNutrition => 'Beslenmeyi Sağlık\'a senkronize et';

  @override
  String get healthSynced => 'Beslenme verileri Sağlık\'a senkronize edildi!';

  @override
  String get healthWriteFailed => 'Sağlık\'a yazılamadı.';

  @override
  String get healthNotGranted =>
      'Sağlık erişimi verilmedi. İzinleri kontrol et.';

  @override
  String get activity => 'Aktivite';

  @override
  String get noActivityToday => 'Bugün aktivite kaydedilmedi.';

  @override
  String get addActivity => 'Aktivite ekle';

  @override
  String get logActivityTitle => 'Aktivite kaydet';

  @override
  String get presets => 'Hazır seçenekler';

  @override
  String get manual => 'Manuel';

  @override
  String get activityNameLabel => 'Aktivite adı';

  @override
  String get activityNameHint => 'ör. Futbol, Dans…';

  @override
  String get caloriesBurnedLabel => 'Yakılan kalori';

  @override
  String get durationLabel => 'Süre';

  @override
  String estimatedBurned(int n) {
    return 'Tahmini: ~$n kcal yakıldı';
  }

  @override
  String get enterValidDuration => 'Geçerli bir süre gir.';

  @override
  String get enterCaloriesBurned => 'Yakılan kaloriyi gir.';

  @override
  String get selectActivityFirst => 'Önce bir aktivite seç.';

  @override
  String get customActivity => 'Özel aktivite';

  @override
  String get actWalking => 'Yürüyüş';

  @override
  String get actRunning => 'Koşu';

  @override
  String get actCycling => 'Bisiklet';

  @override
  String get actSwimming => 'Yüzme';

  @override
  String get actWeightTraining => 'Ağırlık antrenmanı';

  @override
  String get actYoga => 'Yoga';

  @override
  String get actHIIT => 'HIIT';

  @override
  String get actHiking => 'Doğa yürüyüşü';

  @override
  String get mealBreakfast => 'Kahvaltı';

  @override
  String get mealLunch => 'Öğle yemeği';

  @override
  String get mealDinner => 'Akşam yemeği';

  @override
  String get mealSnack => 'Ara öğün';

  @override
  String get deleteEntryTitle => 'Kayıt silinsin mi?';

  @override
  String deleteEntryBody(String name, String meal) {
    return '\"$name\" kaldırılsın mı? (Öğün: $meal)';
  }

  @override
  String get tapToEdit => 'düzenlemek için dokun';

  @override
  String get servingSizeLabel => 'Porsiyon boyutu';

  @override
  String get addFoodTitle => 'Yemek ekle';

  @override
  String get pickIngredientTitle => 'Malzeme seç';

  @override
  String get tabSearch => 'Ara';

  @override
  String get tabRecentFav => 'Son ve Favoriler';

  @override
  String get tabRecipes => 'Tarifler';

  @override
  String get tabMyFoods => 'Yemeklerim';

  @override
  String get searchHint => 'Yemek ara…';

  @override
  String get scanTooltip => 'Barkod tara';

  @override
  String get createCustomFood => 'Özel yemek oluştur';

  @override
  String get sectionFavourites => 'Favoriler ⭐';

  @override
  String get sectionRecent => 'Son kullanılanlar';

  @override
  String get noFoodsYet => 'Henüz yemek yok.';

  @override
  String get unlockScannerTitle => 'Barkod tarayıcının kilidini aç';

  @override
  String get unlockScannerBody =>
      'Barkod tarayıcının kilidini günün geri kalanı için açmak üzere kısa bir reklam izle.';

  @override
  String get watchAd => 'Reklam izle';

  @override
  String get adUnavailable =>
      'Reklam şu anda kullanılamıyor. Birazdan tekrar dene.';

  @override
  String get productNotFound => 'Ürün veritabanında bulunamadı.';

  @override
  String get createNewRecipe => 'Yeni tarif oluştur';

  @override
  String get noRecipesYet =>
      'Henüz tarif yok.\nBaşlamak için \"Yeni tarif oluştur\"a dokun.';

  @override
  String recipePerServing(int kcal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count porsiyon',
      one: '1 porsiyon',
    );
    return '$kcal kcal/porsiyon  ·  $_temp0';
  }

  @override
  String recipeKcalPerServing(int kcal) {
    return 'Porsiyon başına $kcal kcal';
  }

  @override
  String get servingsToLog => 'Kaydedilecek porsiyon';

  @override
  String get createRecipeTitle => 'Tarif oluştur';

  @override
  String get editRecipeTitle => 'Tarifi düzenle';

  @override
  String get recipeNameLabel => 'Tarif adı';

  @override
  String get recipeNameRequired => 'Tarif adı gerekli.';

  @override
  String get recipeDescLabel => 'Açıklama (isteğe bağlı)';

  @override
  String get servingsLabel => 'Porsiyon';

  @override
  String get ingredients => 'Malzemeler';

  @override
  String get addAtLeastOne => 'En az bir malzeme ekle.';

  @override
  String get noIngredientsYet => 'Henüz malzeme yok.';

  @override
  String get nutritionSummary => 'Besin özeti';

  @override
  String get total => 'Toplam';

  @override
  String get perServing => 'Porsiyon başına';

  @override
  String perServingCount(int count) {
    return 'Porsiyon başına ($count porsiyon)';
  }

  @override
  String get createCustomFoodTitle => 'Özel yemek oluştur';

  @override
  String get foodDetailsSection => 'Yemek bilgileri';

  @override
  String get valuesPer100 => 'Değerler 100 g / 100 ml başınadır.';

  @override
  String get foodNameLabel => 'Yemek adı';

  @override
  String get brandOptional => 'Marka (isteğe bağlı)';

  @override
  String get nutritionPer100 => '100 g başına besin değerleri';

  @override
  String get fieldRequired => 'Gerekli';

  @override
  String get enterValidNumber => 'Geçerli bir sayı gir';

  @override
  String get saveAndLog => 'Kaydet ve porsiyonu ekle';

  @override
  String get removeFavourite => 'Favorilerden kaldır';

  @override
  String get addToFavourites => 'Favorilere ekle';

  @override
  String get servingSizeG => 'Porsiyon boyutu (g)';

  @override
  String get unitGram => 'Gram';

  @override
  String get unitTablespoon => 'Yemek kaşığı';

  @override
  String get unitTeaspoon => 'Çay kaşığı';

  @override
  String get unitCup => 'Su bardağı';

  @override
  String get unitPiece => 'Adet';

  @override
  String approxGrams(int grams) {
    return '≈ $grams g';
  }

  @override
  String get addToLabel => 'Ekle:';

  @override
  String addToMeal(String meal) {
    return 'Ekle: $meal';
  }

  @override
  String get scanBarcodeTitle => 'Barkod tara';

  @override
  String get historyTitle => 'Geçmiş';

  @override
  String get noLoggedDays => 'Henüz kayıtlı gün yok.';

  @override
  String get noEntriesThatDay => 'Bu güne ait yemek kaydı yok.';

  @override
  String get today => 'Bugün';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öğe',
      one: '1 öğe',
    );
    return '$_temp0';
  }

  @override
  String get weeklyInsights => 'Haftalık Analizler';

  @override
  String get premiumFeature => 'Premium özellik';

  @override
  String get upgradeToPremium => 'Premium\'a geç';

  @override
  String get sevenDayAverage => '7 Günlük Ortalama';

  @override
  String kcalAvg(int n) {
    return 'ort. $n kcal';
  }

  @override
  String get kcalAvgEmpty => 'ort. — kcal';

  @override
  String get weightTrend => 'Kilo trendi';

  @override
  String get prevMonth => 'Önceki ay';

  @override
  String get nextMonth => 'Sonraki ay';

  @override
  String get shareDayTitle => 'Gününü paylaş';

  @override
  String dayStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '1 gün',
    );
    return '$_temp0';
  }

  @override
  String get goalHit => 'Hedefe ulaşıldı!';

  @override
  String ofGoal(int n) {
    return 'hedef: $n';
  }

  @override
  String get trackedWith => 'PlateSimple ile takip edildi';

  @override
  String get preparing => 'Hazırlanıyor…';

  @override
  String get share => 'Paylaş';

  @override
  String shareText(String url) {
    return 'Bugünkü beslenmem — PlateSimple ile takip edildi 🥗\n$url';
  }

  @override
  String get premiumTitle => 'PlateSimple Premium';

  @override
  String get premiumSubtitle =>
      'Haftalık analizler · Kilo trendi · Sağlık senkronu · Reklamsız';

  @override
  String get featInsightsTitle => '7 günlük haftalık analizler';

  @override
  String get featInsightsSub =>
      'Kalori grafiğini ve 7 günlük ortalamayı tek bakışta gör.';

  @override
  String get featAdFreeTitle => 'Reklamsız deneyim';

  @override
  String get featAdFreeSub => 'Geçiş reklamı yok, ödüllü reklam yok. Asla.';

  @override
  String get featSupportTitle => 'Bağımsız bir geliştiriciyi destekle';

  @override
  String get featSupportSub =>
      'PlateSimple tek bir kişi tarafından geliştiriliyor ve sürdürülüyor. Aboneliğin onu ayakta tutuyor.';

  @override
  String get loadPricingError =>
      'Fiyatlar yüklenemedi.\nBağlantını kontrol edip tekrar dene.';

  @override
  String get choosePlan => 'Bir plan seç';

  @override
  String get alreadyPremium => 'Zaten Premium üyesisin ✓';

  @override
  String get subscribe => 'Abone ol';

  @override
  String get restorePurchases => 'Satın alımları geri yükle';

  @override
  String get privacyPolicy => 'Gizlilik Politikası';

  @override
  String get termsOfUse => 'Kullanım Koşulları';

  @override
  String get subsRenew =>
      'Abonelikler otomatik olarak yenilenir. İstediğin zaman cihaz ayarlarından iptal edebilirsin.';

  @override
  String get premiumRestored => 'Premium başarıyla geri yüklendi!';

  @override
  String get noSubFound => 'Aktif abonelik bulunamadı.';

  @override
  String get paymentPending =>
      'Ödeme bekleniyor. Ödeme yapıldığında Premium otomatik olarak açılır.';

  @override
  String get planYearly => 'Yıllık';

  @override
  String get planMonthly => 'Aylık';

  @override
  String get bestValue => 'EN AVANTAJLI';

  @override
  String get billedYearly => 'Yılda bir kez faturalandırılır';

  @override
  String get billedMonthly => 'Aylık faturalandırılır';

  @override
  String get freeTrial => 'Ücretsiz deneme';

  @override
  String get legendUnder => 'Altında';

  @override
  String get legendOnTarget => 'Hedefte';

  @override
  String get legendOver => 'Üstünde';

  @override
  String get notifTitle => 'Öğünlerini kaydetme zamanı 🥗';

  @override
  String get notifBody => 'Serini sürdür: bugün ne yediğini kaydet!';

  @override
  String get notifChannelName => 'Günlük hatırlatıcılar';

  @override
  String get notifChannelDesc => 'Her gün öğünlerini kaydetmeni hatırlatır';

  @override
  String get servingOne => '1 porsiyon';

  @override
  String servingMany(String count) {
    return '$count porsiyon';
  }

  @override
  String get gramsPerServingLabel => 'Porsiyon boyutu (g)';

  @override
  String get gramsPerServingHint =>
      'İsteğe bağlı. Miktarların porsiyon olarak gösterilmesini sağlar, ör. 100 g (2 porsiyon).';

  @override
  String get unlockWithAdToday => 'Bugün görmek için reklam izle';

  @override
  String get unlockedForToday => 'Bugün için açıldı';

  @override
  String get unlockAdUnavailable => 'Şu anda video yok. Birazdan tekrar dene.';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get sectionYourFoods => 'Yemeklerin';

  @override
  String get sectionOpenFoodFacts => 'Open Food Facts';

  @override
  String get searchCachedLabel => 'Kayıtlı sonuçlar';

  @override
  String get searchOfflineCached => 'Çevrimdışı · kayıtlı sonuçlar';

  @override
  String get searchTypeMore => 'Yazdıkça Open Food Facts\'te aranıyor…';

  @override
  String get searchEmptyPrompt =>
      'Open Food Facts\'te ara veya bir barkod tara.\nKaydettiğin yemekler burada görünür.';

  @override
  String noMatchFor(String query) {
    return '\"$query\" için sonuç yok';
  }

  @override
  String get noMatchHint =>
      'Kendin ekle: birkaç saniye sürer ve sonra tekrar kullanabilirsin.';

  @override
  String get addAsCustomFood => 'Özel yemek olarak ekle';

  @override
  String get quickAddCalories => 'Hızlı kalori ekle';

  @override
  String get quickAddTitle => 'Hızlı ekle';

  @override
  String get quickAddNameLabel => 'Ad (isteğe bağlı)';

  @override
  String get optionalMacros => 'Makrolar (isteğe bağlı)';

  @override
  String get weightUnitTitle => 'Kilo birimi';

  @override
  String get weightUnitSub => 'Kayıt ve trend grafiği için.';

  @override
  String get goalsWeightSubtitle =>
      'Tartıldığın değeri buradan veya Bugün ekranından kaydet. Trend grafiği Geçmiş bölümünde.';

  @override
  String weightTrendDays(int n) {
    return '$n gün';
  }

  @override
  String weightTrendChange(String delta, int days) {
    return 'Son $days gün: $delta';
  }

  @override
  String get weightTrendNoChange =>
      'Değişimi görmek için birkaç gün sonra tekrar kaydet.';

  @override
  String get weightTrendNeedMore =>
      'Kilonu birkaç kez daha kaydet, trend burada görünsün.';

  @override
  String get weightTrendTeaserSub =>
      'Günlük dalgalanmaları yumuşatan 7 günlük ortalamalı 30 ve 90 günlük grafik.';

  @override
  String get weightTrendLoggedLegend => 'Kaydedilen';

  @override
  String get weightTrendAverageLegend => '7 günlük ortalama';

  @override
  String get healthSyncSettingApple => 'Apple Health ile senkronize et';

  @override
  String get healthSyncSettingGoogle => 'Health Connect ile senkronize et';

  @override
  String get healthSyncSettingSubtitle =>
      'Sağlık uygulamanı burada kaydettiklerinle uyumlu tut.';

  @override
  String get healthSyncExplainApple =>
      'Açıkken PlateSimple, kaydettiğin kalori, makro ve kiloyu Apple Health\'e yazar; adımlarını, aktif kalorilerini ve kilonu ondan okur. Neye izin vereceğini Sağlık izin ekranında tam olarak sen seçersin. Hiçbir şey başka bir yere gönderilmez.';

  @override
  String get healthSyncExplainGoogle =>
      'Açıkken PlateSimple, kaydettiğin kalori, makro ve kiloyu Health Connect\'e yazar; aktif kalorilerini ve kilonu ondan okur. Neye izin vereceğini Health Connect izin ekranında tam olarak sen seçersin. Hiçbir şey başka bir yere gönderilmez.';

  @override
  String get healthSyncPremiumOnly => 'Sağlık senkronu Premium\'a dahildir.';

  @override
  String get healthSyncTeaserSub =>
      'Kaydettiklerini Apple Health\'e veya Health Connect\'e gönder, adım ve kilo verilerini geri al.';

  @override
  String get statWeight => 'Kilo';

  @override
  String get healthWeightImported => 'Sağlık\'tan alınan kilo kaydına eklendi.';

  @override
  String healthAddWeightToLog(String weight) {
    return 'Kayda ekle: $weight';
  }

  @override
  String get featWeightTrendTitle => 'Kilo trendi';

  @override
  String get featWeightTrendSub =>
      '7 günlük ortalamalı 30 ve 90 günlük grafik ve dönem içindeki değişimin.';

  @override
  String get featHealthSyncTitle => 'Sağlık senkronu';

  @override
  String get featHealthSyncSub =>
      'Kaydedilen kalori ve kilo Apple Health\'e veya Health Connect\'e gider; adım ve kilo geri gelir.';

  @override
  String get privacyOptions => 'Gizlilik seçenekleri';

  @override
  String get privacyOptionsSubtitle =>
      'Kişiselleştirilmiş reklamlar için iznini değiştir';

  @override
  String get appearanceTitle => 'Görünüm';

  @override
  String get appearanceSubtitle =>
      'Telefonunun ayarını takip et ya da bir görünüm seç.';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get goalReachedToast => 'Bugün tam hedefte. Harika!';

  @override
  String get waterGoalToast => 'Su hedefine ulaşıldı. Şerefe!';

  @override
  String foodLoggedToast(String food, String meal) {
    return 'Eklendi: $food ($meal)';
  }

  @override
  String get greetingMorning => 'Günaydın';

  @override
  String get greetingAfternoon => 'İyi günler';

  @override
  String get greetingEvening => 'İyi akşamlar';

  @override
  String get searchStartTitle => 'Tabağında ne var?';

  @override
  String get mealEmptyHint => 'Henüz bir şey yok';

  @override
  String get scanHint => 'Barkodu çerçevenin içine hizala';

  @override
  String get torchTooltip => 'El feneri';

  @override
  String get waterAddGlass => 'Bir bardak ekle';

  @override
  String get waterRemoveGlass => 'Bir bardak çıkar';

  @override
  String get premiumTag => 'Premium';

  @override
  String get adNotReadyTitle => 'Şu anda video yok';

  @override
  String get adNotReadyPremiumHint =>
      'Premium bunu reklamsız olarak kalıcı şekilde açar.';

  @override
  String get shareFailed => 'Şu anda paylaşılamadı. Lütfen tekrar dene.';

  @override
  String get reminderPermissionDenied =>
      'PlateSimple için bildirimler kapalı. Hatırlatma almak için Ayarlar\'dan aç.';

  @override
  String get privacyPolicySubtitle => 'PlateSimple verilerini nasıl işler';

  @override
  String get foodSearchUnreachable =>
      'Gıda veritabanına ulaşılamadı. Bağlantını kontrol edip tekrar dene.';

  @override
  String get unitServing => 'Porsiyon';

  @override
  String get yesterday => 'Dün';

  @override
  String get undo => 'Geri al';

  @override
  String get chooseDay => 'Gün seç';

  @override
  String get sameAsYesterday => 'Dünküyle aynı';

  @override
  String get copyToToday => 'Bugüne kopyala';

  @override
  String copiedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öğe bugüne kopyalandı.',
      one: '1 öğe bugüne kopyalandı.',
    );
    return '$_temp0';
  }

  @override
  String get productWithoutCalories =>
      'Bu ürünün kalorisi veri tabanında yok. Paketin üzerinden yaz.';

  @override
  String get recipeWithoutWeight =>
      'Bu tarifteki malzemelerin henüz ağırlığı yok. Önce tarifi düzenle.';

  @override
  String get backupCreate => 'Her şeyi yedekle';

  @override
  String get backupCreateSub =>
      'Günlüğün, yiyeceklerin, tariflerin ve ayarların tek bir dosyada';

  @override
  String get backupSubject => 'PlateSimple yedeği';

  @override
  String get backupSaveHere => 'Bu cihaza kaydet';

  @override
  String get backupSend => 'Başka uygulamaya gönder';

  @override
  String get backupSaved => 'Yedek kaydedildi';

  @override
  String get backupNotSaved => 'Yedek kaydedilemedi. Lütfen tekrar dene.';

  @override
  String get backupRestore => 'Yedeği geri yükle';

  @override
  String get backupRestoreSub => 'Daha önce kaydettiğin bir dosyayı seç';

  @override
  String get restoreTitle => 'Bu yedek geri yüklensin mi?';

  @override
  String restoreMadeOn(String date) {
    return 'Oluşturulma: $date';
  }

  @override
  String get restoreNote =>
      'Yeni olanlar eklenir. Bu cihazda bulunanlar olduğu gibi kalır.';

  @override
  String get restoreDiary => 'Günlük kayıtları';

  @override
  String get restoreHere => 'Zaten bu cihazda';

  @override
  String get restoreSettings => 'Hedefler ve ayarlar';

  @override
  String get restoreSettingsSub =>
      'Hedeflerinin, birimlerin, hatırlatıcının ve görünümün yerine geçer';

  @override
  String restoreUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öğe okunamıyor ve atlanacak.',
    );
    return '$_temp0';
  }

  @override
  String get restoreAllHere => 'Bu yedekteki her şey zaten bu cihazda.';

  @override
  String get restoreButton => 'Geri yükle';

  @override
  String get restoreDone => 'Yedek geri yüklendi';

  @override
  String get restoreNotABackup => 'Bu dosya bir PlateSimple yedeği değil.';

  @override
  String get restoreTooNew =>
      'Bu yedek, PlateSimple\'ın daha yeni bir sürümünden. Önce uygulamayı güncelle.';

  @override
  String get restoreFavourites => 'Favoriler';

  @override
  String get targetWeight => 'Hedef kilo';

  @override
  String get targetWeightSub =>
      'Ulaşmak istediğin kiloyu seç, ne zaman varacağını gör.';

  @override
  String get targetWeightNeeds =>
      'Bunu güvenle planlamak için yaşın, boyun ve aktivite düzeyin gerekli.';

  @override
  String get targetWeightNow => 'Şu anki kilon';

  @override
  String get targetWeightPace => 'Haftalık değişim';

  @override
  String targetWeightToGo(String weight) {
    return '$weight kaldı';
  }

  @override
  String targetWeightAround(String date) {
    return '$date civarında';
  }

  @override
  String get targetWeightSteady => 'Kiloyu koruma';

  @override
  String kcalADay(int kcal) {
    return 'Günde $kcal kcal';
  }

  @override
  String get targetWeightUseGoal => 'Günlük hedefim yap';

  @override
  String targetWeightGoalNow(int kcal) {
    return 'Günlük hedefin şu an $kcal kcal.';
  }

  @override
  String targetWeightTooLow(String weight) {
    return 'Bu, boyun için sağlıklı kilonun altında. $weight veya üzerini seç.';
  }

  @override
  String get targetWeightMinor =>
      'Hâlâ büyüyorsun, bu yüzden PlateSimple senin için kilo verme planı yapmıyor. Kilon seni endişelendiriyorsa bir doktorla konuş.';

  @override
  String get targetWeightLimited =>
      'Bundan az yemek sağlıklı değil, bu yüzden seçtiğinden daha yavaş ilerler. Daha çok hareket etmek yardımcı olur.';

  @override
  String get targetWeightRemoved => 'Hedef kilo kaldırıldı';

  @override
  String get targetWeightReached => 'Hedef kilona ulaştın!';

  @override
  String get targetWeightKeep => 'Bu kiloyu koru';

  @override
  String get targetWeightNew => 'Yeni hedef';

  @override
  String get adaptiveGoal => 'Uyarlanan hedef';

  @override
  String get adaptiveGoalSub =>
      'Öğünlerinden ve tartılarından gerçekte ne kadar yaktığını öğrenir, günlük hedefini her hafta kontrol eder.';

  @override
  String adaptiveMeals(int count, int needed) {
    return 'Tüm öğünlerin girildiği gün: $count/$needed';
  }

  @override
  String adaptiveWeighIns(int count, int needed) {
    return 'Tartılma: $count/$needed';
  }

  @override
  String get adaptiveMeasuring =>
      'Tüm öğünlerini kaydet ve birkaç kez tartıl. İki hafta sonra PlateSimple gerçekte ne kadar yaktığını bilir.';

  @override
  String adaptiveBurns(int kcal) {
    return 'Kaydettiğin egzersiz hariç günde yaklaşık $kcal kcal yakıyorsun.';
  }

  @override
  String adaptiveChange(String change) {
    return 'Kilon: haftada $change.';
  }

  @override
  String adaptiveNewGoal(int kcal) {
    return 'Yeni günlük hedef: $kcal kcal';
  }

  @override
  String get adaptiveUse => 'Bu hedefi kullan';

  @override
  String get notNow => 'Şimdi değil';

  @override
  String get adaptiveFits => 'Günlük hedefin hâlâ uygun.';

  @override
  String adaptiveNextCheck(String date) {
    return 'Sonraki kontrol: $date';
  }

  @override
  String adaptiveDueSub(int kcal) {
    return 'Son haftaların, günde $kcal kcal\'nin sana daha uygun olduğunu gösteriyor.';
  }

  @override
  String get nutrientFiber => 'Lif';

  @override
  String get nutrientSugar => 'Şeker';

  @override
  String get nutrientSaturatedFat => 'Doymuş yağ';

  @override
  String get nutrientSalt => 'Tuz';

  @override
  String get nutrientsTitle => 'Lif, şeker ve tuz';

  @override
  String get nutrientsSub =>
      'Bir günde toplam ne kadar lif, şeker, doymuş yağ ve tuz aldığını gör.';

  @override
  String nutrientAtLeast(String grams) {
    return 'en az $grams g';
  }

  @override
  String nutrientAtMost(String grams) {
    return 'en fazla $grams g';
  }

  @override
  String get nutrientUnknown => 'bilinmiyor';

  @override
  String nutrientsKnown(int known, int total) {
    return '$total yiyeceğin $known tanesinde belirtilmiş. Gerçek toplam daha yüksek olabilir.';
  }

  @override
  String get nutrientsNoneKnown =>
      'Bu günün yiyeceklerinde bu değerler belirtilmemiş.';

  @override
  String get nutrientsReference =>
      'Günlük miktarlar ortalama bir yetişkin için kullanılan değerlerdir.';

  @override
  String get moreFromLabel => 'Etiketteki diğer değerler';

  @override
  String get moreFromLabelHint =>
      'İsteğe bağlı. Etikette olmayanları boş bırak.';

  @override
  String get sugarAboveCarbs =>
      'Şeker karbonhidratın bir parçasıdır, ondan fazla olamaz.';

  @override
  String get saturatedAboveFat =>
      'Doymuş yağ yağın bir parçasıdır, ondan fazla olamaz.';

  @override
  String get editFoodTitle => 'Yiyeceği düzenle';

  @override
  String get deleteFoodTitle => 'Bu yiyecek silinsin mi?';

  @override
  String get deleteFoodBody => 'Bununla kaydettiklerin günlüğünde kalır.';

  @override
  String get foodSaved => 'Yiyecek kaydedildi';

  @override
  String barcodeKept(String code) {
    return '$code kodunu bir daha taradığında bu yiyecek çıkar.';
  }

  @override
  String get adaptiveMealsMissing =>
      'Günlüğündeki kalori bir vücudun ihtiyacından az, yani büyük ihtimalle bazı öğünler eksik. Yediğin ve içtiğin her şeyi kaydet, gerçek değerin ortaya çıksın.';

  @override
  String get mealRemindersTitle => 'Öğün hatırlatıcıları';

  @override
  String get mealRemindersSub => 'Yalnızca öğünü henüz kaydetmediysen';

  @override
  String get mealRemindersNote =>
      'Öğün zaten günlüğündeyse bildirim gelmez. Uygulamayı iki hafta açmazsan hatırlatıcılar kendiliğinden durur.';

  @override
  String get mealReminderBreakfast => 'Kahvaltıda ne yedin?';

  @override
  String get mealReminderLunch => 'Öğle yemeğinde ne yedin?';

  @override
  String get mealReminderDinner => 'Akşam yemeğinde ne yedin?';

  @override
  String get mealReminderBody => 'Günlüğüne eklemek için dokun.';

  @override
  String mealReminderTime(String meal) {
    return '$meal: saat';
  }

  @override
  String get fastingTitle => 'Oruç';

  @override
  String get fastingSub =>
      'Akşam yemeği ile bir sonraki öğün arasındaki saatler için bir sayaç.';

  @override
  String get fastingShow => 'Oruç sayacını göster';

  @override
  String get fastingShowSub => 'Bugün ekranında bir kart';

  @override
  String get fastingNoteTitle => 'Oruç herkese uygun değildir';

  @override
  String get fastingNote =>
      'Hamileysen, emziriyorsan ya da yeme bozukluğun varsa veya olduysa oruç tutma. Diyabetin, başka bir hastalığın varsa ya da düzenli ilaç kullanıyorsan önce doktoruna danış. Kendini iyi hissetmezsen bırak.';

  @override
  String get fastingTurnOn => 'Aç';

  @override
  String get fastingForAdults => 'Oruç sayacı 18 yaş ve üzeri içindir.';

  @override
  String get fastingUnderweight =>
      'Kilon, boyuna göre sağlıklı aralığın altında; bu yüzden oruç sayacı kapalı kalıyor.';

  @override
  String get fastingNotify => 'Hedefime ulaşınca haber ver';

  @override
  String fastHours(int hours) {
    return '$hours sa';
  }

  @override
  String fastLength(int hours, int minutes) {
    return '$hours sa $minutes dk';
  }

  @override
  String get fastStart => 'Oruca başla';

  @override
  String get fastEnd => 'Orucu bitir';

  @override
  String get fastStartedEarlier => 'Daha önce başladım';

  @override
  String get fastEndedEarlier => 'Daha önce yedim';

  @override
  String get fastStarted => 'Başlangıç';

  @override
  String fastUntil(String hours, String time) {
    return 'Hedef: $hours, bitiş $time';
  }

  @override
  String fastReached(String hours) {
    return '$hours hedefine ulaştın. İstediğin zaman ye.';
  }

  @override
  String fastLast(String length) {
    return 'Son sefer: $length';
  }

  @override
  String get fastRecent => 'Son oruçların';

  @override
  String fastSaved(String length) {
    return 'Kaydedildi: $length';
  }

  @override
  String get fastTooShort => 'Durduruldu. Bir saatten kısası kaydedilmez.';

  @override
  String fastForgotten(String day) {
    return 'Başlangıç: $day. Tekrar ne zaman yedin?';
  }

  @override
  String fastFood(String time) {
    return 'Saat $time için yemek kaydettin.';
  }

  @override
  String fastEndAt(String time) {
    return '$time itibarıyla bitir';
  }

  @override
  String get fastGoOn => 'Hâlâ oruçluyum';

  @override
  String get fastNotYet => 'O saat henüz gelmedi.';

  @override
  String get fastOverlap => 'O saatte önceki orucun hâlâ sürüyordu.';

  @override
  String fastNotifTitle(String hours) {
    return '$hours oruç tuttun';
  }

  @override
  String get fastNotifBody =>
      'Hedefe ulaştın. İstediğin zaman ye ve orucu uygulamada bitir.';

  @override
  String get fastDeleted => 'Oruç silindi';

  @override
  String get sectionBasicFoods => 'Yaygın gıdalar';

  @override
  String get basicFoodsHint => 'Ortalama değerler, çevrimdışı da çalışır';

  @override
  String get reportTitle => 'Rapor';

  @override
  String get reportSub =>
      '30 gün, 3 ay veya bir yıl için ortalamalar, öğünler, haftanın günleri ve en sık kaydettiğin yiyecekler.';

  @override
  String reportMonths(int n) {
    return '$n ay';
  }

  @override
  String get reportPerDay => 'Günlük ortalama';

  @override
  String reportMore(String kcal) {
    return 'Önceki döneme göre $kcal kcal fazla';
  }

  @override
  String reportLess(String kcal) {
    return 'Önceki döneme göre $kcal kcal az';
  }

  @override
  String get reportSame => 'Önceki dönemle hemen hemen aynı';

  @override
  String get reportLoggedDays => 'Kayıtlı günler';

  @override
  String reportOnGoal(String goal) {
    return '$goal kcal hedefine yakın günler';
  }

  @override
  String get reportByMeal => 'Öğünlere göre';

  @override
  String get reportByWeekday => 'Haftanın günlerine göre';

  @override
  String get reportFoods => 'En sık kaydettiklerin';

  @override
  String get reportNote =>
      'Bugün henüz bitmediği için sayılmaz. Kayıt olmayan günler dışarıda bırakılır.';

  @override
  String get reportEmptyTitle => 'Henüz yeterli gün yok';

  @override
  String get reportEmptyBody =>
      'Rapor için, bugün hariç en az 3 gün yiyecek kaydı gerekir.';

  @override
  String get macSettings => 'Ayarlar';

  @override
  String get macPreviousDay => 'Önceki gün';

  @override
  String get macNextDay => 'Sonraki gün';

  @override
  String get macSearchHint => 'Yemek ara ya da barkod yaz';

  @override
  String get macSearchEmpty =>
      'Open Food Facts\'te ara veya bir barkod yaz.\nKaydettiğin yemekler burada görünür.';

  @override
  String get macBarcodeTitle => 'Barkod yaz';

  @override
  String get macBarcodeHint => 'Çizgilerin altındaki rakamlar';

  @override
  String get macBarcodeBody =>
      'Çizgilerin altındaki rakamları yaz ve Return tuşuna bas. USB barkod okuyucu da çalışır.';

  @override
  String get macBarcodeInvalid =>
      'Bir barkod 8, 12, 13 veya 14 rakamdan oluşur. Numarayı kontrol edip tekrar dene.';

  @override
  String macBarcodeKept(String code) {
    return '$code kodunu bir daha yazdığında bu yiyecek çıkar.';
  }

  @override
  String get macChoose => 'Seç';

  @override
  String get macAddAgain => 'Son seferki gibi ekle';

  @override
  String get macBack => 'Geri';

  @override
  String macMoveTo(String meal) {
    return 'Taşı: $meal';
  }

  @override
  String macShowAll(int count) {
    return 'Tümünü göster ($count)';
  }

  @override
  String get macNoRecipes =>
      'Henüz tarif yok. Sık pişirdiğin yemeği bir araya getir ve tek bir yiyecek olarak kaydet.';

  @override
  String get macWelcome =>
      'Hızlı ve sade kalori takibi.\nBütün günün tek pencerede. Gereksiz kalabalık yok.';

  @override
  String get macSubsRenew =>
      'Abonelikler otomatik olarak yenilenir. İstediğin zaman App Store\'dan iptal edebilirsin.';

  @override
  String get macAppearanceSub =>
      'Mac\'inin ayarını takip et ya da bir görünüm seç.';

  @override
  String get macReminderBody => 'Günlüğüne eklemek için tıkla.';

  @override
  String get macRemindersOff =>
      'PlateSimple için bildirimler kapalı. Hatırlatma almak için Sistem Ayarları\'ndan aç.';

  @override
  String get macOpenSystemSettings => 'Sistem Ayarları\'nı aç';

  @override
  String get macPremiumEverywhere => 'iPhone, iPad ve Mac için tek abonelik.';

  @override
  String get macManageSubscription => 'Aboneliği yönet';

  @override
  String get macExportSaved => 'Dışa aktarma kaydedildi';

  @override
  String get macExportFailed =>
      'Dışa aktarma kaydedilemedi. Lütfen tekrar dene.';

  @override
  String get macSaveHere => 'Buraya kaydet';

  @override
  String macTrialDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün ücretsiz',
      one: '1 gün ücretsiz',
    );
    return '$_temp0';
  }

  @override
  String get macUnsavedTitle => 'Kaydetmeden kapatılsın mı?';

  @override
  String get macUnsavedBody => 'Buraya yazdıkların kaybolacak.';

  @override
  String get macDontSave => 'Kaydetme';
}
