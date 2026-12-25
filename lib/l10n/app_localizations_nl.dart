// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appTitle => 'PlateSimple';

  @override
  String get cancel => 'Annuleren';

  @override
  String get save => 'Opslaan';

  @override
  String get delete => 'Verwijderen';

  @override
  String get update => 'Bijwerken';

  @override
  String get reset => 'Resetten';

  @override
  String get remove => 'Verwijderen';

  @override
  String get edit => 'Bewerken';

  @override
  String get add => 'Toevoegen';

  @override
  String get logAction => 'Loggen';

  @override
  String get getStarted => 'Aan de slag';

  @override
  String get continueLabel => 'Doorgaan';

  @override
  String get letsGo => 'Aan de slag!';

  @override
  String get skipForNow => 'Nu overslaan';

  @override
  String get openSettings => 'Instellingen openen';

  @override
  String get tryAgain => 'Opnieuw proberen';

  @override
  String get navToday => 'Vandaag';

  @override
  String get navHistory => 'Geschiedenis';

  @override
  String get navGoals => 'Doelen';

  @override
  String get macroCalories => 'Calorieën';

  @override
  String get macroProtein => 'Eiwit';

  @override
  String get macroCarbs => 'Koolh.';

  @override
  String get macroFat => 'Vet';

  @override
  String get fieldCalories => 'Calorieën';

  @override
  String get fieldProtein => 'Eiwit';

  @override
  String get fieldCarbohydrates => 'Koolhydraten';

  @override
  String get fieldFat => 'Vet';

  @override
  String get fieldDailyCalories => 'Dagelijkse calorieën';

  @override
  String get fieldProteinPct => 'Eiwit %';

  @override
  String get fieldCarbsPct => 'Koolhydraten %';

  @override
  String get fieldFatPct => 'Vet %';

  @override
  String get calculatedCalories => 'Berekende calorieën';

  @override
  String get goalModeManual => 'Handmatig';

  @override
  String get goalModePercent => '% → Macro\'s';

  @override
  String get goalModeMacros => 'Macro\'s → kcal';

  @override
  String get goalModeManualDesc =>
      'Voer je calorieën en macrogrammen direct in.';

  @override
  String get goalModePercentDesc =>
      'Voer totale calorieën en de %-verdeling in — grammen worden live berekend.';

  @override
  String get goalModeMacrosDesc =>
      'Voer je macrogrammen in — totale calorieën worden live berekend.';

  @override
  String get pctTotalOk => 'Percentages tellen op tot 100% ✓';

  @override
  String pctTotalOff(int sum) {
    return 'Percentages tellen op tot $sum% (moet 100% zijn)';
  }

  @override
  String pctHintProtein(int grams) {
    return '  → $grams g eiwit';
  }

  @override
  String pctHintCarbs(int grams) {
    return '  → $grams g koolhydraten';
  }

  @override
  String pctHintFat(int grams) {
    return '  → $grams g vet';
  }

  @override
  String get welcomeTitle => 'Welkom bij PlateSimple';

  @override
  String get welcomeSubtitle =>
      'Snel, overzichtelijk calorieën tellen.\nGratis barcodes scannen. Geen rommel.';

  @override
  String get onbSetGoalsTitle => 'Stel je dagelijkse doelen in';

  @override
  String get onbSetGoalsSubtitle => 'Je kunt deze altijd wijzigen bij Doelen.';

  @override
  String get onbStayOnTrackTitle => 'Blijf op koers';

  @override
  String get onbStayOnTrackBody =>
      'Sta meldingen toe zodat we je eraan kunnen herinneren je maaltijden te loggen en je reeks levend te houden.';

  @override
  String get goalsDailyTargets => 'Dagelijkse voedingsdoelen';

  @override
  String get goalsChooseHow => 'Kies hoe je je doelen wilt instellen.';

  @override
  String get goalsCalcTdee => 'Bereken met TDEE / BMI';

  @override
  String get goalsSaveBtn => 'Doelen opslaan';

  @override
  String get goalsSavedSnack => 'Doelen opgeslagen!';

  @override
  String get waterTrackingTitle => 'Waterregistratie';

  @override
  String get waterTrackingSubtitle =>
      'Houd je dagelijkse waterinname bij op het beginscherm.';

  @override
  String get waterShowTracker => 'Watertracker tonen';

  @override
  String get waterShowTrackerSub => 'Toont de waterkaart op het Vandaag-scherm';

  @override
  String get waterDailyGoal => 'Dagdoel';

  @override
  String get waterGlassesUnit => 'glazen';

  @override
  String get water => 'Water';

  @override
  String waterCount(int glasses, int goal) {
    return '$glasses / $goal glazen';
  }

  @override
  String get resetWaterTitle => 'Water resetten?';

  @override
  String get resetWaterBody => 'De waterteller van vandaag terugzetten naar 0?';

  @override
  String get reminderTitle => 'Dagelijkse herinnering';

  @override
  String get reminderSubtitle =>
      'Krijg een dagelijks zetje om je maaltijden te loggen.';

  @override
  String get reminderEnable => 'Herinnering inschakelen';

  @override
  String get reminderEnableSub => 'Stuurt een dagelijkse melding';

  @override
  String get reminderTimeLabel => 'Herinneringstijd';

  @override
  String get feedbackTitle => 'Feedback';

  @override
  String get feedbackBody =>
      'Ik ben een solo-ontwikkelaar en jouw feedback helpt PlateSimple beter te maken. Kost minder dan een minuut!';

  @override
  String get feedbackShare => 'Feedback delen';

  @override
  String get rateApp => 'Beoordeel PlateSimple';

  @override
  String get rateAppSub => 'Een review helpt anderen PlateSimple te vinden';

  @override
  String get dataExportTitle => 'Back-up en export';

  @override
  String get dataExportSubtitle =>
      'Je gegevens blijven op dit apparaat. Bewaar een kopie op een veilige plek.';

  @override
  String get exportCsv => 'Exporteren als CSV';

  @override
  String get exportCsvSub => 'Compatibel met spreadsheets';

  @override
  String get aboutTitle => 'Over PlateSimple';

  @override
  String get moreFromZiba => 'Meer van ZiBa';

  @override
  String appVersion(String version) {
    return 'Versie $version';
  }

  @override
  String get foodDataCredit =>
      'Voedingsgegevens van Open Food Facts (openfoodfacts.org): een open database, gemaakt door iedereen.';

  @override
  String get premiumBannerUpgradeTitle => 'Upgraden naar Premium';

  @override
  String get premiumBannerMemberTitle => 'Je bent Premium-lid';

  @override
  String get premiumBannerUpgradeSub =>
      'Wekelijkse inzichten · Gewichtstrend · Health-synchronisatie · Geen advertenties';

  @override
  String get premiumBannerMemberSub =>
      'Wekelijkse inzichten · Gewichtstrend · Health-synchronisatie · Geen advertenties';

  @override
  String get tdeeTitle => 'TDEE-calculator';

  @override
  String get tdeeSubtitle =>
      'Voer je gegevens in om je totale dagelijkse energieverbruik te berekenen en je caloriedoel automatisch in te stellen.';

  @override
  String get sexMale => 'Man';

  @override
  String get sexFemale => 'Vrouw';

  @override
  String get fieldAge => 'Leeftijd';

  @override
  String get fieldHeight => 'Lengte';

  @override
  String get fieldWeight => 'Gewicht';

  @override
  String get unitYears => 'jaar';

  @override
  String get activityLevelLabel => 'Activiteitsniveau';

  @override
  String get goalLabel => 'Doel';

  @override
  String get calculate => 'Berekenen';

  @override
  String get tdeeInvalid => 'Voer geldige waarden in voor alle velden.';

  @override
  String get yourResults => 'Je resultaten';

  @override
  String get bmrLabel => 'BMR (basaal metabolisme)';

  @override
  String get tdeeMaintenance => 'TDEE (onderhoud)';

  @override
  String get tdeeNoteUnderweight =>
      'Je gewicht is al aan de lage kant, dus dit doel houdt het op peil in plaats van het te verlagen.';

  @override
  String get tdeeNoteMinor =>
      'Je bent nog in de groei, dus dit doel geeft je wat je nodig hebt en schrapt geen calorieën.';

  @override
  String get bmiLabel => 'BMI';

  @override
  String get suggestedGoals => 'Voorgestelde doelen';

  @override
  String get applyGoals => 'Deze doelen toepassen';

  @override
  String get tdeeAppliedSnack => 'Doelen bijgewerkt via de TDEE-calculator!';

  @override
  String get activitySedentary => 'Zittend (weinig of geen beweging)';

  @override
  String get activityLight => 'Licht actief (1–3 dagen/week)';

  @override
  String get activityModerate => 'Matig actief (3–5 dagen/week)';

  @override
  String get activityVery => 'Zeer actief (6–7 dagen/week)';

  @override
  String get activityExtra => 'Extra actief (fysiek werk + training)';

  @override
  String get goalLose => 'Afvallen';

  @override
  String get goalMaintain => 'Gewicht behouden';

  @override
  String get goalGain => 'Aankomen';

  @override
  String get bmiUnderweight => 'Ondergewicht';

  @override
  String get bmiNormal => 'Normaal gewicht';

  @override
  String get bmiOverweight => 'Overgewicht';

  @override
  String get bmiObese => 'Obesitas';

  @override
  String get todayShareTooltip => 'Deel je dag';

  @override
  String get todayCopyTooltip => 'Maaltijden van gisteren kopiëren';

  @override
  String get logFood => 'Eten loggen';

  @override
  String get emptyTodayTitle => 'Nog niets gelogd vandaag';

  @override
  String get emptyTodayBody =>
      'Log je eerste maaltijd om calorieën en macro\'s bij te houden.';

  @override
  String get copyYesterdayTitle => 'Gisteren kopiëren?';

  @override
  String copyYesterdayBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items van gisteren naar vandaag kopiëren?',
      one: '1 item van gisteren naar vandaag kopiëren?',
    );
    return '$_temp0';
  }

  @override
  String get copyYesterdayNone => 'Gisteren niets gelogd.';

  @override
  String get copyAction => 'Kopiëren';

  @override
  String copiedSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items van gisteren gekopieerd.',
      one: '1 item van gisteren gekopieerd.',
    );
    return '$_temp0';
  }

  @override
  String get kcalEaten => 'kcal gegeten';

  @override
  String get netKcal => 'netto kcal';

  @override
  String kcalLeft(int n) {
    return '$n over';
  }

  @override
  String kcalOver(int n) {
    return '$n te veel';
  }

  @override
  String kcalBurnedLine(int n) {
    return '−$n verbrand';
  }

  @override
  String get bodyWeight => 'Lichaamsgewicht';

  @override
  String get notLoggedToday => 'Vandaag niet gelogd';

  @override
  String get logWeight => 'Gewicht loggen';

  @override
  String get weightInvalid => 'Voer een geldig gewicht in.';

  @override
  String weightSubtitleToday(String kg) {
    return '$kg  ·  gelogd vandaag';
  }

  @override
  String weightSubtitleDate(String kg, String date) {
    return '$kg  ·  gelogd $date';
  }

  @override
  String get healthSync => 'Health-synchronisatie';

  @override
  String get healthConnectApple =>
      'Verbind Apple Health om verbrande calorieën te importeren en je voeding te synchroniseren.';

  @override
  String get healthConnectGoogle =>
      'Verbind Google Health Connect om verbrande calorieën te importeren en je voeding te synchroniseren.';

  @override
  String get connectHealth => 'Health verbinden';

  @override
  String get healthDeniedIos =>
      'Ga naar Instellingen → Privacy en beveiliging → Gezondheid → PlateSimple om toegang te verlenen.';

  @override
  String get healthDeniedAndroid =>
      'Open Health Connect en verleen PlateSimple toestemming.';

  @override
  String get statSteps => 'Stappen';

  @override
  String get statBurned => 'Verbrand';

  @override
  String get syncNutrition => 'Voeding synchroniseren met Health';

  @override
  String get healthSynced => 'Voeding gesynchroniseerd met Health!';

  @override
  String get healthWriteFailed => 'Kon niet naar Health schrijven.';

  @override
  String get healthNotGranted =>
      'Geen Health-toegang verleend. Controleer de rechten.';

  @override
  String get activity => 'Activiteit';

  @override
  String get noActivityToday => 'Vandaag geen activiteit gelogd.';

  @override
  String get addActivity => 'Activiteit toevoegen';

  @override
  String get logActivityTitle => 'Activiteit loggen';

  @override
  String get presets => 'Presets';

  @override
  String get manual => 'Handmatig';

  @override
  String get activityNameLabel => 'Naam activiteit';

  @override
  String get activityNameHint => 'bijv. Voetbal, Dansen…';

  @override
  String get caloriesBurnedLabel => 'Verbrande calorieën';

  @override
  String get durationLabel => 'Duur';

  @override
  String estimatedBurned(int n) {
    return 'Geschat: ~$n kcal verbrand';
  }

  @override
  String get enterValidDuration => 'Voer een geldige duur in.';

  @override
  String get enterCaloriesBurned => 'Voer verbrande calorieën in.';

  @override
  String get selectActivityFirst => 'Selecteer eerst een activiteit.';

  @override
  String get customActivity => 'Eigen activiteit';

  @override
  String get actWalking => 'Wandelen';

  @override
  String get actRunning => 'Hardlopen';

  @override
  String get actCycling => 'Fietsen';

  @override
  String get actSwimming => 'Zwemmen';

  @override
  String get actWeightTraining => 'Krachttraining';

  @override
  String get actYoga => 'Yoga';

  @override
  String get actHIIT => 'HIIT';

  @override
  String get actHiking => 'Wandeltocht';

  @override
  String get mealBreakfast => 'Ontbijt';

  @override
  String get mealLunch => 'Lunch';

  @override
  String get mealDinner => 'Diner';

  @override
  String get mealSnack => 'Snack';

  @override
  String get deleteEntryTitle => 'Item verwijderen?';

  @override
  String deleteEntryBody(String name, String meal) {
    return '\"$name\" verwijderen uit $meal?';
  }

  @override
  String get tapToEdit => 'tik om te bewerken';

  @override
  String get servingSizeLabel => 'Portiegrootte';

  @override
  String get addFoodTitle => 'Eten toevoegen';

  @override
  String get pickIngredientTitle => 'Ingrediënt kiezen';

  @override
  String get tabSearch => 'Zoeken';

  @override
  String get tabRecentFav => 'Recent & favorieten';

  @override
  String get tabRecipes => 'Recepten';

  @override
  String get tabMyFoods => 'Mijn voedsel';

  @override
  String get searchHint => 'Zoek voedsel…';

  @override
  String get scanTooltip => 'Barcode scannen';

  @override
  String get createCustomFood => 'Eigen voedsel maken';

  @override
  String get sectionFavourites => 'Favorieten ⭐';

  @override
  String get sectionRecent => 'Recent';

  @override
  String get noFoodsYet => 'Nog geen voedsel.';

  @override
  String get unlockScannerTitle => 'Barcodescanner ontgrendelen';

  @override
  String get unlockScannerBody =>
      'Bekijk een korte advertentie om de barcodescanner de rest van de dag te ontgrendelen.';

  @override
  String get watchAd => 'Advertentie bekijken';

  @override
  String get adUnavailable =>
      'Advertentie nu niet beschikbaar. Probeer het zo opnieuw.';

  @override
  String get productNotFound => 'Product niet gevonden in de database.';

  @override
  String get createNewRecipe => 'Nieuw recept maken';

  @override
  String get noRecipesYet =>
      'Nog geen recepten.\nTik op \"Nieuw recept maken\" om te beginnen.';

  @override
  String recipePerServing(int kcal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count porties',
      one: '1 portie',
    );
    return '$kcal kcal/portie  ·  $_temp0';
  }

  @override
  String recipeKcalPerServing(int kcal) {
    return '$kcal kcal per portie';
  }

  @override
  String get servingsToLog => 'Aantal porties om te loggen';

  @override
  String get createRecipeTitle => 'Recept maken';

  @override
  String get editRecipeTitle => 'Recept bewerken';

  @override
  String get recipeNameLabel => 'Receptnaam';

  @override
  String get recipeNameRequired => 'Receptnaam is verplicht.';

  @override
  String get recipeDescLabel => 'Beschrijving (optioneel)';

  @override
  String get servingsLabel => 'Porties';

  @override
  String get ingredients => 'Ingrediënten';

  @override
  String get addAtLeastOne => 'Voeg minstens één ingrediënt toe.';

  @override
  String get noIngredientsYet => 'Nog geen ingrediënten.';

  @override
  String get nutritionSummary => 'Voedingsoverzicht';

  @override
  String get total => 'Totaal';

  @override
  String get perServing => 'Per portie';

  @override
  String perServingCount(int count) {
    return 'Per portie ($count porties)';
  }

  @override
  String get createCustomFoodTitle => 'Eigen voedsel maken';

  @override
  String get foodDetailsSection => 'Voedseldetails';

  @override
  String get valuesPer100 => 'Waarden zijn per 100 g / 100 ml.';

  @override
  String get foodNameLabel => 'Naam voedsel';

  @override
  String get brandOptional => 'Merk (optioneel)';

  @override
  String get nutritionPer100 => 'Voeding per 100 g';

  @override
  String get fieldRequired => 'Verplicht';

  @override
  String get enterValidNumber => 'Voer een geldig getal in';

  @override
  String get saveAndLog => 'Opslaan & portie loggen';

  @override
  String get removeFavourite => 'Favoriet verwijderen';

  @override
  String get addToFavourites => 'Aan favorieten toevoegen';

  @override
  String get servingSizeG => 'Portiegrootte (g)';

  @override
  String get unitGram => 'Gram';

  @override
  String get unitTablespoon => 'Eetlepel';

  @override
  String get unitTeaspoon => 'Theelepel';

  @override
  String get unitCup => 'Kopje';

  @override
  String get unitPiece => 'Stuk';

  @override
  String approxGrams(int grams) {
    return '≈ $grams g';
  }

  @override
  String get addToLabel => 'Toevoegen aan';

  @override
  String addToMeal(String meal) {
    return 'Toevoegen aan $meal';
  }

  @override
  String get scanBarcodeTitle => 'Barcode scannen';

  @override
  String get historyTitle => 'Geschiedenis';

  @override
  String get noLoggedDays => 'Nog geen gelogde dagen.';

  @override
  String get noEntriesThatDay => 'Geen voeding vastgelegd op deze dag.';

  @override
  String get today => 'Vandaag';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get weeklyInsights => 'Wekelijkse inzichten';

  @override
  String get premiumFeature => 'Premiumfunctie';

  @override
  String get upgradeToPremium => 'Upgraden naar Premium';

  @override
  String get sevenDayAverage => 'Gemiddelde van 7 dagen';

  @override
  String kcalAvg(int n) {
    return '$n kcal gem.';
  }

  @override
  String get kcalAvgEmpty => '— kcal gem.';

  @override
  String get weightTrend => 'Gewichtstrend';

  @override
  String get prevMonth => 'Vorige maand';

  @override
  String get nextMonth => 'Volgende maand';

  @override
  String get shareDayTitle => 'Deel je dag';

  @override
  String dayStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen',
      one: '1 dag',
    );
    return '$_temp0';
  }

  @override
  String get goalHit => 'Doel gehaald!';

  @override
  String ofGoal(int n) {
    return 'doel: $n';
  }

  @override
  String get trackedWith => 'bijgehouden met PlateSimple';

  @override
  String get preparing => 'Voorbereiden…';

  @override
  String get share => 'Delen';

  @override
  String shareText(String url) {
    return 'Mijn voeding vandaag — bijgehouden met PlateSimple 🥗\n$url';
  }

  @override
  String get premiumTitle => 'PlateSimple Premium';

  @override
  String get premiumSubtitle =>
      'Wekelijkse inzichten · Gewichtstrend · Health-synchronisatie · Geen advertenties';

  @override
  String get featInsightsTitle => 'Wekelijkse inzichten (7 dagen)';

  @override
  String get featInsightsSub =>
      'Zie je caloriegrafiek en 7-daags gemiddelde in één oogopslag.';

  @override
  String get featAdFreeTitle => 'Advertentievrij';

  @override
  String get featAdFreeSub =>
      'Geen interstitial- of beloningsadvertenties. Nooit.';

  @override
  String get featSupportTitle => 'Steun een solo-ontwikkelaar';

  @override
  String get featSupportSub =>
      'PlateSimple wordt door één persoon gebouwd en onderhouden. Jouw abonnement houdt het draaiende.';

  @override
  String get loadPricingError =>
      'Kon prijzen niet laden.\nControleer je verbinding en probeer opnieuw.';

  @override
  String get choosePlan => 'Kies een abonnement';

  @override
  String get alreadyPremium => 'Je bent al Premium ✓';

  @override
  String get subscribe => 'Abonneren';

  @override
  String get restorePurchases => 'Aankopen herstellen';

  @override
  String get privacyPolicy => 'Privacybeleid';

  @override
  String get termsOfUse => 'Gebruiksvoorwaarden';

  @override
  String get subsRenew =>
      'Abonnementen worden automatisch verlengd. Annuleer altijd via je apparaatinstellingen.';

  @override
  String get premiumRestored => 'Premium succesvol hersteld!';

  @override
  String get noSubFound => 'Geen actief abonnement gevonden.';

  @override
  String get paymentPending =>
      'Betaling in behandeling. Premium wordt automatisch ontgrendeld zodra er betaald is.';

  @override
  String get planYearly => 'Jaarlijks';

  @override
  String get planMonthly => 'Maandelijks';

  @override
  String get bestValue => 'BESTE KEUS';

  @override
  String get billedYearly => 'Eén keer per jaar in rekening gebracht';

  @override
  String get billedMonthly => 'Maandelijks in rekening gebracht';

  @override
  String get freeTrial => 'Gratis proefperiode';

  @override
  String get legendUnder => 'Onder';

  @override
  String get legendOnTarget => 'Op doel';

  @override
  String get legendOver => 'Boven';

  @override
  String get notifTitle => 'Tijd om je maaltijden te loggen 🥗';

  @override
  String get notifBody =>
      'Houd je reeks gaande — log wat je vandaag hebt gegeten!';

  @override
  String get notifChannelName => 'Dagelijkse herinneringen';

  @override
  String get notifChannelDesc =>
      'Herinnert je er elke dag aan om je maaltijden te loggen';

  @override
  String get servingOne => '1 portie';

  @override
  String servingMany(String count) {
    return '$count porties';
  }

  @override
  String get gramsPerServingLabel => 'Portiegrootte (g)';

  @override
  String get gramsPerServingHint =>
      'Optioneel. Toont hoeveelheden ook als porties, bijv. 100 g (2 porties).';

  @override
  String get unlockWithAdToday =>
      'Bekijk een advertentie om het vandaag te zien';

  @override
  String get unlockedForToday => 'Vandaag ontgrendeld';

  @override
  String get unlockAdUnavailable =>
      'Nu geen video beschikbaar. Probeer het zo nog eens.';

  @override
  String get retry => 'Opnieuw proberen';

  @override
  String get sectionYourFoods => 'Jouw voedingsmiddelen';

  @override
  String get sectionOpenFoodFacts => 'Open Food Facts';

  @override
  String get searchCachedLabel => 'Opgeslagen resultaten';

  @override
  String get searchOfflineCached => 'Offline · opgeslagen resultaten';

  @override
  String get searchTypeMore =>
      'Open Food Facts wordt doorzocht terwijl je typt…';

  @override
  String get searchEmptyPrompt =>
      'Zoek in Open Food Facts of scan een barcode.\nVoedingsmiddelen die je logt, verschijnen hier.';

  @override
  String noMatchFor(String query) {
    return 'Geen resultaat voor \"$query\"';
  }

  @override
  String get noMatchHint =>
      'Voeg het zelf toe: het kost een paar seconden en je kunt het opnieuw gebruiken.';

  @override
  String get addAsCustomFood => 'Toevoegen als eigen voedingsmiddel';

  @override
  String get quickAddCalories => 'Snel calorieën toevoegen';

  @override
  String get quickAddTitle => 'Snel toevoegen';

  @override
  String get quickAddNameLabel => 'Naam (optioneel)';

  @override
  String get optionalMacros => 'Macro\'s (optioneel)';

  @override
  String get weightUnitTitle => 'Gewichtseenheid';

  @override
  String get weightUnitSub => 'Voor het loggen en de trendgrafiek.';

  @override
  String get goalsWeightSubtitle =>
      'Log je gewicht hier of vanaf Vandaag. De trendgrafiek staat onder Geschiedenis.';

  @override
  String weightTrendDays(int n) {
    return '$n dagen';
  }

  @override
  String weightTrendChange(String delta, int days) {
    return '$delta in $days dagen';
  }

  @override
  String get weightTrendNoChange =>
      'Log over een paar dagen opnieuw om de verandering te zien.';

  @override
  String get weightTrendNeedMore =>
      'Log je gewicht nog een paar keer, dan verschijnt hier de trend.';

  @override
  String get weightTrendTeaserSub =>
      'Grafiek over 30 en 90 dagen met een 7-daags gemiddelde dat dagelijkse schommelingen gladstrijkt.';

  @override
  String get weightTrendLoggedLegend => 'Gelogd';

  @override
  String get weightTrendAverageLegend => '7-daags gemiddelde';

  @override
  String get healthSyncSettingApple => 'Synchroniseren met Apple Health';

  @override
  String get healthSyncSettingGoogle => 'Synchroniseren met Health Connect';

  @override
  String get healthSyncSettingSubtitle =>
      'Houd je gezondheidsapp gelijk met wat je hier logt.';

  @override
  String get healthSyncExplainApple =>
      'Als dit aanstaat, schrijft PlateSimple de calorieën, macro\'s en het gewicht dat je logt naar Apple Health en leest het daaruit je stappen, actieve calorieën en gewicht. Wat precies mag, kies je in het Health-venster. Er wordt niets ergens anders heen gestuurd.';

  @override
  String get healthSyncExplainGoogle =>
      'Als dit aanstaat, schrijft PlateSimple de calorieën, macro\'s en het gewicht dat je logt naar Health Connect en leest het daaruit je actieve calorieën en gewicht. Wat precies mag, kies je in het Health Connect-venster. Er wordt niets ergens anders heen gestuurd.';

  @override
  String get healthSyncPremiumOnly =>
      'Health-synchronisatie hoort bij Premium.';

  @override
  String get healthSyncTeaserSub =>
      'Stuur wat je logt naar Apple Health of Health Connect en haal stappen en gewicht terug.';

  @override
  String get statWeight => 'Gewicht';

  @override
  String get healthWeightImported =>
      'Gewicht uit Health toegevoegd aan je logboek.';

  @override
  String healthAddWeightToLog(String weight) {
    return '$weight toevoegen aan logboek';
  }

  @override
  String get featWeightTrendTitle => 'Gewichtstrend';

  @override
  String get featWeightTrendSub =>
      'Grafiek over 30 en 90 dagen met 7-daags gemiddelde en je verandering in die periode.';

  @override
  String get featHealthSyncTitle => 'Health-synchronisatie';

  @override
  String get featHealthSyncSub =>
      'Gelogde calorieën en gewicht gaan naar Apple Health of Health Connect; stappen en gewicht komen terug.';

  @override
  String get privacyOptions => 'Privacyopties';

  @override
  String get privacyOptionsSubtitle =>
      'Wijzig je toestemming voor gepersonaliseerde advertenties';

  @override
  String get appearanceTitle => 'Weergave';

  @override
  String get appearanceSubtitle => 'Volg je telefoon of kies zelf een stijl.';

  @override
  String get themeSystem => 'Systeem';

  @override
  String get themeLight => 'Licht';

  @override
  String get themeDark => 'Donker';

  @override
  String get goalReachedToast => 'Vandaag precies op doel. Goed gedaan!';

  @override
  String get waterGoalToast => 'Waterdoel gehaald. Proost!';

  @override
  String foodLoggedToast(String food, String meal) {
    return '$food toegevoegd aan $meal';
  }

  @override
  String get greetingMorning => 'Goedemorgen';

  @override
  String get greetingAfternoon => 'Goedemiddag';

  @override
  String get greetingEvening => 'Goedenavond';

  @override
  String get searchStartTitle => 'Wat ligt er op je bord?';

  @override
  String get mealEmptyHint => 'Nog niets';

  @override
  String get scanHint => 'Houd de barcode binnen het kader';

  @override
  String get torchTooltip => 'Zaklamp';

  @override
  String get waterAddGlass => 'Glas toevoegen';

  @override
  String get waterRemoveGlass => 'Glas verwijderen';

  @override
  String get premiumTag => 'Premium';

  @override
  String get adNotReadyTitle => 'Nu geen video';

  @override
  String get adNotReadyPremiumHint =>
      'Met Premium is dit altijd vrij, zonder advertenties.';

  @override
  String get shareFailed => 'Delen lukte niet. Probeer het opnieuw.';

  @override
  String get reminderPermissionDenied =>
      'Meldingen voor PlateSimple staan uit. Zet ze aan in Instellingen om herinneringen te krijgen.';

  @override
  String get privacyPolicySubtitle => 'Hoe PlateSimple met je gegevens omgaat';

  @override
  String get foodSearchUnreachable =>
      'De voedseldatabase is niet bereikbaar. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get unitServing => 'Portie';

  @override
  String get yesterday => 'Gisteren';

  @override
  String get undo => 'Ongedaan maken';

  @override
  String get chooseDay => 'Kies een dag';

  @override
  String get sameAsYesterday => 'Zelfde als gisteren';

  @override
  String get copyToToday => 'Kopieer naar vandaag';

  @override
  String copiedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items naar vandaag gekopieerd.',
      one: '1 item naar vandaag gekopieerd.',
    );
    return '$_temp0';
  }

  @override
  String get productWithoutCalories =>
      'Van dit product staan geen calorieën in de database. Neem ze over van de verpakking.';

  @override
  String get recipeWithoutWeight =>
      'De ingrediënten van dit recept hebben nog geen gewicht. Bewerk eerst het recept.';

  @override
  String get backupCreate => 'Back-up van alles maken';

  @override
  String get backupCreateSub =>
      'Eén bestand met je dagboek, voedingsmiddelen, recepten en instellingen';

  @override
  String get backupSubject => 'Back-up van PlateSimple';

  @override
  String get backupSaveHere => 'Op dit apparaat bewaren';

  @override
  String get backupSend => 'Naar een andere app sturen';

  @override
  String get backupSaved => 'Back-up bewaard';

  @override
  String get backupNotSaved =>
      'Back-up bewaren lukte niet. Probeer het opnieuw.';

  @override
  String get backupRestore => 'Back-up terugzetten';

  @override
  String get backupRestoreSub => 'Kies een bestand dat je eerder hebt bewaard';

  @override
  String get restoreTitle => 'Deze back-up terugzetten?';

  @override
  String restoreMadeOn(String date) {
    return 'Gemaakt op $date';
  }

  @override
  String get restoreNote =>
      'Wat nieuw is, komt erbij. Wat al op dit apparaat staat, blijft zoals het is.';

  @override
  String get restoreDiary => 'Dagboekregels';

  @override
  String get restoreHere => 'Al op dit apparaat';

  @override
  String get restoreSettings => 'Doelen en instellingen';

  @override
  String get restoreSettingsSub =>
      'Vervangt je doelen, eenheden, herinnering en weergave';

  @override
  String restoreUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items zijn onleesbaar en worden overgeslagen.',
      one: '1 item is onleesbaar en wordt overgeslagen.',
    );
    return '$_temp0';
  }

  @override
  String get restoreAllHere =>
      'Alles uit deze back-up staat al op dit apparaat.';

  @override
  String get restoreButton => 'Terugzetten';

  @override
  String get restoreDone => 'Back-up teruggezet';

  @override
  String get restoreNotABackup =>
      'Dit bestand is geen back-up van PlateSimple.';

  @override
  String get restoreTooNew =>
      'Deze back-up komt uit een nieuwere versie van PlateSimple. Werk de app eerst bij.';

  @override
  String get restoreFavourites => 'Favorieten';

  @override
  String get targetWeight => 'Streefgewicht';

  @override
  String get targetWeightSub =>
      'Kies een gewicht om naartoe te werken en zie wanneer je er bent.';

  @override
  String get targetWeightNeeds =>
      'Je leeftijd, lengte en activiteit zijn nodig om dit veilig te plannen.';

  @override
  String get targetWeightNow => 'Je gewicht nu';

  @override
  String get targetWeightPace => 'Verandering per week';

  @override
  String targetWeightToGo(String weight) {
    return 'Nog $weight';
  }

  @override
  String targetWeightAround(String date) {
    return 'Rond $date';
  }

  @override
  String get targetWeightSteady => 'Op gewicht blijven';

  @override
  String kcalADay(int kcal) {
    return '$kcal kcal per dag';
  }

  @override
  String get targetWeightUseGoal => 'Gebruik als mijn dagdoel';

  @override
  String targetWeightGoalNow(int kcal) {
    return 'Je dagdoel is nu $kcal kcal.';
  }

  @override
  String targetWeightTooLow(String weight) {
    return 'Dat is lager dan gezond is voor je lengte. Kies $weight of meer.';
  }

  @override
  String get targetWeightMinor =>
      'Je bent nog in de groei, dus PlateSimple plant geen gewichtsverlies voor je. Maak je je zorgen over je gewicht, praat dan met een arts.';

  @override
  String get targetWeightLimited =>
      'Minder eten dan dit is niet gezond, dus het gaat langzamer dan je koos. Meer bewegen helpt.';

  @override
  String get targetWeightRemoved => 'Streefgewicht verwijderd';

  @override
  String get targetWeightReached => 'Je hebt je streefgewicht bereikt!';

  @override
  String get targetWeightKeep => 'Op dit gewicht blijven';

  @override
  String get targetWeightNew => 'Nieuw doel';

  @override
  String get adaptiveGoal => 'Meebewegend doel';

  @override
  String get adaptiveGoalSub =>
      'Leert van je maaltijden en je gewicht wat je echt verbruikt en controleert elke week je dagdoel.';

  @override
  String adaptiveMeals(int count, int needed) {
    return '$count van $needed dagen met al je maaltijden';
  }

  @override
  String adaptiveWeighIns(int count, int needed) {
    return '$count van $needed keer gewogen';
  }

  @override
  String get adaptiveMeasuring =>
      'Log al je maaltijden en weeg jezelf een paar keer. Na twee weken weet PlateSimple wat je echt verbruikt.';

  @override
  String adaptiveBurns(int kcal) {
    return 'Je verbruikt ongeveer $kcal kcal per dag, gelogde beweging niet meegeteld.';
  }

  @override
  String adaptiveChange(String change) {
    return 'Je gewicht: $change per week.';
  }

  @override
  String adaptiveNewGoal(int kcal) {
    return 'Nieuw dagdoel: $kcal kcal';
  }

  @override
  String get adaptiveUse => 'Dit doel gebruiken';

  @override
  String get notNow => 'Niet nu';

  @override
  String get adaptiveFits => 'Je dagdoel klopt nog steeds.';

  @override
  String adaptiveNextCheck(String date) {
    return 'Volgende controle: $date';
  }

  @override
  String adaptiveDueSub(int kcal) {
    return 'Je laatste weken laten zien dat $kcal kcal per dag beter bij je past.';
  }

  @override
  String get nutrientFiber => 'Vezels';

  @override
  String get nutrientSugar => 'Suikers';

  @override
  String get nutrientSaturatedFat => 'Verzadigd vet';

  @override
  String get nutrientSalt => 'Zout';

  @override
  String get nutrientsTitle => 'Vezels, suikers en zout';

  @override
  String get nutrientsSub =>
      'Zie hoeveel vezels, suikers, verzadigd vet en zout je op een dag binnenkrijgt.';

  @override
  String nutrientAtLeast(String grams) {
    return 'minstens $grams g';
  }

  @override
  String nutrientAtMost(String grams) {
    return 'hoogstens $grams g';
  }

  @override
  String get nutrientUnknown => 'onbekend';

  @override
  String nutrientsKnown(int known, int total) {
    return 'Vermeld bij $known van $total producten. Het echte totaal kan hoger zijn.';
  }

  @override
  String get nutrientsNoneKnown =>
      'De producten van deze dag vermelden deze waarden niet.';

  @override
  String get nutrientsReference =>
      'De hoeveelheden per dag zijn de gebruikelijke voor een gemiddelde volwassene.';

  @override
  String get moreFromLabel => 'Meer van het etiket';

  @override
  String get moreFromLabelHint =>
      'Optioneel. Laat leeg wat niet op het etiket staat.';

  @override
  String get sugarAboveCarbs =>
      'Suikers horen bij de koolhydraten en kunnen niet meer zijn.';

  @override
  String get saturatedAboveFat =>
      'Verzadigd vet hoort bij het vet en kan niet meer zijn.';

  @override
  String get editFoodTitle => 'Product bewerken';

  @override
  String get deleteFoodTitle => 'Dit product verwijderen?';

  @override
  String get deleteFoodBody =>
      'Wat je ermee hebt gelogd, blijft in je dagboek staan.';

  @override
  String get foodSaved => 'Product opgeslagen';

  @override
  String barcodeKept(String code) {
    return 'Als je $code de volgende keer scant, verschijnt dit product.';
  }

  @override
  String get adaptiveMealsMissing =>
      'Je dagboek komt op minder uit dan een lichaam nodig heeft, dus er ontbreken waarschijnlijk maaltijden. Log alles wat je eet en drinkt, dan volgt je echte getal.';

  @override
  String get mealRemindersTitle => 'Maaltijdherinneringen';

  @override
  String get mealRemindersSub =>
      'Alleen als je de maaltijd nog niet hebt gelogd';

  @override
  String get mealRemindersNote =>
      'Staat een maaltijd al in je dagboek, dan blijft het stil. Open je de app twee weken niet, dan stoppen de herinneringen vanzelf.';

  @override
  String get mealReminderBreakfast => 'Wat had je als ontbijt?';

  @override
  String get mealReminderLunch => 'Wat had je als lunch?';

  @override
  String get mealReminderDinner => 'Wat had je als diner?';

  @override
  String get mealReminderBody => 'Tik om het in je dagboek te zetten.';

  @override
  String mealReminderTime(String meal) {
    return '$meal: tijd';
  }

  @override
  String get fastingTitle => 'Vasten';

  @override
  String get fastingSub =>
      'Een timer voor de uren tussen je diner en de volgende maaltijd.';

  @override
  String get fastingShow => 'Vastentimer tonen';

  @override
  String get fastingShowSub => 'Als kaart op het scherm Vandaag';

  @override
  String get fastingNoteTitle => 'Vasten is niet voor iedereen';

  @override
  String get fastingNote =>
      'Vast niet als je zwanger bent, borstvoeding geeft of een eetstoornis hebt of hebt gehad. Heb je diabetes of een andere aandoening, of gebruik je medicijnen, vraag het dan eerst aan je arts. Stop als je je niet goed voelt.';

  @override
  String get fastingTurnOn => 'Aanzetten';

  @override
  String get fastingForAdults =>
      'De vastentimer is voor mensen van 18 jaar en ouder.';

  @override
  String get fastingUnderweight =>
      'Je gewicht ligt onder het gezonde bereik voor je lengte, daarom blijft de vastentimer uit.';

  @override
  String get fastingNotify => 'Laat het weten als ik mijn doel haal';

  @override
  String fastHours(int hours) {
    return '$hours u';
  }

  @override
  String fastLength(int hours, int minutes) {
    return '$hours u $minutes min';
  }

  @override
  String get fastStart => 'Vasten starten';

  @override
  String get fastEnd => 'Vasten stoppen';

  @override
  String get fastStartedEarlier => 'Ik begon eerder';

  @override
  String get fastEndedEarlier => 'Ik heb eerder gegeten';

  @override
  String get fastStarted => 'Begonnen';

  @override
  String fastUntil(String hours, String time) {
    return 'Doel: $hours, tot $time';
  }

  @override
  String fastReached(String hours) {
    return 'Doel van $hours gehaald. Eet wanneer je wilt.';
  }

  @override
  String fastLast(String length) {
    return 'Vorige keer: $length';
  }

  @override
  String get fastRecent => 'Je laatste vastenperiodes';

  @override
  String fastSaved(String length) {
    return 'Opgeslagen: $length';
  }

  @override
  String get fastTooShort =>
      'Gestopt. Korter dan een uur wordt niet opgeslagen.';

  @override
  String fastForgotten(String day) {
    return 'Loopt sinds $day. Wanneer at je weer?';
  }

  @override
  String fastFood(String time) {
    return 'Je hebt om $time eten gelogd.';
  }

  @override
  String fastEndAt(String time) {
    return 'Stop om $time';
  }

  @override
  String get fastGoOn => 'Ik vast nog';

  @override
  String get fastNotYet => 'Die tijd moet nog komen.';

  @override
  String get fastOverlap => 'Toen was je nog bezig met de vorige keer.';

  @override
  String fastNotifTitle(String hours) {
    return 'Je hebt $hours gevast';
  }

  @override
  String get fastNotifBody =>
      'Doel gehaald. Eet wanneer je wilt en stop het vasten in de app.';

  @override
  String get fastDeleted => 'Vastenperiode verwijderd';

  @override
  String get sectionBasicFoods => 'Alledaagse producten';

  @override
  String get basicFoodsHint => 'Gemiddelde waarden, ook offline';

  @override
  String get reportTitle => 'Rapport';

  @override
  String get reportSub =>
      'Gemiddelden, maaltijden, weekdagen en wat je het vaakst logt, over 30 dagen, 3 maanden of een jaar.';

  @override
  String reportMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n maanden',
      one: '1 maand',
    );
    return '$_temp0';
  }

  @override
  String get reportPerDay => 'Gemiddeld per dag';

  @override
  String reportMore(String kcal) {
    return '$kcal kcal meer dan in de periode ervoor';
  }

  @override
  String reportLess(String kcal) {
    return '$kcal kcal minder dan in de periode ervoor';
  }

  @override
  String get reportSame => 'Ongeveer evenveel als in de periode ervoor';

  @override
  String get reportLoggedDays => 'Gelogde dagen';

  @override
  String reportOnGoal(String goal) {
    return 'Dagen rond je doel van $goal kcal';
  }

  @override
  String get reportByMeal => 'Per maaltijd';

  @override
  String get reportByWeekday => 'Per weekdag';

  @override
  String get reportFoods => 'Wat je het vaakst logt';

  @override
  String get reportNote =>
      'Vandaag is nog niet voorbij en telt dus niet mee. Dagen zonder eten in je dagboek blijven buiten beschouwing.';

  @override
  String get reportEmptyTitle => 'Nog te weinig dagen';

  @override
  String get reportEmptyBody =>
      'Een rapport heeft minstens 3 dagen met eten in je dagboek nodig, vandaag niet meegeteld.';

  @override
  String get macSettings => 'Instellingen';

  @override
  String get macPreviousDay => 'Vorige dag';

  @override
  String get macNextDay => 'Volgende dag';

  @override
  String get macSearchHint => 'Zoek voedsel of typ een barcode';

  @override
  String get macSearchEmpty =>
      'Zoek in Open Food Facts of typ een barcode.\nVoedingsmiddelen die je logt, verschijnen hier.';

  @override
  String get macBarcodeTitle => 'Barcode typen';

  @override
  String get macBarcodeHint => 'Cijfers onder de streepjes';

  @override
  String get macBarcodeBody =>
      'Typ de cijfers onder de streepjes en druk op Return. Een USB-scanner werkt ook.';

  @override
  String get macBarcodeInvalid =>
      'Een barcode heeft 8, 12, 13 of 14 cijfers. Controleer het nummer en probeer het opnieuw.';

  @override
  String macBarcodeKept(String code) {
    return 'Als je $code de volgende keer typt, verschijnt dit product.';
  }

  @override
  String get macChoose => 'Kiezen';

  @override
  String get macAddAgain => 'Zelfde als vorige keer';

  @override
  String get macBack => 'Terug';

  @override
  String macMoveTo(String meal) {
    return 'Verplaats naar $meal';
  }

  @override
  String macShowAll(int count) {
    return 'Toon alles ($count)';
  }

  @override
  String get macNoRecipes =>
      'Nog geen recepten. Stel samen wat je vaak kookt en log het als één product.';

  @override
  String get macWelcome =>
      'Snel, overzichtelijk calorieën tellen.\nJe hele dag in één venster. Geen rommel.';

  @override
  String get macSubsRenew =>
      'Abonnementen worden automatisch verlengd. Annuleer altijd in de App Store.';

  @override
  String get macAppearanceSub => 'Volg je Mac of kies zelf een stijl.';

  @override
  String get macReminderBody => 'Klik om het in je dagboek te zetten.';

  @override
  String get macRemindersOff =>
      'Meldingen voor PlateSimple staan uit. Zet ze aan in Systeeminstellingen om herinneringen te krijgen.';

  @override
  String get macOpenSystemSettings => 'Open Systeeminstellingen';

  @override
  String get macPremiumEverywhere =>
      'Eén abonnement voor je iPhone, iPad en Mac.';

  @override
  String get macManageSubscription => 'Abonnement beheren';

  @override
  String get macExportSaved => 'Export bewaard';

  @override
  String get macExportFailed =>
      'Export bewaren lukte niet. Probeer het opnieuw.';

  @override
  String get macSaveHere => 'Bewaar hier';

  @override
  String macTrialDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen gratis',
      one: '1 dag gratis',
    );
    return '$_temp0';
  }

  @override
  String get macUnsavedTitle => 'Sluiten zonder op te slaan?';

  @override
  String get macUnsavedBody => 'Wat je hier hebt ingevuld, gaat verloren.';

  @override
  String get macDontSave => 'Niet opslaan';
}
