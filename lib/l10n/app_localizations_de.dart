// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'PlateSimple';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Speichern';

  @override
  String get delete => 'Löschen';

  @override
  String get update => 'Aktualisieren';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get remove => 'Entfernen';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get add => 'Hinzufügen';

  @override
  String get logAction => 'Erfassen';

  @override
  String get getStarted => 'Loslegen';

  @override
  String get continueLabel => 'Weiter';

  @override
  String get letsGo => 'Los geht\'s!';

  @override
  String get skipForNow => 'Vorerst überspringen';

  @override
  String get openSettings => 'Einstellungen öffnen';

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String get navToday => 'Heute';

  @override
  String get navHistory => 'Verlauf';

  @override
  String get navGoals => 'Ziele';

  @override
  String get macroCalories => 'Kalorien';

  @override
  String get macroProtein => 'Eiweiß';

  @override
  String get macroCarbs => 'Kohlenh.';

  @override
  String get macroFat => 'Fett';

  @override
  String get fieldCalories => 'Kalorien';

  @override
  String get fieldProtein => 'Eiweiß';

  @override
  String get fieldCarbohydrates => 'Kohlenhydrate';

  @override
  String get fieldFat => 'Fett';

  @override
  String get fieldDailyCalories => 'Tägliche Kalorien';

  @override
  String get fieldProteinPct => 'Eiweiß %';

  @override
  String get fieldCarbsPct => 'Kohlenhydrate %';

  @override
  String get fieldFatPct => 'Fett %';

  @override
  String get calculatedCalories => 'Berechnete Kalorien';

  @override
  String get goalModeManual => 'Manuell';

  @override
  String get goalModePercent => '% → Makros';

  @override
  String get goalModeMacros => 'Makros → kcal';

  @override
  String get goalModeManualDesc =>
      'Gib deine Kalorien und Makro-Gramm direkt ein.';

  @override
  String get goalModePercentDesc =>
      'Gib die Gesamtkalorien und die %-Aufteilung ein — Gramm werden live berechnet.';

  @override
  String get goalModeMacrosDesc =>
      'Gib deine Makro-Gramm ein — Gesamtkalorien werden live berechnet.';

  @override
  String get pctTotalOk => 'Prozente ergeben 100% ✓';

  @override
  String pctTotalOff(int sum) {
    return 'Prozente ergeben $sum% (sollten 100% sein)';
  }

  @override
  String pctHintProtein(int grams) {
    return '  → $grams g Eiweiß';
  }

  @override
  String pctHintCarbs(int grams) {
    return '  → $grams g Kohlenhydrate';
  }

  @override
  String pctHintFat(int grams) {
    return '  → $grams g Fett';
  }

  @override
  String get welcomeTitle => 'Willkommen bei PlateSimple';

  @override
  String get welcomeSubtitle =>
      'Schnelles, klares Kalorienzählen.\nKostenloses Barcode-Scannen. Kein Ballast.';

  @override
  String get onbSetGoalsTitle => 'Lege deine Tagesziele fest';

  @override
  String get onbSetGoalsSubtitle =>
      'Du kannst sie jederzeit unter Ziele ändern.';

  @override
  String get onbStayOnTrackTitle => 'Bleib am Ball';

  @override
  String get onbStayOnTrackBody =>
      'Erlaube Benachrichtigungen, damit wir dich ans Erfassen erinnern und deine Serie am Leben halten können.';

  @override
  String get goalsDailyTargets => 'Tägliche Nährwertziele';

  @override
  String get goalsChooseHow => 'Wähle, wie du deine Ziele festlegen möchtest.';

  @override
  String get goalsCalcTdee => 'Mit TDEE / BMI berechnen';

  @override
  String get goalsSaveBtn => 'Ziele speichern';

  @override
  String get goalsSavedSnack => 'Ziele gespeichert!';

  @override
  String get waterTrackingTitle => 'Wasser-Tracking';

  @override
  String get waterTrackingSubtitle =>
      'Verfolge deine tägliche Wasseraufnahme auf dem Startbildschirm.';

  @override
  String get waterShowTracker => 'Wasser-Tracker anzeigen';

  @override
  String get waterShowTrackerSub => 'Zeigt die Wasserkarte im Heute-Bildschirm';

  @override
  String get waterDailyGoal => 'Tagesziel';

  @override
  String get waterGlassesUnit => 'Gläser';

  @override
  String get water => 'Wasser';

  @override
  String waterCount(int glasses, int goal) {
    return '$glasses / $goal Gläser';
  }

  @override
  String get resetWaterTitle => 'Wasser zurücksetzen?';

  @override
  String get resetWaterBody => 'Den heutigen Wasserstand auf 0 zurücksetzen?';

  @override
  String get reminderTitle => 'Tägliche Erinnerung';

  @override
  String get reminderSubtitle =>
      'Erhalte täglich einen Anstoß, deine Mahlzeiten zu erfassen.';

  @override
  String get reminderEnable => 'Erinnerung aktivieren';

  @override
  String get reminderEnableSub => 'Sendet eine tägliche Benachrichtigung';

  @override
  String get reminderTimeLabel => 'Erinnerungszeit';

  @override
  String get feedbackTitle => 'Feedback';

  @override
  String get feedbackBody =>
      'Ich bin Einzelentwickler und dein Feedback hilft, PlateSimple besser zu machen. Dauert weniger als eine Minute!';

  @override
  String get feedbackShare => 'Feedback teilen';

  @override
  String get rateApp => 'PlateSimple bewerten';

  @override
  String get rateAppSub =>
      'Eine Bewertung hilft anderen, PlateSimple zu finden';

  @override
  String get dataExportTitle => 'Sicherung und Export';

  @override
  String get dataExportSubtitle =>
      'Deine Daten bleiben auf diesem Gerät. Bewahre eine Kopie an einem sicheren Ort auf.';

  @override
  String get exportCsv => 'Als CSV exportieren';

  @override
  String get exportCsvSub => 'Tabellenkalkulations-kompatibel';

  @override
  String get aboutTitle => 'Über PlateSimple';

  @override
  String get moreFromZiba => 'Mehr von ZiBa';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get foodDataCredit =>
      'Lebensmitteldaten von Open Food Facts (openfoodfacts.org): eine offene Datenbank, von allen gemacht.';

  @override
  String get premiumBannerUpgradeTitle => 'Auf Premium upgraden';

  @override
  String get premiumBannerMemberTitle => 'Du bist Premium-Mitglied';

  @override
  String get premiumBannerUpgradeSub =>
      'Wöchentliche Einblicke · Gewichtstrend · Health-Sync · Keine Werbung';

  @override
  String get premiumBannerMemberSub =>
      'Wöchentliche Einblicke · Gewichtstrend · Health-Sync · Keine Werbung';

  @override
  String get tdeeTitle => 'TDEE-Rechner';

  @override
  String get tdeeSubtitle =>
      'Gib deine Daten ein, um deinen Gesamtumsatz zu berechnen und dein Kalorienziel automatisch festzulegen.';

  @override
  String get sexMale => 'Männlich';

  @override
  String get sexFemale => 'Weiblich';

  @override
  String get fieldAge => 'Alter';

  @override
  String get fieldHeight => 'Größe';

  @override
  String get fieldWeight => 'Gewicht';

  @override
  String get unitYears => 'Jahre';

  @override
  String get activityLevelLabel => 'Aktivitätsniveau';

  @override
  String get goalLabel => 'Ziel';

  @override
  String get calculate => 'Berechnen';

  @override
  String get tdeeInvalid => 'Bitte gib für alle Felder gültige Werte ein.';

  @override
  String get yourResults => 'Deine Ergebnisse';

  @override
  String get bmrLabel => 'Grundumsatz (BMR)';

  @override
  String get tdeeMaintenance => 'TDEE (Erhaltung)';

  @override
  String get tdeeNoteUnderweight =>
      'Dein Gewicht ist schon eher niedrig. Dieses Ziel hält es deshalb stabil, statt es zu senken.';

  @override
  String get tdeeNoteMinor =>
      'Du bist noch im Wachstum. Dieses Ziel deckt deshalb deinen Bedarf, statt Kalorien einzusparen.';

  @override
  String get bmiLabel => 'BMI';

  @override
  String get suggestedGoals => 'Vorgeschlagene Ziele';

  @override
  String get applyGoals => 'Diese Ziele übernehmen';

  @override
  String get tdeeAppliedSnack => 'Ziele über den TDEE-Rechner aktualisiert!';

  @override
  String get activitySedentary => 'Sitzend (wenig oder keine Bewegung)';

  @override
  String get activityLight => 'Leicht aktiv (1–3 Tage/Woche)';

  @override
  String get activityModerate => 'Mäßig aktiv (3–5 Tage/Woche)';

  @override
  String get activityVery => 'Sehr aktiv (6–7 Tage/Woche)';

  @override
  String get activityExtra => 'Extrem aktiv (körperliche Arbeit + Training)';

  @override
  String get goalLose => 'Abnehmen';

  @override
  String get goalMaintain => 'Gewicht halten';

  @override
  String get goalGain => 'Zunehmen';

  @override
  String get bmiUnderweight => 'Untergewicht';

  @override
  String get bmiNormal => 'Normalgewicht';

  @override
  String get bmiOverweight => 'Übergewicht';

  @override
  String get bmiObese => 'Adipositas';

  @override
  String get todayShareTooltip => 'Teile deinen Tag';

  @override
  String get todayCopyTooltip => 'Gestrige Mahlzeiten kopieren';

  @override
  String get logFood => 'Essen erfassen';

  @override
  String get emptyTodayTitle => 'Heute noch nichts erfasst';

  @override
  String get emptyTodayBody =>
      'Erfasse deine erste Mahlzeit, um Kalorien und Makros zu verfolgen.';

  @override
  String get copyYesterdayTitle => 'Gestern kopieren?';

  @override
  String copyYesterdayBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge von gestern auf heute kopieren?',
      one: '1 Eintrag von gestern auf heute kopieren?',
    );
    return '$_temp0';
  }

  @override
  String get copyYesterdayNone => 'Gestern nichts erfasst.';

  @override
  String get copyAction => 'Kopieren';

  @override
  String copiedSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge von gestern kopiert.',
      one: '1 Eintrag von gestern kopiert.',
    );
    return '$_temp0';
  }

  @override
  String get kcalEaten => 'kcal gegessen';

  @override
  String get netKcal => 'netto kcal';

  @override
  String kcalLeft(int n) {
    return '$n übrig';
  }

  @override
  String kcalOver(int n) {
    return '$n drüber';
  }

  @override
  String kcalBurnedLine(int n) {
    return '−$n verbrannt';
  }

  @override
  String get bodyWeight => 'Körpergewicht';

  @override
  String get notLoggedToday => 'Heute nicht erfasst';

  @override
  String get logWeight => 'Gewicht erfassen';

  @override
  String get weightInvalid => 'Gib ein gültiges Gewicht ein.';

  @override
  String weightSubtitleToday(String kg) {
    return '$kg  ·  heute erfasst';
  }

  @override
  String weightSubtitleDate(String kg, String date) {
    return '$kg  ·  erfasst am $date';
  }

  @override
  String get healthSync => 'Health-Sync';

  @override
  String get healthConnectApple =>
      'Verbinde Apple Health, um verbrannte Kalorien zu importieren und deine Ernährung zu synchronisieren.';

  @override
  String get healthConnectGoogle =>
      'Verbinde Google Health Connect, um verbrannte Kalorien zu importieren und deine Ernährung zu synchronisieren.';

  @override
  String get connectHealth => 'Health verbinden';

  @override
  String get healthDeniedIos =>
      'Öffne Einstellungen → Datenschutz & Sicherheit → Health → PlateSimple, um Zugriff zu gewähren.';

  @override
  String get healthDeniedAndroid =>
      'Öffne Health Connect und gewähre PlateSimple die Berechtigungen.';

  @override
  String get statSteps => 'Schritte';

  @override
  String get statBurned => 'Verbrannt';

  @override
  String get syncNutrition => 'Ernährung mit Health synchronisieren';

  @override
  String get healthSynced => 'Ernährung mit Health synchronisiert!';

  @override
  String get healthWriteFailed => 'Konnte nicht in Health schreiben.';

  @override
  String get healthNotGranted =>
      'Kein Health-Zugriff gewährt. Berechtigungen prüfen.';

  @override
  String get activity => 'Aktivität';

  @override
  String get noActivityToday => 'Heute keine Aktivität erfasst.';

  @override
  String get addActivity => 'Aktivität hinzufügen';

  @override
  String get logActivityTitle => 'Aktivität erfassen';

  @override
  String get presets => 'Vorlagen';

  @override
  String get manual => 'Manuell';

  @override
  String get activityNameLabel => 'Name der Aktivität';

  @override
  String get activityNameHint => 'z. B. Fußball, Tanzen…';

  @override
  String get caloriesBurnedLabel => 'Verbrannte Kalorien';

  @override
  String get durationLabel => 'Dauer';

  @override
  String estimatedBurned(int n) {
    return 'Geschätzt: ~$n kcal verbrannt';
  }

  @override
  String get enterValidDuration => 'Gib eine gültige Dauer ein.';

  @override
  String get enterCaloriesBurned => 'Gib die verbrannten Kalorien ein.';

  @override
  String get selectActivityFirst => 'Wähle zuerst eine Aktivität.';

  @override
  String get customActivity => 'Eigene Aktivität';

  @override
  String get actWalking => 'Gehen';

  @override
  String get actRunning => 'Laufen';

  @override
  String get actCycling => 'Radfahren';

  @override
  String get actSwimming => 'Schwimmen';

  @override
  String get actWeightTraining => 'Krafttraining';

  @override
  String get actYoga => 'Yoga';

  @override
  String get actHIIT => 'HIIT';

  @override
  String get actHiking => 'Wandern';

  @override
  String get mealBreakfast => 'Frühstück';

  @override
  String get mealLunch => 'Mittagessen';

  @override
  String get mealDinner => 'Abendessen';

  @override
  String get mealSnack => 'Snack';

  @override
  String get deleteEntryTitle => 'Eintrag löschen?';

  @override
  String deleteEntryBody(String name, String meal) {
    return '\"$name\" aus $meal entfernen?';
  }

  @override
  String get tapToEdit => 'tippen zum Bearbeiten';

  @override
  String get servingSizeLabel => 'Portionsgröße';

  @override
  String get addFoodTitle => 'Essen hinzufügen';

  @override
  String get pickIngredientTitle => 'Zutat wählen';

  @override
  String get tabSearch => 'Suche';

  @override
  String get tabRecentFav => 'Zuletzt & Favoriten';

  @override
  String get tabRecipes => 'Rezepte';

  @override
  String get tabMyFoods => 'Meine Lebensmittel';

  @override
  String get searchHint => 'Lebensmittel suchen…';

  @override
  String get scanTooltip => 'Barcode scannen';

  @override
  String get createCustomFood => 'Eigenes Lebensmittel erstellen';

  @override
  String get sectionFavourites => 'Favoriten ⭐';

  @override
  String get sectionRecent => 'Zuletzt';

  @override
  String get noFoodsYet => 'Noch keine Lebensmittel.';

  @override
  String get unlockScannerTitle => 'Barcode-Scanner freischalten';

  @override
  String get unlockScannerBody =>
      'Sieh dir eine kurze Werbung an, um den Barcode-Scanner für den Rest des Tages freizuschalten.';

  @override
  String get watchAd => 'Werbung ansehen';

  @override
  String get adUnavailable =>
      'Werbung gerade nicht verfügbar. Versuche es gleich erneut.';

  @override
  String get productNotFound => 'Produkt nicht in der Datenbank gefunden.';

  @override
  String get createNewRecipe => 'Neues Rezept erstellen';

  @override
  String get noRecipesYet =>
      'Noch keine Rezepte.\nTippe auf \"Neues Rezept erstellen\", um zu starten.';

  @override
  String recipePerServing(int kcal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Portionen',
      one: '1 Portion',
    );
    return '$kcal kcal/Portion  ·  $_temp0';
  }

  @override
  String recipeKcalPerServing(int kcal) {
    return '$kcal kcal pro Portion';
  }

  @override
  String get servingsToLog => 'Zu erfassende Portionen';

  @override
  String get createRecipeTitle => 'Rezept erstellen';

  @override
  String get editRecipeTitle => 'Rezept bearbeiten';

  @override
  String get recipeNameLabel => 'Rezeptname';

  @override
  String get recipeNameRequired => 'Rezeptname ist erforderlich.';

  @override
  String get recipeDescLabel => 'Beschreibung (optional)';

  @override
  String get servingsLabel => 'Portionen';

  @override
  String get ingredients => 'Zutaten';

  @override
  String get addAtLeastOne => 'Füge mindestens eine Zutat hinzu.';

  @override
  String get noIngredientsYet => 'Noch keine Zutaten.';

  @override
  String get nutritionSummary => 'Nährwertübersicht';

  @override
  String get total => 'Gesamt';

  @override
  String get perServing => 'Pro Portion';

  @override
  String perServingCount(int count) {
    return 'Pro Portion ($count Portionen)';
  }

  @override
  String get createCustomFoodTitle => 'Eigenes Lebensmittel erstellen';

  @override
  String get foodDetailsSection => 'Lebensmitteldetails';

  @override
  String get valuesPer100 => 'Werte sind pro 100 g / 100 ml.';

  @override
  String get foodNameLabel => 'Name des Lebensmittels';

  @override
  String get brandOptional => 'Marke (optional)';

  @override
  String get nutritionPer100 => 'Nährwerte pro 100 g';

  @override
  String get fieldRequired => 'Erforderlich';

  @override
  String get enterValidNumber => 'Gib eine gültige Zahl ein';

  @override
  String get saveAndLog => 'Speichern & Portion erfassen';

  @override
  String get removeFavourite => 'Favorit entfernen';

  @override
  String get addToFavourites => 'Zu Favoriten hinzufügen';

  @override
  String get servingSizeG => 'Portionsgröße (g)';

  @override
  String get unitGram => 'Gramm';

  @override
  String get unitTablespoon => 'Esslöffel';

  @override
  String get unitTeaspoon => 'Teelöffel';

  @override
  String get unitCup => 'Tasse';

  @override
  String get unitPiece => 'Stück';

  @override
  String approxGrams(int grams) {
    return '≈ $grams g';
  }

  @override
  String get addToLabel => 'Hinzufügen zu';

  @override
  String addToMeal(String meal) {
    return 'Zu $meal hinzufügen';
  }

  @override
  String get scanBarcodeTitle => 'Barcode scannen';

  @override
  String get historyTitle => 'Verlauf';

  @override
  String get noLoggedDays => 'Noch keine erfassten Tage.';

  @override
  String get noEntriesThatDay =>
      'An diesem Tag wurden keine Lebensmittel erfasst.';

  @override
  String get today => 'Heute';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
    );
    return '$_temp0';
  }

  @override
  String get weeklyInsights => 'Wöchentliche Einblicke';

  @override
  String get premiumFeature => 'Premium-Funktion';

  @override
  String get upgradeToPremium => 'Auf Premium upgraden';

  @override
  String get sevenDayAverage => '7-Tage-Durchschnitt';

  @override
  String kcalAvg(int n) {
    return '$n kcal Ø';
  }

  @override
  String get kcalAvgEmpty => '— kcal Ø';

  @override
  String get weightTrend => 'Gewichtstrend';

  @override
  String get prevMonth => 'Vorheriger Monat';

  @override
  String get nextMonth => 'Nächster Monat';

  @override
  String get shareDayTitle => 'Teile deinen Tag';

  @override
  String dayStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get goalHit => 'Ziel erreicht!';

  @override
  String ofGoal(int n) {
    return 'Ziel: $n';
  }

  @override
  String get trackedWith => 'erfasst mit PlateSimple';

  @override
  String get preparing => 'Wird vorbereitet…';

  @override
  String get share => 'Teilen';

  @override
  String shareText(String url) {
    return 'Meine Ernährung heute — erfasst mit PlateSimple 🥗\n$url';
  }

  @override
  String get premiumTitle => 'PlateSimple Premium';

  @override
  String get premiumSubtitle =>
      'Wöchentliche Einblicke · Gewichtstrend · Health-Sync · Keine Werbung';

  @override
  String get featInsightsTitle => 'Wöchentliche Einblicke (7 Tage)';

  @override
  String get featInsightsSub =>
      'Sieh deine Kalorienkurve und den 7-Tage-Durchschnitt auf einen Blick.';

  @override
  String get featAdFreeTitle => 'Werbefrei';

  @override
  String get featAdFreeSub =>
      'Keine Interstitial- oder Rewarded-Werbung. Niemals.';

  @override
  String get featSupportTitle => 'Unterstütze einen Einzelentwickler';

  @override
  String get featSupportSub =>
      'PlateSimple wird von einer Person entwickelt und gepflegt. Dein Abo hält es am Laufen.';

  @override
  String get loadPricingError =>
      'Preise konnten nicht geladen werden.\nPrüfe deine Verbindung und versuche es erneut.';

  @override
  String get choosePlan => 'Wähle einen Tarif';

  @override
  String get alreadyPremium => 'Du bist bereits Premium ✓';

  @override
  String get subscribe => 'Abonnieren';

  @override
  String get restorePurchases => 'Käufe wiederherstellen';

  @override
  String get privacyPolicy => 'Datenschutz';

  @override
  String get termsOfUse => 'Nutzungsbedingungen';

  @override
  String get subsRenew =>
      'Abos verlängern sich automatisch. Jederzeit in den Geräteeinstellungen kündbar.';

  @override
  String get premiumRestored => 'Premium erfolgreich wiederhergestellt!';

  @override
  String get noSubFound => 'Kein aktives Abo gefunden.';

  @override
  String get paymentPending =>
      'Zahlung ausstehend. Premium wird automatisch freigeschaltet, sobald sie bezahlt ist.';

  @override
  String get planYearly => 'Jährlich';

  @override
  String get planMonthly => 'Monatlich';

  @override
  String get bestValue => 'BESTER WERT';

  @override
  String get billedYearly => 'Einmal pro Jahr abgerechnet';

  @override
  String get billedMonthly => 'Monatlich abgerechnet';

  @override
  String get freeTrial => 'Kostenlose Testphase';

  @override
  String get legendUnder => 'Unter';

  @override
  String get legendOnTarget => 'Im Ziel';

  @override
  String get legendOver => 'Über';

  @override
  String get notifTitle => 'Zeit, deine Mahlzeiten zu erfassen 🥗';

  @override
  String get notifBody =>
      'Halte deine Serie am Laufen — erfasse, was du heute gegessen hast!';

  @override
  String get notifChannelName => 'Tägliche Erinnerungen';

  @override
  String get notifChannelDesc =>
      'Erinnert dich täglich daran, deine Mahlzeiten zu erfassen';

  @override
  String get servingOne => '1 Portion';

  @override
  String servingMany(String count) {
    return '$count Portionen';
  }

  @override
  String get gramsPerServingLabel => 'Portionsgröße (g)';

  @override
  String get gramsPerServingHint =>
      'Optional. Zeigt Mengen zusätzlich als Portionen, z. B. 100 g (2 Portionen).';

  @override
  String get unlockWithAdToday => 'Video ansehen und heute freischalten';

  @override
  String get unlockedForToday => 'Heute freigeschaltet';

  @override
  String get unlockAdUnavailable =>
      'Gerade kein Video verfügbar. Versuche es gleich noch einmal.';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get sectionYourFoods => 'Deine Lebensmittel';

  @override
  String get sectionOpenFoodFacts => 'Open Food Facts';

  @override
  String get searchCachedLabel => 'Gespeicherte Ergebnisse';

  @override
  String get searchOfflineCached => 'Offline · gespeicherte Ergebnisse';

  @override
  String get searchTypeMore => 'Open Food Facts wird beim Tippen durchsucht…';

  @override
  String get searchEmptyPrompt =>
      'Durchsuche Open Food Facts oder scanne einen Barcode.\nLebensmittel, die du erfasst, erscheinen hier.';

  @override
  String noMatchFor(String query) {
    return 'Kein Treffer für „$query“';
  }

  @override
  String get noMatchHint =>
      'Füge es selbst hinzu – das dauert nur ein paar Sekunden und du kannst es wiederverwenden.';

  @override
  String get addAsCustomFood => 'Als eigenes Lebensmittel hinzufügen';

  @override
  String get quickAddCalories => 'Kalorien schnell hinzufügen';

  @override
  String get quickAddTitle => 'Schnell hinzufügen';

  @override
  String get quickAddNameLabel => 'Name (optional)';

  @override
  String get optionalMacros => 'Makros (optional)';

  @override
  String get weightUnitTitle => 'Gewichtseinheit';

  @override
  String get weightUnitSub => 'Fürs Erfassen und das Trenddiagramm.';

  @override
  String get goalsWeightSubtitle =>
      'Wiege dich hier oder unter Heute. Das Trenddiagramm findest du im Verlauf.';

  @override
  String weightTrendDays(int n) {
    return '$n Tage';
  }

  @override
  String weightTrendChange(String delta, int days) {
    return '$delta in $days Tagen';
  }

  @override
  String get weightTrendNoChange =>
      'Erfasse in ein paar Tagen erneut, um die Veränderung zu sehen.';

  @override
  String get weightTrendNeedMore =>
      'Erfasse dein Gewicht noch ein paar Mal, dann erscheint hier der Trend.';

  @override
  String get weightTrendTeaserSub =>
      '30- und 90-Tage-Diagramm mit 7-Tage-Durchschnitt, der tägliche Schwankungen glättet.';

  @override
  String get weightTrendLoggedLegend => 'Erfasst';

  @override
  String get weightTrendAverageLegend => '7-Tage-Durchschnitt';

  @override
  String get healthSyncSettingApple => 'Mit Apple Health synchronisieren';

  @override
  String get healthSyncSettingGoogle => 'Mit Health Connect synchronisieren';

  @override
  String get healthSyncSettingSubtitle =>
      'Halte deine Gesundheits-App auf dem Stand deines Protokolls.';

  @override
  String get healthSyncExplainApple =>
      'Wenn aktiv, schreibt PlateSimple die erfassten Kalorien, Makros und dein Gewicht in Apple Health und liest daraus Schritte, aktive Kalorien und Gewicht. Was genau erlaubt ist, entscheidest du in der Health-Abfrage. Nichts wird woandershin gesendet.';

  @override
  String get healthSyncExplainGoogle =>
      'Wenn aktiv, schreibt PlateSimple die erfassten Kalorien, Makros und dein Gewicht in Health Connect und liest daraus aktive Kalorien und Gewicht. Was genau erlaubt ist, entscheidest du in der Health-Connect-Abfrage. Nichts wird woandershin gesendet.';

  @override
  String get healthSyncPremiumOnly => 'Health-Sync ist Teil von Premium.';

  @override
  String get healthSyncTeaserSub =>
      'Schicke dein Protokoll an Apple Health oder Health Connect und hole Schritte und Gewicht zurück.';

  @override
  String get statWeight => 'Gewicht';

  @override
  String get healthWeightImported =>
      'Gewicht aus Health zu deinem Protokoll hinzugefügt.';

  @override
  String healthAddWeightToLog(String weight) {
    return '$weight ins Protokoll';
  }

  @override
  String get featWeightTrendTitle => 'Gewichtstrend';

  @override
  String get featWeightTrendSub =>
      '30- und 90-Tage-Diagramm mit 7-Tage-Durchschnitt und deiner Veränderung im Zeitraum.';

  @override
  String get featHealthSyncTitle => 'Health-Sync';

  @override
  String get featHealthSyncSub =>
      'Erfasste Kalorien und Gewicht gehen an Apple Health oder Health Connect; Schritte und Gewicht kommen zurück.';

  @override
  String get privacyOptions => 'Datenschutzoptionen';

  @override
  String get privacyOptionsSubtitle =>
      'Ändere deine Einwilligung zu personalisierter Werbung';

  @override
  String get appearanceTitle => 'Darstellung';

  @override
  String get appearanceSubtitle =>
      'Wie dein Handy, oder wähle selbst hell oder dunkel.';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get goalReachedToast => 'Heute genau im Ziel. Gut gemacht!';

  @override
  String get waterGoalToast => 'Wasserziel erreicht. Prost!';

  @override
  String foodLoggedToast(String food, String meal) {
    return '$food zu $meal hinzugefügt';
  }

  @override
  String get greetingMorning => 'Guten Morgen';

  @override
  String get greetingAfternoon => 'Guten Tag';

  @override
  String get greetingEvening => 'Guten Abend';

  @override
  String get searchStartTitle => 'Was ist auf deinem Teller?';

  @override
  String get mealEmptyHint => 'Noch nichts';

  @override
  String get scanHint => 'Barcode im Rahmen ausrichten';

  @override
  String get torchTooltip => 'Taschenlampe';

  @override
  String get waterAddGlass => 'Glas hinzufügen';

  @override
  String get waterRemoveGlass => 'Glas entfernen';

  @override
  String get premiumTag => 'Premium';

  @override
  String get adNotReadyTitle => 'Gerade kein Video';

  @override
  String get adNotReadyPremiumHint =>
      'Mit Premium ist das dauerhaft freigeschaltet, ganz ohne Werbung.';

  @override
  String get shareFailed =>
      'Teilen hat gerade nicht geklappt. Versuche es noch einmal.';

  @override
  String get reminderPermissionDenied =>
      'Benachrichtigungen für PlateSimple sind aus. Aktiviere sie in den Einstellungen, um Erinnerungen zu bekommen.';

  @override
  String get privacyPolicySubtitle => 'Wie PlateSimple mit deinen Daten umgeht';

  @override
  String get foodSearchUnreachable =>
      'Die Lebensmitteldatenbank ist nicht erreichbar. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get unitServing => 'Portion';

  @override
  String get yesterday => 'Gestern';

  @override
  String get undo => 'Rückgängig';

  @override
  String get chooseDay => 'Tag auswählen';

  @override
  String get sameAsYesterday => 'Wie gestern';

  @override
  String get copyToToday => 'Auf heute kopieren';

  @override
  String copiedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge auf heute kopiert.',
      one: '1 Eintrag auf heute kopiert.',
    );
    return '$_temp0';
  }

  @override
  String get productWithoutCalories =>
      'Zu diesem Produkt stehen keine Kalorien in der Datenbank. Übernimm sie von der Packung.';

  @override
  String get recipeWithoutWeight =>
      'Die Zutaten dieses Rezepts haben noch kein Gewicht. Bearbeite zuerst das Rezept.';

  @override
  String get backupCreate => 'Alles sichern';

  @override
  String get backupCreateSub =>
      'Eine Datei mit Tagebuch, Lebensmitteln, Rezepten und Einstellungen';

  @override
  String get backupSubject => 'PlateSimple-Sicherung';

  @override
  String get backupSaveHere => 'Auf diesem Gerät speichern';

  @override
  String get backupSend => 'An andere App senden';

  @override
  String get backupSaved => 'Sicherung gespeichert';

  @override
  String get backupNotSaved =>
      'Speichern der Sicherung hat nicht geklappt. Versuche es noch einmal.';

  @override
  String get backupRestore => 'Sicherung wiederherstellen';

  @override
  String get backupRestoreSub => 'Wähle eine früher gespeicherte Datei';

  @override
  String get restoreTitle => 'Diese Sicherung wiederherstellen?';

  @override
  String restoreMadeOn(String date) {
    return 'Erstellt am $date';
  }

  @override
  String get restoreNote =>
      'Neues kommt dazu. Was schon auf diesem Gerät ist, bleibt, wie es ist.';

  @override
  String get restoreDiary => 'Tagebucheinträge';

  @override
  String get restoreHere => 'Schon auf diesem Gerät';

  @override
  String get restoreSettings => 'Ziele und Einstellungen';

  @override
  String get restoreSettingsSub =>
      'Ersetzt Ziele, Einheiten, Erinnerung und Darstellung';

  @override
  String restoreUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge sind nicht lesbar und werden ausgelassen.',
      one: '1 Eintrag ist nicht lesbar und wird ausgelassen.',
    );
    return '$_temp0';
  }

  @override
  String get restoreAllHere =>
      'Alles aus dieser Sicherung ist schon auf diesem Gerät.';

  @override
  String get restoreButton => 'Wiederherstellen';

  @override
  String get restoreDone => 'Sicherung wiederhergestellt';

  @override
  String get restoreNotABackup =>
      'Diese Datei ist keine Sicherung von PlateSimple.';

  @override
  String get restoreTooNew =>
      'Diese Sicherung stammt aus einer neueren Version von PlateSimple. Aktualisiere zuerst die App.';

  @override
  String get restoreFavourites => 'Favoriten';

  @override
  String get targetWeight => 'Zielgewicht';

  @override
  String get targetWeightSub =>
      'Wähle ein Gewicht, auf das du hinarbeitest, und sieh, wann du es erreichst.';

  @override
  String get targetWeightNeeds =>
      'Für eine sichere Planung braucht es dein Alter, deine Größe und deine Aktivität.';

  @override
  String get targetWeightNow => 'Dein Gewicht jetzt';

  @override
  String get targetWeightPace => 'Veränderung pro Woche';

  @override
  String targetWeightToGo(String weight) {
    return 'Noch $weight';
  }

  @override
  String targetWeightAround(String date) {
    return 'Um den $date';
  }

  @override
  String get targetWeightSteady => 'Gewicht halten';

  @override
  String kcalADay(int kcal) {
    return '$kcal kcal am Tag';
  }

  @override
  String get targetWeightUseGoal => 'Als Tagesziel verwenden';

  @override
  String targetWeightGoalNow(int kcal) {
    return 'Dein Tagesziel liegt zurzeit bei $kcal kcal.';
  }

  @override
  String targetWeightTooLow(String weight) {
    return 'Das liegt unter dem gesunden Gewicht für deine Größe. Wähle $weight oder mehr.';
  }

  @override
  String get targetWeightMinor =>
      'Du bist noch im Wachstum, deshalb plant PlateSimple für dich keine Abnahme. Wenn dir dein Gewicht Sorgen macht, sprich mit einem Arzt.';

  @override
  String get targetWeightLimited =>
      'Weniger zu essen wäre nicht gesund. Deshalb geht es langsamer als gewählt. Mehr Bewegung hilft.';

  @override
  String get targetWeightRemoved => 'Zielgewicht entfernt';

  @override
  String get targetWeightReached => 'Du hast dein Zielgewicht erreicht!';

  @override
  String get targetWeightKeep => 'Gewicht halten';

  @override
  String get targetWeightNew => 'Neues Ziel';

  @override
  String get adaptiveGoal => 'Mitlernendes Ziel';

  @override
  String get adaptiveGoalSub =>
      'Lernt aus deinen Mahlzeiten und deinem Gewicht, was du wirklich verbrauchst, und prüft dein Tagesziel jede Woche.';

  @override
  String adaptiveMeals(int count, int needed) {
    return '$count von $needed Tagen mit allen Mahlzeiten';
  }

  @override
  String adaptiveWeighIns(int count, int needed) {
    return '$count von $needed Mal gewogen';
  }

  @override
  String get adaptiveMeasuring =>
      'Protokolliere alle deine Mahlzeiten und wiege dich ein paar Mal. Nach zwei Wochen weiß PlateSimple, was du wirklich verbrauchst.';

  @override
  String adaptiveBurns(int kcal) {
    return 'Du verbrauchst etwa $kcal kcal am Tag, protokollierten Sport nicht mitgezählt.';
  }

  @override
  String adaptiveChange(String change) {
    return 'Dein Gewicht: $change pro Woche.';
  }

  @override
  String adaptiveNewGoal(int kcal) {
    return 'Neues Tagesziel: $kcal kcal';
  }

  @override
  String get adaptiveUse => 'Ziel übernehmen';

  @override
  String get notNow => 'Nicht jetzt';

  @override
  String get adaptiveFits => 'Dein Tagesziel passt weiterhin.';

  @override
  String adaptiveNextCheck(String date) {
    return 'Nächste Prüfung: $date';
  }

  @override
  String adaptiveDueSub(int kcal) {
    return 'Deine letzten Wochen zeigen: $kcal kcal am Tag passen besser zu dir.';
  }

  @override
  String get nutrientFiber => 'Ballaststoffe';

  @override
  String get nutrientSugar => 'Zucker';

  @override
  String get nutrientSaturatedFat => 'Gesättigte Fettsäuren';

  @override
  String get nutrientSalt => 'Salz';

  @override
  String get nutrientsTitle => 'Ballaststoffe, Zucker und Salz';

  @override
  String get nutrientsSub =>
      'Sieh, wie viel Ballaststoffe, Zucker, gesättigte Fettsäuren und Salz an einem Tag zusammenkommen.';

  @override
  String nutrientAtLeast(String grams) {
    return 'mindestens $grams g';
  }

  @override
  String nutrientAtMost(String grams) {
    return 'höchstens $grams g';
  }

  @override
  String get nutrientUnknown => 'unbekannt';

  @override
  String nutrientsKnown(int known, int total) {
    return 'Angegeben bei $known von $total Lebensmitteln. Die echte Summe kann höher sein.';
  }

  @override
  String get nutrientsNoneKnown =>
      'Die Lebensmittel dieses Tages geben diese Werte nicht an.';

  @override
  String get nutrientsReference =>
      'Die Tagesmengen sind die üblichen für einen durchschnittlichen Erwachsenen.';

  @override
  String get moreFromLabel => 'Mehr vom Etikett';

  @override
  String get moreFromLabelHint =>
      'Optional. Lass leer, was nicht auf dem Etikett steht.';

  @override
  String get sugarAboveCarbs =>
      'Zucker ist Teil der Kohlenhydrate und kann nicht mehr sein.';

  @override
  String get saturatedAboveFat =>
      'Gesättigte Fettsäuren sind Teil des Fetts und können nicht mehr sein.';

  @override
  String get editFoodTitle => 'Lebensmittel bearbeiten';

  @override
  String get deleteFoodTitle => 'Dieses Lebensmittel löschen?';

  @override
  String get deleteFoodBody =>
      'Was du damit eingetragen hast, bleibt in deinem Tagebuch.';

  @override
  String get foodSaved => 'Lebensmittel gespeichert';

  @override
  String barcodeKept(String code) {
    return 'Wenn du $code das nächste Mal scannst, erscheint dieses Lebensmittel.';
  }

  @override
  String get adaptiveMealsMissing =>
      'Dein Tagebuch kommt auf weniger, als ein Körper braucht. Wahrscheinlich fehlen Mahlzeiten. Protokolliere alles, was du isst und trinkst, dann folgt dein echter Wert.';

  @override
  String get mealRemindersTitle => 'Mahlzeiten-Erinnerungen';

  @override
  String get mealRemindersSub =>
      'Nur, wenn die Mahlzeit noch nicht erfasst ist';

  @override
  String get mealRemindersNote =>
      'Steht eine Mahlzeit schon im Tagebuch, bleibt es still. Öffnest du die App zwei Wochen lang nicht, hören die Erinnerungen von selbst auf.';

  @override
  String get mealReminderBreakfast => 'Was gab es zum Frühstück?';

  @override
  String get mealReminderLunch => 'Was gab es zum Mittagessen?';

  @override
  String get mealReminderDinner => 'Was gab es zum Abendessen?';

  @override
  String get mealReminderBody => 'Tippe hier, um es ins Tagebuch einzutragen.';

  @override
  String mealReminderTime(String meal) {
    return '$meal: Uhrzeit';
  }

  @override
  String get fastingTitle => 'Fasten';

  @override
  String get fastingSub =>
      'Ein Timer für die Stunden zwischen Abendessen und nächster Mahlzeit.';

  @override
  String get fastingShow => 'Fasten-Timer anzeigen';

  @override
  String get fastingShowSub => 'Als Karte auf dem Heute-Bildschirm';

  @override
  String get fastingNoteTitle => 'Fasten ist nicht für alle geeignet';

  @override
  String get fastingNote =>
      'Faste nicht, wenn du schwanger bist, stillst oder eine Essstörung hast oder hattest. Bei Diabetes, anderen Erkrankungen oder regelmäßigen Medikamenten frag vorher deinen Arzt oder deine Ärztin. Hör auf, wenn es dir nicht gut geht.';

  @override
  String get fastingTurnOn => 'Einschalten';

  @override
  String get fastingForAdults =>
      'Der Fasten-Timer ist für Menschen ab 18 Jahren.';

  @override
  String get fastingUnderweight =>
      'Dein Gewicht liegt unter dem gesunden Bereich für deine Größe, deshalb bleibt der Fasten-Timer aus.';

  @override
  String get fastingNotify => 'Bescheid geben, wenn mein Ziel erreicht ist';

  @override
  String fastHours(int hours) {
    return '$hours Std.';
  }

  @override
  String fastLength(int hours, int minutes) {
    return '$hours Std. $minutes Min.';
  }

  @override
  String get fastStart => 'Fasten starten';

  @override
  String get fastEnd => 'Fasten beenden';

  @override
  String get fastStartedEarlier => 'Ich habe früher angefangen';

  @override
  String get fastEndedEarlier => 'Ich habe früher gegessen';

  @override
  String get fastStarted => 'Beginn';

  @override
  String fastUntil(String hours, String time) {
    return 'Ziel: $hours, bis $time';
  }

  @override
  String fastReached(String hours) {
    return 'Ziel von $hours erreicht. Iss, wann du magst.';
  }

  @override
  String fastLast(String length) {
    return 'Letztes Mal: $length';
  }

  @override
  String get fastRecent => 'Deine letzten Fastenphasen';

  @override
  String fastSaved(String length) {
    return 'Gespeichert: $length';
  }

  @override
  String get fastTooShort =>
      'Beendet. Unter einer Stunde wird nichts gespeichert.';

  @override
  String fastForgotten(String day) {
    return 'Läuft seit $day. Wann hast du wieder gegessen?';
  }

  @override
  String fastFood(String time) {
    return 'Um $time hast du etwas eingetragen.';
  }

  @override
  String fastEndAt(String time) {
    return 'Um $time beenden';
  }

  @override
  String get fastGoOn => 'Ich faste noch';

  @override
  String get fastNotYet => 'Diese Uhrzeit kommt erst noch.';

  @override
  String get fastOverlap => 'Da lief deine letzte Fastenphase noch.';

  @override
  String fastNotifTitle(String hours) {
    return 'Du hast $hours gefastet';
  }

  @override
  String get fastNotifBody =>
      'Ziel erreicht. Iss, wann du magst, und beende das Fasten in der App.';

  @override
  String get fastDeleted => 'Fastenphase gelöscht';

  @override
  String get sectionBasicFoods => 'Häufige Lebensmittel';

  @override
  String get basicFoodsHint => 'Durchschnittswerte, auch offline';

  @override
  String get reportTitle => 'Bericht';

  @override
  String get reportSub =>
      'Durchschnitte, Mahlzeiten, Wochentage und deine häufigsten Lebensmittel über 30 Tage, 3 Monate oder ein Jahr.';

  @override
  String reportMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Monate',
      one: '1 Monat',
    );
    return '$_temp0';
  }

  @override
  String get reportPerDay => 'Durchschnitt pro Tag';

  @override
  String reportMore(String kcal) {
    return '$kcal kcal mehr als im Zeitraum davor';
  }

  @override
  String reportLess(String kcal) {
    return '$kcal kcal weniger als im Zeitraum davor';
  }

  @override
  String get reportSame => 'Etwa so viel wie im Zeitraum davor';

  @override
  String get reportLoggedDays => 'Tage mit Einträgen';

  @override
  String reportOnGoal(String goal) {
    return 'Tage nahe an deinem Ziel von $goal kcal';
  }

  @override
  String get reportByMeal => 'Nach Mahlzeit';

  @override
  String get reportByWeekday => 'Nach Wochentag';

  @override
  String get reportFoods => 'Am häufigsten erfasst';

  @override
  String get reportNote =>
      'Heute ist noch nicht vorbei und zählt deshalb nicht mit. Tage ohne Einträge bleiben außen vor.';

  @override
  String get reportEmptyTitle => 'Noch zu wenige Tage';

  @override
  String get reportEmptyBody =>
      'Ein Bericht braucht mindestens 3 Tage mit Einträgen im Tagebuch, heute nicht mitgezählt.';

  @override
  String get macSettings => 'Einstellungen';

  @override
  String get macPreviousDay => 'Vorheriger Tag';

  @override
  String get macNextDay => 'Nächster Tag';

  @override
  String get macSearchHint => 'Lebensmittel oder Barcode eingeben';

  @override
  String get macSearchEmpty =>
      'Durchsuche Open Food Facts oder gib einen Barcode ein.\nLebensmittel, die du erfasst, erscheinen hier.';

  @override
  String get macBarcodeTitle => 'Barcode eingeben';

  @override
  String get macBarcodeHint => 'Ziffern unter den Strichen';

  @override
  String get macBarcodeBody =>
      'Tippe die Ziffern unter den Strichen ein und drücke die Eingabetaste. Ein USB-Scanner geht auch.';

  @override
  String get macBarcodeInvalid =>
      'Ein Barcode hat 8, 12, 13 oder 14 Ziffern. Prüfe die Nummer und versuche es noch einmal.';

  @override
  String macBarcodeKept(String code) {
    return 'Wenn du $code das nächste Mal eingibst, erscheint dieses Lebensmittel.';
  }

  @override
  String get macChoose => 'Auswählen';

  @override
  String get macAddAgain => 'Wie beim letzten Mal';

  @override
  String get macBack => 'Zurück';

  @override
  String macMoveTo(String meal) {
    return 'Zu $meal verschieben';
  }

  @override
  String macShowAll(int count) {
    return 'Alle anzeigen ($count)';
  }

  @override
  String get macNoRecipes =>
      'Noch keine Rezepte. Stelle zusammen, was du oft kochst, und erfasse es als ein Lebensmittel.';

  @override
  String get macWelcome =>
      'Schnelles, klares Kalorienzählen.\nDein ganzer Tag in einem Fenster. Kein Ballast.';

  @override
  String get macSubsRenew =>
      'Abos verlängern sich automatisch. Jederzeit im App Store kündbar.';

  @override
  String get macAppearanceSub =>
      'Wie dein Mac, oder wähle selbst hell oder dunkel.';

  @override
  String get macReminderBody => 'Klicke hier, um es ins Tagebuch einzutragen.';

  @override
  String get macRemindersOff =>
      'Mitteilungen für PlateSimple sind aus. Aktiviere sie in den Systemeinstellungen, um Erinnerungen zu bekommen.';

  @override
  String get macOpenSystemSettings => 'Systemeinstellungen öffnen';

  @override
  String get macPremiumEverywhere =>
      'Ein Abo für dein iPhone, iPad und deinen Mac.';

  @override
  String get macManageSubscription => 'Abo verwalten';

  @override
  String get macExportSaved => 'Export gespeichert';

  @override
  String get macExportFailed =>
      'Speichern des Exports hat nicht geklappt. Versuche es noch einmal.';

  @override
  String get macSaveHere => 'Hier speichern';

  @override
  String macTrialDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage kostenlos',
      one: '1 Tag kostenlos',
    );
    return '$_temp0';
  }

  @override
  String get macUnsavedTitle => 'Ohne Speichern schließen?';

  @override
  String get macUnsavedBody => 'Was du hier eingegeben hast, geht verloren.';

  @override
  String get macDontSave => 'Nicht speichern';
}
