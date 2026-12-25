// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'PlateSimple';

  @override
  String get cancel => 'Annulla';

  @override
  String get save => 'Salva';

  @override
  String get delete => 'Elimina';

  @override
  String get update => 'Aggiorna';

  @override
  String get reset => 'Reimposta';

  @override
  String get remove => 'Rimuovi';

  @override
  String get edit => 'Modifica';

  @override
  String get add => 'Aggiungi';

  @override
  String get logAction => 'Registra';

  @override
  String get getStarted => 'Inizia';

  @override
  String get continueLabel => 'Continua';

  @override
  String get letsGo => 'Iniziamo!';

  @override
  String get skipForNow => 'Salta per ora';

  @override
  String get openSettings => 'Apri Impostazioni';

  @override
  String get tryAgain => 'Riprova';

  @override
  String get navToday => 'Oggi';

  @override
  String get navHistory => 'Cronologia';

  @override
  String get navGoals => 'Obiettivi';

  @override
  String get macroCalories => 'Calorie';

  @override
  String get macroProtein => 'Proteine';

  @override
  String get macroCarbs => 'Carb.';

  @override
  String get macroFat => 'Grassi';

  @override
  String get fieldCalories => 'Calorie';

  @override
  String get fieldProtein => 'Proteine';

  @override
  String get fieldCarbohydrates => 'Carboidrati';

  @override
  String get fieldFat => 'Grassi';

  @override
  String get fieldDailyCalories => 'Calorie giornaliere';

  @override
  String get fieldProteinPct => 'Proteine %';

  @override
  String get fieldCarbsPct => 'Carboidrati %';

  @override
  String get fieldFatPct => 'Grassi %';

  @override
  String get calculatedCalories => 'Calorie calcolate';

  @override
  String get goalModeManual => 'Manuale';

  @override
  String get goalModePercent => '% → Macro';

  @override
  String get goalModeMacros => 'Macro → kcal';

  @override
  String get goalModeManualDesc =>
      'Inserisci direttamente calorie e grammi dei macro.';

  @override
  String get goalModePercentDesc =>
      'Inserisci le calorie totali e la suddivisione in % — i grammi sono calcolati in tempo reale.';

  @override
  String get goalModeMacrosDesc =>
      'Inserisci i grammi dei macro — le calorie totali sono calcolate in tempo reale.';

  @override
  String get pctTotalOk => 'Le percentuali fanno 100% ✓';

  @override
  String pctTotalOff(int sum) {
    return 'Le percentuali fanno $sum% (devono fare 100%)';
  }

  @override
  String pctHintProtein(int grams) {
    return '  → $grams g di proteine';
  }

  @override
  String pctHintCarbs(int grams) {
    return '  → $grams g di carboidrati';
  }

  @override
  String pctHintFat(int grams) {
    return '  → $grams g di grassi';
  }

  @override
  String get welcomeTitle => 'Benvenuto su PlateSimple';

  @override
  String get welcomeSubtitle =>
      'Conteggio calorie veloce e pulito.\nScansione codici a barre gratis. Senza fronzoli.';

  @override
  String get onbSetGoalsTitle => 'Imposta i tuoi obiettivi giornalieri';

  @override
  String get onbSetGoalsSubtitle =>
      'Puoi modificarli in qualsiasi momento in Obiettivi.';

  @override
  String get onbStayOnTrackTitle => 'Resta in carreggiata';

  @override
  String get onbStayOnTrackBody =>
      'Consenti le notifiche così possiamo ricordarti di registrare i pasti e mantenere viva la tua serie.';

  @override
  String get goalsDailyTargets => 'Obiettivi nutrizionali giornalieri';

  @override
  String get goalsChooseHow => 'Scegli come impostare i tuoi obiettivi.';

  @override
  String get goalsCalcTdee => 'Calcola con TDEE / BMI';

  @override
  String get goalsSaveBtn => 'Salva obiettivi';

  @override
  String get goalsSavedSnack => 'Obiettivi salvati!';

  @override
  String get waterTrackingTitle => 'Monitoraggio acqua';

  @override
  String get waterTrackingSubtitle =>
      'Monitora la tua assunzione giornaliera di acqua nella schermata Home.';

  @override
  String get waterShowTracker => 'Mostra monitoraggio acqua';

  @override
  String get waterShowTrackerSub =>
      'Mostra la scheda dell\'acqua nella schermata Oggi';

  @override
  String get waterDailyGoal => 'Obiettivo giornaliero';

  @override
  String get waterGlassesUnit => 'bicchieri';

  @override
  String get water => 'Acqua';

  @override
  String waterCount(int glasses, int goal) {
    return '$glasses / $goal bicchieri';
  }

  @override
  String get resetWaterTitle => 'Reimpostare l\'acqua?';

  @override
  String get resetWaterBody =>
      'Riportare a 0 il conteggio dell\'acqua di oggi?';

  @override
  String get reminderTitle => 'Promemoria giornaliero';

  @override
  String get reminderSubtitle =>
      'Ricevi un promemoria giornaliero per registrare i pasti.';

  @override
  String get reminderEnable => 'Attiva promemoria';

  @override
  String get reminderEnableSub => 'Invia una notifica giornaliera';

  @override
  String get reminderTimeLabel => 'Ora del promemoria';

  @override
  String get feedbackTitle => 'Feedback';

  @override
  String get feedbackBody =>
      'Sono uno sviluppatore indipendente e il tuo feedback aiuta a migliorare PlateSimple. Meno di un minuto!';

  @override
  String get feedbackShare => 'Condividi feedback';

  @override
  String get rateApp => 'Valuta PlateSimple';

  @override
  String get rateAppSub => 'Una recensione aiuta altri a trovare PlateSimple';

  @override
  String get dataExportTitle => 'Backup ed esportazione';

  @override
  String get dataExportSubtitle =>
      'I tuoi dati restano su questo dispositivo. Conservane una copia in un posto sicuro.';

  @override
  String get exportCsv => 'Esporta come CSV';

  @override
  String get exportCsvSub => 'Compatibile con i fogli di calcolo';

  @override
  String get aboutTitle => 'Informazioni su PlateSimple';

  @override
  String get moreFromZiba => 'Altre app di ZiBa';

  @override
  String appVersion(String version) {
    return 'Versione $version';
  }

  @override
  String get foodDataCredit =>
      'Dati sugli alimenti di Open Food Facts (openfoodfacts.org): un database aperto, creato da tutti.';

  @override
  String get premiumBannerUpgradeTitle => 'Passa a Premium';

  @override
  String get premiumBannerMemberTitle => 'Sei un membro Premium';

  @override
  String get premiumBannerUpgradeSub =>
      'Analisi settimanali · Andamento del peso · Sincronizzazione Salute · Niente pubblicità';

  @override
  String get premiumBannerMemberSub =>
      'Analisi settimanali · Andamento del peso · Sincronizzazione Salute · Niente pubblicità';

  @override
  String get tdeeTitle => 'Calcolatore TDEE';

  @override
  String get tdeeSubtitle =>
      'Inserisci i tuoi dati per calcolare il dispendio energetico giornaliero totale e impostare automaticamente il tuo obiettivo calorico.';

  @override
  String get sexMale => 'Uomo';

  @override
  String get sexFemale => 'Donna';

  @override
  String get fieldAge => 'Età';

  @override
  String get fieldHeight => 'Altezza';

  @override
  String get fieldWeight => 'Peso';

  @override
  String get unitYears => 'anni';

  @override
  String get activityLevelLabel => 'Livello di attività';

  @override
  String get goalLabel => 'Obiettivo';

  @override
  String get calculate => 'Calcola';

  @override
  String get tdeeInvalid => 'Inserisci valori validi in tutti i campi.';

  @override
  String get yourResults => 'I tuoi risultati';

  @override
  String get bmrLabel => 'Metabolismo basale (BMR)';

  @override
  String get tdeeMaintenance => 'TDEE (mantenimento)';

  @override
  String get tdeeNoteUnderweight =>
      'Il tuo peso è già piuttosto basso, quindi questo obiettivo lo mantiene stabile invece di ridurlo.';

  @override
  String get tdeeNoteMinor =>
      'Stai ancora crescendo, quindi questo obiettivo copre il tuo fabbisogno invece di tagliare le calorie.';

  @override
  String get bmiLabel => 'BMI';

  @override
  String get suggestedGoals => 'Obiettivi suggeriti';

  @override
  String get applyGoals => 'Applica questi obiettivi';

  @override
  String get tdeeAppliedSnack => 'Obiettivi aggiornati dal calcolatore TDEE!';

  @override
  String get activitySedentary => 'Sedentario (poco o nessun esercizio)';

  @override
  String get activityLight => 'Leggermente attivo (1–3 giorni/settimana)';

  @override
  String get activityModerate => 'Moderatamente attivo (3–5 giorni/settimana)';

  @override
  String get activityVery => 'Molto attivo (6–7 giorni/settimana)';

  @override
  String get activityExtra =>
      'Estremamente attivo (lavoro fisico + allenamento)';

  @override
  String get goalLose => 'Perdere peso';

  @override
  String get goalMaintain => 'Mantenere il peso';

  @override
  String get goalGain => 'Aumentare di peso';

  @override
  String get bmiUnderweight => 'Sottopeso';

  @override
  String get bmiNormal => 'Peso normale';

  @override
  String get bmiOverweight => 'Sovrappeso';

  @override
  String get bmiObese => 'Obesità';

  @override
  String get todayShareTooltip => 'Condividi la tua giornata';

  @override
  String get todayCopyTooltip => 'Copia i pasti di ieri';

  @override
  String get logFood => 'Registra alimento';

  @override
  String get emptyTodayTitle => 'Ancora niente registrato oggi';

  @override
  String get emptyTodayBody =>
      'Registra il tuo primo pasto per iniziare a monitorare calorie e macro.';

  @override
  String get copyYesterdayTitle => 'Copiare ieri?';

  @override
  String copyYesterdayBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copiare $count elementi da ieri a oggi?',
      one: 'Copiare 1 elemento da ieri a oggi?',
    );
    return '$_temp0';
  }

  @override
  String get copyYesterdayNone => 'Ieri non è stato registrato nulla.';

  @override
  String get copyAction => 'Copia';

  @override
  String copiedSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copiati $count elementi da ieri.',
      one: 'Copiato 1 elemento da ieri.',
    );
    return '$_temp0';
  }

  @override
  String get kcalEaten => 'kcal assunte';

  @override
  String get netKcal => 'kcal nette';

  @override
  String kcalLeft(int n) {
    return '$n rimaste';
  }

  @override
  String kcalOver(int n) {
    return '$n in più';
  }

  @override
  String kcalBurnedLine(int n) {
    return '−$n bruciate';
  }

  @override
  String get bodyWeight => 'Peso corporeo';

  @override
  String get notLoggedToday => 'Non registrato oggi';

  @override
  String get logWeight => 'Registra peso';

  @override
  String get weightInvalid => 'Inserisci un peso valido.';

  @override
  String weightSubtitleToday(String kg) {
    return '$kg  ·  registrato oggi';
  }

  @override
  String weightSubtitleDate(String kg, String date) {
    return '$kg  ·  registrato il $date';
  }

  @override
  String get healthSync => 'Sincronizzazione Salute';

  @override
  String get healthConnectApple =>
      'Collega Apple Salute per importare le calorie bruciate e sincronizzare la tua nutrizione.';

  @override
  String get healthConnectGoogle =>
      'Collega Google Health Connect per importare le calorie bruciate e sincronizzare la tua nutrizione.';

  @override
  String get connectHealth => 'Collega Salute';

  @override
  String get healthDeniedIos =>
      'Apri Impostazioni → Privacy e sicurezza → Salute → PlateSimple per concedere l\'accesso.';

  @override
  String get healthDeniedAndroid =>
      'Apri Health Connect e concedi i permessi a PlateSimple.';

  @override
  String get statSteps => 'Passi';

  @override
  String get statBurned => 'Bruciate';

  @override
  String get syncNutrition => 'Sincronizza nutrizione con Salute';

  @override
  String get healthSynced => 'Nutrizione sincronizzata con Salute!';

  @override
  String get healthWriteFailed => 'Impossibile scrivere su Salute.';

  @override
  String get healthNotGranted =>
      'Accesso a Salute non concesso. Controlla i permessi.';

  @override
  String get activity => 'Attività';

  @override
  String get noActivityToday => 'Nessuna attività registrata oggi.';

  @override
  String get addActivity => 'Aggiungi attività';

  @override
  String get logActivityTitle => 'Registra attività';

  @override
  String get presets => 'Preimpostazioni';

  @override
  String get manual => 'Manuale';

  @override
  String get activityNameLabel => 'Nome dell\'attività';

  @override
  String get activityNameHint => 'es. Calcio, Ballo…';

  @override
  String get caloriesBurnedLabel => 'Calorie bruciate';

  @override
  String get durationLabel => 'Durata';

  @override
  String estimatedBurned(int n) {
    return 'Stima: ~$n kcal bruciate';
  }

  @override
  String get enterValidDuration => 'Inserisci una durata valida.';

  @override
  String get enterCaloriesBurned => 'Inserisci le calorie bruciate.';

  @override
  String get selectActivityFirst => 'Seleziona prima un\'attività.';

  @override
  String get customActivity => 'Attività personalizzata';

  @override
  String get actWalking => 'Camminata';

  @override
  String get actRunning => 'Corsa';

  @override
  String get actCycling => 'Ciclismo';

  @override
  String get actSwimming => 'Nuoto';

  @override
  String get actWeightTraining => 'Pesi';

  @override
  String get actYoga => 'Yoga';

  @override
  String get actHIIT => 'HIIT';

  @override
  String get actHiking => 'Escursionismo';

  @override
  String get mealBreakfast => 'Colazione';

  @override
  String get mealLunch => 'Pranzo';

  @override
  String get mealDinner => 'Cena';

  @override
  String get mealSnack => 'Spuntino';

  @override
  String get deleteEntryTitle => 'Eliminare la voce?';

  @override
  String deleteEntryBody(String name, String meal) {
    return 'Rimuovere \"$name\" da $meal?';
  }

  @override
  String get tapToEdit => 'tocca per modificare';

  @override
  String get servingSizeLabel => 'Dimensione porzione';

  @override
  String get addFoodTitle => 'Aggiungi alimento';

  @override
  String get pickIngredientTitle => 'Scegli ingrediente';

  @override
  String get tabSearch => 'Cerca';

  @override
  String get tabRecentFav => 'Recenti e preferiti';

  @override
  String get tabRecipes => 'Ricette';

  @override
  String get tabMyFoods => 'I miei alimenti';

  @override
  String get searchHint => 'Cerca alimenti…';

  @override
  String get scanTooltip => 'Scansiona codice a barre';

  @override
  String get createCustomFood => 'Crea alimento personalizzato';

  @override
  String get sectionFavourites => 'Preferiti ⭐';

  @override
  String get sectionRecent => 'Recenti';

  @override
  String get noFoodsYet => 'Ancora nessun alimento.';

  @override
  String get unlockScannerTitle => 'Sblocca lo scanner di codici a barre';

  @override
  String get unlockScannerBody =>
      'Guarda un breve annuncio per sbloccare lo scanner di codici a barre per il resto della giornata.';

  @override
  String get watchAd => 'Guarda l\'annuncio';

  @override
  String get adUnavailable =>
      'Annuncio non disponibile ora. Riprova tra un momento.';

  @override
  String get productNotFound => 'Prodotto non trovato nel database.';

  @override
  String get createNewRecipe => 'Crea nuova ricetta';

  @override
  String get noRecipesYet =>
      'Ancora nessuna ricetta.\nTocca \"Crea nuova ricetta\" per iniziare.';

  @override
  String recipePerServing(int kcal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count porzioni',
      one: '1 porzione',
    );
    return '$kcal kcal/porzione  ·  $_temp0';
  }

  @override
  String recipeKcalPerServing(int kcal) {
    return '$kcal kcal per porzione';
  }

  @override
  String get servingsToLog => 'Porzioni da registrare';

  @override
  String get createRecipeTitle => 'Crea ricetta';

  @override
  String get editRecipeTitle => 'Modifica ricetta';

  @override
  String get recipeNameLabel => 'Nome della ricetta';

  @override
  String get recipeNameRequired => 'Il nome della ricetta è obbligatorio.';

  @override
  String get recipeDescLabel => 'Descrizione (facoltativa)';

  @override
  String get servingsLabel => 'Porzioni';

  @override
  String get ingredients => 'Ingredienti';

  @override
  String get addAtLeastOne => 'Aggiungi almeno un ingrediente.';

  @override
  String get noIngredientsYet => 'Ancora nessun ingrediente.';

  @override
  String get nutritionSummary => 'Riepilogo nutrizionale';

  @override
  String get total => 'Totale';

  @override
  String get perServing => 'Per porzione';

  @override
  String perServingCount(int count) {
    return 'Per porzione ($count porzioni)';
  }

  @override
  String get createCustomFoodTitle => 'Crea alimento personalizzato';

  @override
  String get foodDetailsSection => 'Dettagli dell\'alimento';

  @override
  String get valuesPer100 => 'I valori sono per 100 g / 100 ml.';

  @override
  String get foodNameLabel => 'Nome dell\'alimento';

  @override
  String get brandOptional => 'Marca (facoltativa)';

  @override
  String get nutritionPer100 => 'Valori nutrizionali per 100 g';

  @override
  String get fieldRequired => 'Obbligatorio';

  @override
  String get enterValidNumber => 'Inserisci un numero valido';

  @override
  String get saveAndLog => 'Salva e registra porzione';

  @override
  String get removeFavourite => 'Rimuovi dai preferiti';

  @override
  String get addToFavourites => 'Aggiungi ai preferiti';

  @override
  String get servingSizeG => 'Dimensione porzione (g)';

  @override
  String get unitGram => 'Grammo';

  @override
  String get unitTablespoon => 'Cucchiaio';

  @override
  String get unitTeaspoon => 'Cucchiaino';

  @override
  String get unitCup => 'Tazza';

  @override
  String get unitPiece => 'Pezzo';

  @override
  String approxGrams(int grams) {
    return '≈ $grams g';
  }

  @override
  String get addToLabel => 'Aggiungi a';

  @override
  String addToMeal(String meal) {
    return 'Aggiungi a $meal';
  }

  @override
  String get scanBarcodeTitle => 'Scansiona codice a barre';

  @override
  String get historyTitle => 'Cronologia';

  @override
  String get noLoggedDays => 'Ancora nessun giorno registrato.';

  @override
  String get noEntriesThatDay => 'Nessun alimento registrato in questo giorno.';

  @override
  String get today => 'Oggi';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get weeklyInsights => 'Analisi settimanali';

  @override
  String get premiumFeature => 'Funzione Premium';

  @override
  String get upgradeToPremium => 'Passa a Premium';

  @override
  String get sevenDayAverage => 'Media di 7 giorni';

  @override
  String kcalAvg(int n) {
    return '$n kcal in media';
  }

  @override
  String get kcalAvgEmpty => '— kcal in media';

  @override
  String get weightTrend => 'Andamento del peso';

  @override
  String get prevMonth => 'Mese precedente';

  @override
  String get nextMonth => 'Mese successivo';

  @override
  String get shareDayTitle => 'Condividi la tua giornata';

  @override
  String dayStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get goalHit => 'Obiettivo raggiunto!';

  @override
  String ofGoal(int n) {
    return 'obiettivo: $n';
  }

  @override
  String get trackedWith => 'monitorato con PlateSimple';

  @override
  String get preparing => 'Preparazione…';

  @override
  String get share => 'Condividi';

  @override
  String shareText(String url) {
    return 'La mia nutrizione oggi — monitorata con PlateSimple 🥗\n$url';
  }

  @override
  String get premiumTitle => 'PlateSimple Premium';

  @override
  String get premiumSubtitle =>
      'Analisi settimanali · Andamento del peso · Sincronizzazione Salute · Niente pubblicità';

  @override
  String get featInsightsTitle => 'Analisi settimanali (7 giorni)';

  @override
  String get featInsightsSub =>
      'Vedi il grafico delle calorie e la media di 7 giorni in un colpo d\'occhio.';

  @override
  String get featAdFreeTitle => 'Senza pubblicità';

  @override
  String get featAdFreeSub => 'Nessun annuncio interstitial o con premio. Mai.';

  @override
  String get featSupportTitle => 'Sostieni uno sviluppatore indipendente';

  @override
  String get featSupportSub =>
      'PlateSimple è creato e mantenuto da una sola persona. Il tuo abbonamento lo mantiene attivo.';

  @override
  String get loadPricingError =>
      'Impossibile caricare i prezzi.\nControlla la connessione e riprova.';

  @override
  String get choosePlan => 'Scegli un piano';

  @override
  String get alreadyPremium => 'Sei già Premium ✓';

  @override
  String get subscribe => 'Abbonati';

  @override
  String get restorePurchases => 'Ripristina acquisti';

  @override
  String get privacyPolicy => 'Informativa sulla privacy';

  @override
  String get termsOfUse => 'Termini d\'uso';

  @override
  String get subsRenew =>
      'Gli abbonamenti si rinnovano automaticamente. Annulla quando vuoi nelle impostazioni del dispositivo.';

  @override
  String get premiumRestored => 'Premium ripristinato con successo!';

  @override
  String get noSubFound => 'Nessun abbonamento attivo trovato.';

  @override
  String get paymentPending =>
      'Pagamento in sospeso. Premium si sbloccherà automaticamente appena il pagamento sarà completato.';

  @override
  String get planYearly => 'Annuale';

  @override
  String get planMonthly => 'Mensile';

  @override
  String get bestValue => 'MIGLIOR OFFERTA';

  @override
  String get billedYearly => 'Addebitato una volta all\'anno';

  @override
  String get billedMonthly => 'Addebitato mensilmente';

  @override
  String get freeTrial => 'Prova gratuita';

  @override
  String get legendUnder => 'Sotto';

  @override
  String get legendOnTarget => 'In obiettivo';

  @override
  String get legendOver => 'Sopra';

  @override
  String get notifTitle => 'È ora di registrare i pasti 🥗';

  @override
  String get notifBody =>
      'Mantieni la tua serie — registra cosa hai mangiato oggi!';

  @override
  String get notifChannelName => 'Promemoria giornalieri';

  @override
  String get notifChannelDesc => 'Ti ricorda di registrare i pasti ogni giorno';

  @override
  String get servingOne => '1 porzione';

  @override
  String servingMany(String count) {
    return '$count porzioni';
  }

  @override
  String get gramsPerServingLabel => 'Dimensione porzione (g)';

  @override
  String get gramsPerServingHint =>
      'Facoltativo. Mostra le quantità anche come porzioni, es. 100 g (2 porzioni).';

  @override
  String get unlockWithAdToday => 'Guarda un annuncio per vederlo oggi';

  @override
  String get unlockedForToday => 'Sbloccato per oggi';

  @override
  String get unlockAdUnavailable =>
      'Nessun video disponibile al momento. Riprova tra poco.';

  @override
  String get retry => 'Riprova';

  @override
  String get sectionYourFoods => 'I tuoi alimenti';

  @override
  String get sectionOpenFoodFacts => 'Open Food Facts';

  @override
  String get searchCachedLabel => 'Risultati salvati';

  @override
  String get searchOfflineCached => 'Offline · risultati salvati';

  @override
  String get searchTypeMore => 'Ricerca su Open Food Facts mentre scrivi…';

  @override
  String get searchEmptyPrompt =>
      'Cerca su Open Food Facts o scansiona un codice a barre.\nGli alimenti che registri compariranno qui.';

  @override
  String noMatchFor(String query) {
    return 'Nessun risultato per \"$query\"';
  }

  @override
  String get noMatchHint =>
      'Aggiungilo tu: bastano pochi secondi e potrai riutilizzarlo.';

  @override
  String get addAsCustomFood => 'Aggiungi come alimento personalizzato';

  @override
  String get quickAddCalories => 'Aggiungi calorie al volo';

  @override
  String get quickAddTitle => 'Aggiunta rapida';

  @override
  String get quickAddNameLabel => 'Nome (facoltativo)';

  @override
  String get optionalMacros => 'Macro (facoltativi)';

  @override
  String get weightUnitTitle => 'Unità di peso';

  @override
  String get weightUnitSub =>
      'Per la registrazione e il grafico dell\'andamento.';

  @override
  String get goalsWeightSubtitle =>
      'Registra il peso qui o da Oggi. Il grafico dell\'andamento è in Cronologia.';

  @override
  String weightTrendDays(int n) {
    return '$n giorni';
  }

  @override
  String weightTrendChange(String delta, int days) {
    return '$delta in $days giorni';
  }

  @override
  String get weightTrendNoChange =>
      'Registra di nuovo il peso tra qualche giorno per vedere la variazione.';

  @override
  String get weightTrendNeedMore =>
      'Registra il peso ancora un paio di volte e l\'andamento apparirà qui.';

  @override
  String get weightTrendTeaserSub =>
      'Grafico a 30 e 90 giorni con una media a 7 giorni che attenua le oscillazioni quotidiane.';

  @override
  String get weightTrendLoggedLegend => 'Registrato';

  @override
  String get weightTrendAverageLegend => 'Media 7 giorni';

  @override
  String get healthSyncSettingApple => 'Sincronizza con Apple Salute';

  @override
  String get healthSyncSettingGoogle => 'Sincronizza con Health Connect';

  @override
  String get healthSyncSettingSubtitle =>
      'Tieni la tua app salute allineata a ciò che registri qui.';

  @override
  String get healthSyncExplainApple =>
      'Se attivo, PlateSimple scrive in Apple Salute le calorie, i macro e il peso che registri, e da lì legge passi, calorie attive e peso. Decidi tu esattamente cosa consentire nella richiesta di Salute. Nulla viene inviato altrove.';

  @override
  String get healthSyncExplainGoogle =>
      'Se attivo, PlateSimple scrive in Health Connect le calorie, i macro e il peso che registri, e da lì legge calorie attive e peso. Decidi tu esattamente cosa consentire nella richiesta di Health Connect. Nulla viene inviato altrove.';

  @override
  String get healthSyncPremiumOnly =>
      'La sincronizzazione Salute fa parte di Premium.';

  @override
  String get healthSyncTeaserSub =>
      'Invia ciò che registri ad Apple Salute o Health Connect e riporta indietro passi e peso.';

  @override
  String get statWeight => 'Peso';

  @override
  String get healthWeightImported => 'Peso da Salute aggiunto al tuo diario.';

  @override
  String healthAddWeightToLog(String weight) {
    return 'Aggiungi $weight al diario';
  }

  @override
  String get featWeightTrendTitle => 'Andamento del peso';

  @override
  String get featWeightTrendSub =>
      'Grafico a 30 e 90 giorni con media a 7 giorni e la tua variazione nel periodo.';

  @override
  String get featHealthSyncTitle => 'Sincronizzazione Salute';

  @override
  String get featHealthSyncSub =>
      'Calorie e peso registrati vanno in Apple Salute o Health Connect; passi e peso tornano indietro.';

  @override
  String get privacyOptions => 'Opzioni sulla privacy';

  @override
  String get privacyOptionsSubtitle =>
      'Modifica il consenso per gli annunci personalizzati';

  @override
  String get appearanceTitle => 'Aspetto';

  @override
  String get appearanceSubtitle => 'Come il telefono, oppure scegli tu.';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get goalReachedToast =>
      'Oggi hai centrato l\'obiettivo. Ottimo lavoro!';

  @override
  String get waterGoalToast => 'Obiettivo acqua raggiunto. Salute!';

  @override
  String foodLoggedToast(String food, String meal) {
    return '$food aggiunto a $meal';
  }

  @override
  String get greetingMorning => 'Buongiorno';

  @override
  String get greetingAfternoon => 'Buon pomeriggio';

  @override
  String get greetingEvening => 'Buonasera';

  @override
  String get searchStartTitle => 'Cosa c\'è nel tuo piatto?';

  @override
  String get mealEmptyHint => 'Ancora niente';

  @override
  String get scanHint => 'Inquadra il codice a barre nella cornice';

  @override
  String get torchTooltip => 'Torcia';

  @override
  String get waterAddGlass => 'Aggiungi un bicchiere';

  @override
  String get waterRemoveGlass => 'Togli un bicchiere';

  @override
  String get premiumTag => 'Premium';

  @override
  String get adNotReadyTitle => 'Nessun video al momento';

  @override
  String get adNotReadyPremiumHint =>
      'Con Premium è sbloccato per sempre, senza pubblicità.';

  @override
  String get shareFailed => 'Condivisione non riuscita. Riprova.';

  @override
  String get reminderPermissionDenied =>
      'Le notifiche di PlateSimple sono disattivate. Attivale nelle Impostazioni per ricevere i promemoria.';

  @override
  String get privacyPolicySubtitle => 'Come PlateSimple tratta i tuoi dati';

  @override
  String get foodSearchUnreachable =>
      'Impossibile raggiungere il database degli alimenti. Controlla la connessione e riprova.';

  @override
  String get unitServing => 'Porzione';

  @override
  String get yesterday => 'Ieri';

  @override
  String get undo => 'Annulla';

  @override
  String get chooseDay => 'Scegli un giorno';

  @override
  String get sameAsYesterday => 'Come ieri';

  @override
  String get copyToToday => 'Copia a oggi';

  @override
  String copiedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi copiati a oggi.',
      one: '1 elemento copiato a oggi.',
    );
    return '$_temp0';
  }

  @override
  String get productWithoutCalories =>
      'Questo prodotto non ha calorie nel database. Copiale dalla confezione.';

  @override
  String get recipeWithoutWeight =>
      'Gli ingredienti di questa ricetta non hanno ancora un peso. Modifica prima la ricetta.';

  @override
  String get backupCreate => 'Esegui il backup di tutto';

  @override
  String get backupCreateSub =>
      'Un file con diario, alimenti, ricette e impostazioni';

  @override
  String get backupSubject => 'Backup di PlateSimple';

  @override
  String get backupSaveHere => 'Salva su questo dispositivo';

  @override
  String get backupSend => 'Invia a un\'altra app';

  @override
  String get backupSaved => 'Backup salvato';

  @override
  String get backupNotSaved => 'Salvataggio del backup non riuscito. Riprova.';

  @override
  String get backupRestore => 'Ripristina un backup';

  @override
  String get backupRestoreSub => 'Scegli un file salvato in precedenza';

  @override
  String get restoreTitle => 'Ripristinare questo backup?';

  @override
  String restoreMadeOn(String date) {
    return 'Creato il $date';
  }

  @override
  String get restoreNote =>
      'Le voci nuove vengono aggiunte. Quelle già presenti su questo dispositivo restano come sono.';

  @override
  String get restoreDiary => 'Voci del diario';

  @override
  String get restoreHere => 'Già su questo dispositivo';

  @override
  String get restoreSettings => 'Obiettivi e impostazioni';

  @override
  String get restoreSettingsSub =>
      'Sostituisce obiettivi, unità, promemoria e aspetto';

  @override
  String restoreUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voci non sono leggibili e vengono saltate.',
      one: '1 voce non è leggibile e viene saltata.',
    );
    return '$_temp0';
  }

  @override
  String get restoreAllHere =>
      'Tutto il contenuto di questo backup è già su questo dispositivo.';

  @override
  String get restoreButton => 'Ripristina';

  @override
  String get restoreDone => 'Backup ripristinato';

  @override
  String get restoreNotABackup => 'Questo file non è un backup di PlateSimple.';

  @override
  String get restoreTooNew =>
      'Questo backup è stato creato con una versione più recente di PlateSimple. Aggiorna prima l\'app.';

  @override
  String get restoreFavourites => 'Preferiti';

  @override
  String get targetWeight => 'Peso obiettivo';

  @override
  String get targetWeightSub =>
      'Scegli il peso da raggiungere e scopri quando ci arriverai.';

  @override
  String get targetWeightNeeds =>
      'Per pianificarlo in sicurezza servono età, altezza e livello di attività.';

  @override
  String get targetWeightNow => 'Il tuo peso attuale';

  @override
  String get targetWeightPace => 'Variazione a settimana';

  @override
  String targetWeightToGo(String weight) {
    return 'Ancora $weight';
  }

  @override
  String targetWeightAround(String date) {
    return 'Data prevista: $date';
  }

  @override
  String get targetWeightSteady => 'Mantenimento del peso';

  @override
  String kcalADay(int kcal) {
    return '$kcal kcal al giorno';
  }

  @override
  String get targetWeightUseGoal => 'Usa come obiettivo giornaliero';

  @override
  String targetWeightGoalNow(int kcal) {
    return 'Il tuo obiettivo giornaliero ora è di $kcal kcal.';
  }

  @override
  String targetWeightTooLow(String weight) {
    return 'È sotto il peso sano per la tua altezza. Scegli $weight o più.';
  }

  @override
  String get targetWeightMinor =>
      'Stai ancora crescendo, quindi PlateSimple non pianifica una perdita di peso per te. Se il tuo peso ti preoccupa, parlane con un medico.';

  @override
  String get targetWeightLimited =>
      'Mangiare meno di così non è sano, quindi andrà più piano del ritmo scelto. Muoverti di più aiuta.';

  @override
  String get targetWeightRemoved => 'Peso obiettivo rimosso';

  @override
  String get targetWeightReached => 'Hai raggiunto il tuo peso obiettivo!';

  @override
  String get targetWeightKeep => 'Mantieni questo peso';

  @override
  String get targetWeightNew => 'Nuovo obiettivo';

  @override
  String get adaptiveGoal => 'Obiettivo adattivo';

  @override
  String get adaptiveGoalSub =>
      'Impara da pasti e pesate quanto consumi davvero e controlla il tuo obiettivo giornaliero ogni settimana.';

  @override
  String adaptiveMeals(int count, int needed) {
    return '$count giorni su $needed con tutti i pasti';
  }

  @override
  String adaptiveWeighIns(int count, int needed) {
    return '$count pesate su $needed';
  }

  @override
  String get adaptiveMeasuring =>
      'Registra tutti i pasti e pesati qualche volta. Dopo due settimane PlateSimple saprà quanto consumi davvero.';

  @override
  String adaptiveBurns(int kcal) {
    return 'Consumi circa $kcal kcal al giorno, senza contare l\'esercizio registrato.';
  }

  @override
  String adaptiveChange(String change) {
    return 'Il tuo peso: $change a settimana.';
  }

  @override
  String adaptiveNewGoal(int kcal) {
    return 'Nuovo obiettivo giornaliero: $kcal kcal';
  }

  @override
  String get adaptiveUse => 'Usa questo obiettivo';

  @override
  String get notNow => 'Non ora';

  @override
  String get adaptiveFits => 'Il tuo obiettivo giornaliero va ancora bene.';

  @override
  String adaptiveNextCheck(String date) {
    return 'Prossimo controllo: $date';
  }

  @override
  String adaptiveDueSub(int kcal) {
    return 'Le ultime settimane mostrano che $kcal kcal al giorno ti si addicono di più.';
  }

  @override
  String get nutrientFiber => 'Fibre';

  @override
  String get nutrientSugar => 'Zuccheri';

  @override
  String get nutrientSaturatedFat => 'Grassi saturi';

  @override
  String get nutrientSalt => 'Sale';

  @override
  String get nutrientsTitle => 'Fibre, zuccheri e sale';

  @override
  String get nutrientsSub =>
      'Scopri quante fibre, zuccheri, grassi saturi e sale sommi in un giorno.';

  @override
  String nutrientAtLeast(String grams) {
    return 'almeno $grams g';
  }

  @override
  String nutrientAtMost(String grams) {
    return 'al massimo $grams g';
  }

  @override
  String get nutrientUnknown => 'non indicato';

  @override
  String nutrientsKnown(int known, int total) {
    return 'Indicato per $known su $total alimenti. Il totale reale può essere più alto.';
  }

  @override
  String get nutrientsNoneKnown =>
      'Gli alimenti di questo giorno non riportano questi valori.';

  @override
  String get nutrientsReference =>
      'Le quantità giornaliere sono quelle usuali per un adulto medio.';

  @override
  String get moreFromLabel => 'Altri valori dell\'etichetta';

  @override
  String get moreFromLabelHint =>
      'Facoltativo. Lascia vuoto ciò che l\'etichetta non riporta.';

  @override
  String get sugarAboveCarbs =>
      'Gli zuccheri fanno parte dei carboidrati e non possono superarli.';

  @override
  String get saturatedAboveFat =>
      'I grassi saturi fanno parte dei grassi e non possono superarli.';

  @override
  String get editFoodTitle => 'Modifica alimento';

  @override
  String get deleteFoodTitle => 'Eliminare questo alimento?';

  @override
  String get deleteFoodBody => 'Ciò che hai registrato resta nel tuo diario.';

  @override
  String get foodSaved => 'Alimento salvato';

  @override
  String barcodeKept(String code) {
    return 'La prossima volta che scansioni $code, comparirà questo alimento.';
  }

  @override
  String get adaptiveMealsMissing =>
      'Il tuo diario arriva a meno di quanto serve a un corpo, quindi probabilmente manca qualche pasto. Registra tutto quello che mangi e bevi e arriverà il tuo valore reale.';

  @override
  String get mealRemindersTitle => 'Promemoria dei pasti';

  @override
  String get mealRemindersSub => 'Solo se non hai ancora registrato il pasto';

  @override
  String get mealRemindersNote =>
      'Se il pasto è già nel diario, nessun avviso. Se non apri l\'app per due settimane, i promemoria si fermano da soli.';

  @override
  String get mealReminderBreakfast => 'Cosa hai mangiato a colazione?';

  @override
  String get mealReminderLunch => 'Cosa hai mangiato a pranzo?';

  @override
  String get mealReminderDinner => 'Cosa hai mangiato a cena?';

  @override
  String get mealReminderBody => 'Tocca per aggiungerlo al diario.';

  @override
  String mealReminderTime(String meal) {
    return '$meal: orario';
  }

  @override
  String get fastingTitle => 'Digiuno';

  @override
  String get fastingSub =>
      'Un timer per le ore tra la cena e il pasto successivo.';

  @override
  String get fastingShow => 'Mostra il timer del digiuno';

  @override
  String get fastingShowSub => 'Una scheda nella schermata Oggi';

  @override
  String get fastingNoteTitle => 'Il digiuno non è per tutti';

  @override
  String get fastingNote =>
      'Non digiunare se sei incinta, se allatti o se hai o hai avuto un disturbo alimentare. Se hai il diabete o un\'altra malattia, o prendi farmaci, chiedi prima al medico. Fermati se non ti senti bene.';

  @override
  String get fastingTurnOn => 'Attiva';

  @override
  String get fastingForAdults =>
      'Il timer del digiuno è per chi ha almeno 18 anni.';

  @override
  String get fastingUnderweight =>
      'Il tuo peso è sotto l\'intervallo sano per la tua altezza, quindi il timer del digiuno resta spento.';

  @override
  String get fastingNotify => 'Avvisami quando raggiungo l\'obiettivo';

  @override
  String fastHours(int hours) {
    return '$hours h';
  }

  @override
  String fastLength(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get fastStart => 'Inizia digiuno';

  @override
  String get fastEnd => 'Termina digiuno';

  @override
  String get fastStartedEarlier => 'Ho iniziato prima';

  @override
  String get fastEndedEarlier => 'Ho mangiato prima';

  @override
  String get fastStarted => 'Inizio';

  @override
  String fastUntil(String hours, String time) {
    return 'Obiettivo: $hours, fino alle $time';
  }

  @override
  String fastReached(String hours) {
    return 'Obiettivo di $hours raggiunto. Mangia quando vuoi.';
  }

  @override
  String fastLast(String length) {
    return 'Ultima volta: $length';
  }

  @override
  String get fastRecent => 'I tuoi ultimi digiuni';

  @override
  String fastSaved(String length) {
    return 'Salvato: $length';
  }

  @override
  String get fastTooShort => 'Fermato. Meno di un\'ora non viene salvato.';

  @override
  String fastForgotten(String day) {
    return 'Attivo da: $day. Quando hai mangiato di nuovo?';
  }

  @override
  String fastFood(String time) {
    return 'Hai registrato del cibo alle $time.';
  }

  @override
  String fastEndAt(String time) {
    return 'Termina alle $time';
  }

  @override
  String get fastGoOn => 'Sto ancora digiunando';

  @override
  String get fastNotYet => 'Quell\'ora deve ancora arrivare.';

  @override
  String get fastOverlap =>
      'A quell\'ora il tuo ultimo digiuno era ancora in corso.';

  @override
  String fastNotifTitle(String hours) {
    return 'Hai digiunato per $hours';
  }

  @override
  String get fastNotifBody =>
      'Obiettivo raggiunto. Mangia quando vuoi e termina il digiuno nell\'app.';

  @override
  String get fastDeleted => 'Digiuno eliminato';

  @override
  String get sectionBasicFoods => 'Alimenti comuni';

  @override
  String get basicFoodsHint => 'Valori medi, anche offline';

  @override
  String get reportTitle => 'Riepilogo';

  @override
  String get reportSub =>
      'Medie, pasti, giorni della settimana e gli alimenti che registri di più, su 30 giorni, 3 mesi o un anno.';

  @override
  String reportMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n mesi',
      one: '1 mese',
    );
    return '$_temp0';
  }

  @override
  String get reportPerDay => 'Media al giorno';

  @override
  String reportMore(String kcal) {
    return '$kcal kcal in più rispetto al periodo precedente';
  }

  @override
  String reportLess(String kcal) {
    return '$kcal kcal in meno rispetto al periodo precedente';
  }

  @override
  String get reportSame => 'Più o meno come nel periodo precedente';

  @override
  String get reportLoggedDays => 'Giorni registrati';

  @override
  String reportOnGoal(String goal) {
    return 'Giorni vicini al tuo obiettivo di $goal kcal';
  }

  @override
  String get reportByMeal => 'Per pasto';

  @override
  String get reportByWeekday => 'Per giorno della settimana';

  @override
  String get reportFoods => 'Cosa registri di più';

  @override
  String get reportNote =>
      'Oggi non è ancora finito, quindi non conta. I giorni senza alimenti registrati restano fuori.';

  @override
  String get reportEmptyTitle => 'Ancora troppo pochi giorni';

  @override
  String get reportEmptyBody =>
      'Un riepilogo richiede almeno 3 giorni con alimenti registrati, oggi escluso.';

  @override
  String get macSettings => 'Impostazioni';

  @override
  String get macPreviousDay => 'Giorno precedente';

  @override
  String get macNextDay => 'Giorno successivo';

  @override
  String get macSearchHint => 'Cerca un alimento o un codice a barre';

  @override
  String get macSearchEmpty =>
      'Cerca su Open Food Facts o digita un codice a barre.\nGli alimenti che registri compariranno qui.';

  @override
  String get macBarcodeTitle => 'Digita un codice a barre';

  @override
  String get macBarcodeHint => 'Cifre sotto le barre';

  @override
  String get macBarcodeBody =>
      'Digita le cifre sotto le barre e premi Invio. Funziona anche un lettore USB.';

  @override
  String get macBarcodeInvalid =>
      'Un codice a barre ha 8, 12, 13 o 14 cifre. Controlla il numero e riprova.';

  @override
  String macBarcodeKept(String code) {
    return 'La prossima volta che digiti $code, comparirà questo alimento.';
  }

  @override
  String get macChoose => 'Scegli';

  @override
  String get macAddAgain => 'Come l\'ultima volta';

  @override
  String get macBack => 'Indietro';

  @override
  String macMoveTo(String meal) {
    return 'Sposta in $meal';
  }

  @override
  String macShowAll(int count) {
    return 'Mostra tutto ($count)';
  }

  @override
  String get macNoRecipes =>
      'Ancora nessuna ricetta. Componi i piatti che cucini spesso e registrali come un solo alimento.';

  @override
  String get macWelcome =>
      'Conteggio calorie veloce e pulito.\nTutta la giornata in una finestra. Senza fronzoli.';

  @override
  String get macSubsRenew =>
      'Gli abbonamenti si rinnovano automaticamente. Annulla quando vuoi nell\'App Store.';

  @override
  String get macAppearanceSub => 'Come il Mac, oppure scegli tu.';

  @override
  String get macReminderBody => 'Fai clic per aggiungerlo al diario.';

  @override
  String get macRemindersOff =>
      'Le notifiche di PlateSimple sono disattivate. Attivale in Impostazioni di Sistema per ricevere i promemoria.';

  @override
  String get macOpenSystemSettings => 'Apri Impostazioni di Sistema';

  @override
  String get macPremiumEverywhere =>
      'Un solo abbonamento per iPhone, iPad e Mac.';

  @override
  String get macManageSubscription => 'Gestisci abbonamento';

  @override
  String get macExportSaved => 'Esportazione salvata';

  @override
  String get macExportFailed =>
      'Salvataggio dell’esportazione non riuscito. Riprova.';

  @override
  String get macSaveHere => 'Salva qui';

  @override
  String macTrialDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni gratis',
      one: '1 giorno gratis',
    );
    return '$_temp0';
  }

  @override
  String get macUnsavedTitle => 'Chiudere senza salvare?';

  @override
  String get macUnsavedBody => 'Quello che hai inserito qui andrà perso.';

  @override
  String get macDontSave => 'Non salvare';
}
