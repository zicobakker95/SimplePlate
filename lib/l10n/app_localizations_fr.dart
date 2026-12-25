// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'PlateSimple';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get delete => 'Supprimer';

  @override
  String get update => 'Mettre à jour';

  @override
  String get reset => 'Réinitialiser';

  @override
  String get remove => 'Supprimer';

  @override
  String get edit => 'Modifier';

  @override
  String get add => 'Ajouter';

  @override
  String get logAction => 'Enregistrer';

  @override
  String get getStarted => 'Commencer';

  @override
  String get continueLabel => 'Continuer';

  @override
  String get letsGo => 'C\'est parti !';

  @override
  String get skipForNow => 'Passer pour l\'instant';

  @override
  String get openSettings => 'Ouvrir les réglages';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get navToday => 'Aujourd\'hui';

  @override
  String get navHistory => 'Historique';

  @override
  String get navGoals => 'Objectifs';

  @override
  String get macroCalories => 'Calories';

  @override
  String get macroProtein => 'Protéines';

  @override
  String get macroCarbs => 'Gluc.';

  @override
  String get macroFat => 'Lipides';

  @override
  String get fieldCalories => 'Calories';

  @override
  String get fieldProtein => 'Protéines';

  @override
  String get fieldCarbohydrates => 'Glucides';

  @override
  String get fieldFat => 'Lipides';

  @override
  String get fieldDailyCalories => 'Calories quotidiennes';

  @override
  String get fieldProteinPct => 'Protéines %';

  @override
  String get fieldCarbsPct => 'Glucides %';

  @override
  String get fieldFatPct => 'Lipides %';

  @override
  String get calculatedCalories => 'Calories calculées';

  @override
  String get goalModeManual => 'Manuel';

  @override
  String get goalModePercent => '% → Macros';

  @override
  String get goalModeMacros => 'Macros → kcal';

  @override
  String get goalModeManualDesc =>
      'Saisissez directement vos calories et grammes de macros.';

  @override
  String get goalModePercentDesc =>
      'Saisissez les calories totales et la répartition en % — les grammes sont calculés en direct.';

  @override
  String get goalModeMacrosDesc =>
      'Saisissez vos grammes de macros — les calories totales sont calculées en direct.';

  @override
  String get pctTotalOk => 'Les pourcentages font 100% ✓';

  @override
  String pctTotalOff(int sum) {
    return 'Les pourcentages font $sum% (doivent faire 100%)';
  }

  @override
  String pctHintProtein(int grams) {
    return '  → $grams g de protéines';
  }

  @override
  String pctHintCarbs(int grams) {
    return '  → $grams g de glucides';
  }

  @override
  String pctHintFat(int grams) {
    return '  → $grams g de lipides';
  }

  @override
  String get welcomeTitle => 'Bienvenue sur PlateSimple';

  @override
  String get welcomeSubtitle =>
      'Comptage des calories rapide et épuré.\nScan de codes-barres gratuit. Sans superflu.';

  @override
  String get onbSetGoalsTitle => 'Définissez vos objectifs quotidiens';

  @override
  String get onbSetGoalsSubtitle =>
      'Vous pouvez les modifier à tout moment dans Objectifs.';

  @override
  String get onbStayOnTrackTitle => 'Restez sur la bonne voie';

  @override
  String get onbStayOnTrackBody =>
      'Autorisez les notifications pour que nous puissions vous rappeler d\'enregistrer vos repas et garder votre série active.';

  @override
  String get goalsDailyTargets => 'Objectifs nutritionnels quotidiens';

  @override
  String get goalsChooseHow => 'Choisissez comment définir vos objectifs.';

  @override
  String get goalsCalcTdee => 'Calculer avec DEJ / IMC';

  @override
  String get goalsSaveBtn => 'Enregistrer les objectifs';

  @override
  String get goalsSavedSnack => 'Objectifs enregistrés !';

  @override
  String get waterTrackingTitle => 'Suivi de l\'eau';

  @override
  String get waterTrackingSubtitle =>
      'Suivez votre consommation d\'eau quotidienne sur l\'écran d\'accueil.';

  @override
  String get waterShowTracker => 'Afficher le suivi de l\'eau';

  @override
  String get waterShowTrackerSub =>
      'Affiche la carte d\'eau sur l\'écran Aujourd\'hui';

  @override
  String get waterDailyGoal => 'Objectif quotidien';

  @override
  String get waterGlassesUnit => 'verres';

  @override
  String get water => 'Eau';

  @override
  String waterCount(int glasses, int goal) {
    return '$glasses / $goal verres';
  }

  @override
  String get resetWaterTitle => 'Réinitialiser l\'eau ?';

  @override
  String get resetWaterBody =>
      'Remettre le compteur d\'eau d\'aujourd\'hui à 0 ?';

  @override
  String get reminderTitle => 'Rappel quotidien';

  @override
  String get reminderSubtitle =>
      'Recevez un rappel quotidien pour enregistrer vos repas.';

  @override
  String get reminderEnable => 'Activer le rappel';

  @override
  String get reminderEnableSub => 'Envoie une notification quotidienne';

  @override
  String get reminderTimeLabel => 'Heure du rappel';

  @override
  String get feedbackTitle => 'Avis';

  @override
  String get feedbackBody =>
      'Je suis un développeur indépendant et votre avis aide à améliorer PlateSimple. Moins d\'une minute !';

  @override
  String get feedbackShare => 'Partager un avis';

  @override
  String get rateApp => 'Noter PlateSimple';

  @override
  String get rateAppSub =>
      'Un avis aide d’autres personnes à trouver PlateSimple';

  @override
  String get dataExportTitle => 'Sauvegarde et export';

  @override
  String get dataExportSubtitle =>
      'Vos données restent sur cet appareil. Gardez-en une copie en lieu sûr.';

  @override
  String get exportCsv => 'Exporter en CSV';

  @override
  String get exportCsvSub => 'Compatible tableur';

  @override
  String get aboutTitle => 'À propos de PlateSimple';

  @override
  String get moreFromZiba => 'Autres apps ZiBa';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get foodDataCredit =>
      'Données alimentaires fournies par Open Food Facts (openfoodfacts.org) : une base de données ouverte, faite par tout le monde.';

  @override
  String get premiumBannerUpgradeTitle => 'Passer à Premium';

  @override
  String get premiumBannerMemberTitle => 'Vous êtes membre Premium';

  @override
  String get premiumBannerUpgradeSub =>
      'Analyses hebdo · Tendance du poids · Synchro Santé · Sans pub';

  @override
  String get premiumBannerMemberSub =>
      'Analyses hebdo · Tendance du poids · Synchro Santé · Sans pub';

  @override
  String get tdeeTitle => 'Calculateur DEJ';

  @override
  String get tdeeSubtitle =>
      'Saisissez vos données pour calculer votre dépense énergétique journalière et définir automatiquement votre objectif calorique.';

  @override
  String get sexMale => 'Homme';

  @override
  String get sexFemale => 'Femme';

  @override
  String get fieldAge => 'Âge';

  @override
  String get fieldHeight => 'Taille';

  @override
  String get fieldWeight => 'Poids';

  @override
  String get unitYears => 'ans';

  @override
  String get activityLevelLabel => 'Niveau d\'activité';

  @override
  String get goalLabel => 'Objectif';

  @override
  String get calculate => 'Calculer';

  @override
  String get tdeeInvalid =>
      'Veuillez saisir des valeurs valides pour tous les champs.';

  @override
  String get yourResults => 'Vos résultats';

  @override
  String get bmrLabel => 'MB (métabolisme de base)';

  @override
  String get tdeeMaintenance => 'DEJ (maintien)';

  @override
  String get tdeeNoteUnderweight =>
      'Votre poids est déjà plutôt bas : cet objectif le maintient au lieu de le faire baisser.';

  @override
  String get tdeeNoteMinor =>
      'Vous êtes encore en pleine croissance : cet objectif couvre vos besoins au lieu de réduire les calories.';

  @override
  String get bmiLabel => 'IMC';

  @override
  String get suggestedGoals => 'Objectifs suggérés';

  @override
  String get applyGoals => 'Appliquer ces objectifs';

  @override
  String get tdeeAppliedSnack =>
      'Objectifs mis à jour via le calculateur DEJ !';

  @override
  String get activitySedentary => 'Sédentaire (peu ou pas d\'exercice)';

  @override
  String get activityLight => 'Légèrement actif (1–3 jours/semaine)';

  @override
  String get activityModerate => 'Modérément actif (3–5 jours/semaine)';

  @override
  String get activityVery => 'Très actif (6–7 jours/semaine)';

  @override
  String get activityExtra =>
      'Extrêmement actif (travail physique + entraînement)';

  @override
  String get goalLose => 'Perdre du poids';

  @override
  String get goalMaintain => 'Maintenir le poids';

  @override
  String get goalGain => 'Prendre du poids';

  @override
  String get bmiUnderweight => 'Insuffisance pondérale';

  @override
  String get bmiNormal => 'Poids normal';

  @override
  String get bmiOverweight => 'Surpoids';

  @override
  String get bmiObese => 'Obésité';

  @override
  String get todayShareTooltip => 'Partagez votre journée';

  @override
  String get todayCopyTooltip => 'Copier les repas d\'hier';

  @override
  String get logFood => 'Enregistrer un aliment';

  @override
  String get emptyTodayTitle => 'Rien d\'enregistré aujourd\'hui';

  @override
  String get emptyTodayBody =>
      'Enregistrez votre premier repas pour suivre calories et macros.';

  @override
  String get copyYesterdayTitle => 'Copier hier ?';

  @override
  String copyYesterdayBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copier $count éléments d\'hier vers aujourd\'hui ?',
      one: 'Copier 1 élément d\'hier vers aujourd\'hui ?',
    );
    return '$_temp0';
  }

  @override
  String get copyYesterdayNone => 'Rien d\'enregistré hier.';

  @override
  String get copyAction => 'Copier';

  @override
  String copiedSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments d\'hier copiés.',
      one: '1 élément d\'hier copié.',
    );
    return '$_temp0';
  }

  @override
  String get kcalEaten => 'kcal consommées';

  @override
  String get netKcal => 'kcal nettes';

  @override
  String kcalLeft(int n) {
    return '$n restantes';
  }

  @override
  String kcalOver(int n) {
    return '$n en trop';
  }

  @override
  String kcalBurnedLine(int n) {
    return '−$n brûlées';
  }

  @override
  String get bodyWeight => 'Poids corporel';

  @override
  String get notLoggedToday => 'Pas enregistré aujourd\'hui';

  @override
  String get logWeight => 'Enregistrer le poids';

  @override
  String get weightInvalid => 'Saisissez un poids valide.';

  @override
  String weightSubtitleToday(String kg) {
    return '$kg  ·  enregistré aujourd\'hui';
  }

  @override
  String weightSubtitleDate(String kg, String date) {
    return '$kg  ·  enregistré le $date';
  }

  @override
  String get healthSync => 'Synchro Santé';

  @override
  String get healthConnectApple =>
      'Connectez Apple Santé pour importer les calories brûlées et synchroniser votre nutrition.';

  @override
  String get healthConnectGoogle =>
      'Connectez Santé Connect pour importer les calories brûlées et synchroniser votre nutrition.';

  @override
  String get connectHealth => 'Connecter Santé';

  @override
  String get healthDeniedIos =>
      'Ouvrez Réglages → Confidentialité et sécurité → Santé → PlateSimple pour autoriser l\'accès.';

  @override
  String get healthDeniedAndroid =>
      'Ouvrez Santé Connect et accordez les autorisations à PlateSimple.';

  @override
  String get statSteps => 'Pas';

  @override
  String get statBurned => 'Brûlées';

  @override
  String get syncNutrition => 'Synchroniser la nutrition avec Santé';

  @override
  String get healthSynced => 'Nutrition synchronisée avec Santé !';

  @override
  String get healthWriteFailed => 'Impossible d\'écrire dans Santé.';

  @override
  String get healthNotGranted =>
      'Accès Santé non accordé. Vérifiez les autorisations.';

  @override
  String get activity => 'Activité';

  @override
  String get noActivityToday => 'Aucune activité enregistrée aujourd\'hui.';

  @override
  String get addActivity => 'Ajouter une activité';

  @override
  String get logActivityTitle => 'Enregistrer une activité';

  @override
  String get presets => 'Préréglages';

  @override
  String get manual => 'Manuel';

  @override
  String get activityNameLabel => 'Nom de l\'activité';

  @override
  String get activityNameHint => 'ex. Football, Danse…';

  @override
  String get caloriesBurnedLabel => 'Calories brûlées';

  @override
  String get durationLabel => 'Durée';

  @override
  String estimatedBurned(int n) {
    return 'Estimation : ~$n kcal brûlées';
  }

  @override
  String get enterValidDuration => 'Saisissez une durée valide.';

  @override
  String get enterCaloriesBurned => 'Saisissez les calories brûlées.';

  @override
  String get selectActivityFirst => 'Sélectionnez d\'abord une activité.';

  @override
  String get customActivity => 'Activité personnalisée';

  @override
  String get actWalking => 'Marche';

  @override
  String get actRunning => 'Course';

  @override
  String get actCycling => 'Vélo';

  @override
  String get actSwimming => 'Natation';

  @override
  String get actWeightTraining => 'Musculation';

  @override
  String get actYoga => 'Yoga';

  @override
  String get actHIIT => 'HIIT';

  @override
  String get actHiking => 'Randonnée';

  @override
  String get mealBreakfast => 'Petit-déjeuner';

  @override
  String get mealLunch => 'Déjeuner';

  @override
  String get mealDinner => 'Dîner';

  @override
  String get mealSnack => 'Collation';

  @override
  String get deleteEntryTitle => 'Supprimer l\'entrée ?';

  @override
  String deleteEntryBody(String name, String meal) {
    return 'Retirer « $name » de $meal ?';
  }

  @override
  String get tapToEdit => 'toucher pour modifier';

  @override
  String get servingSizeLabel => 'Taille de portion';

  @override
  String get addFoodTitle => 'Ajouter un aliment';

  @override
  String get pickIngredientTitle => 'Choisir un ingrédient';

  @override
  String get tabSearch => 'Recherche';

  @override
  String get tabRecentFav => 'Récents et favoris';

  @override
  String get tabRecipes => 'Recettes';

  @override
  String get tabMyFoods => 'Mes aliments';

  @override
  String get searchHint => 'Rechercher des aliments…';

  @override
  String get scanTooltip => 'Scanner un code-barres';

  @override
  String get createCustomFood => 'Créer un aliment personnalisé';

  @override
  String get sectionFavourites => 'Favoris ⭐';

  @override
  String get sectionRecent => 'Récents';

  @override
  String get noFoodsYet => 'Aucun aliment pour l\'instant.';

  @override
  String get unlockScannerTitle => 'Débloquer le scanner de codes-barres';

  @override
  String get unlockScannerBody =>
      'Regardez une courte pub pour débloquer le scanner de codes-barres pour le reste de la journée.';

  @override
  String get watchAd => 'Regarder la pub';

  @override
  String get adUnavailable =>
      'Pub indisponible pour le moment. Réessayez dans un instant.';

  @override
  String get productNotFound => 'Produit introuvable dans la base de données.';

  @override
  String get createNewRecipe => 'Créer une nouvelle recette';

  @override
  String get noRecipesYet =>
      'Aucune recette pour l\'instant.\nAppuyez sur « Créer une nouvelle recette » pour commencer.';

  @override
  String recipePerServing(int kcal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count portions',
      one: '1 portion',
    );
    return '$kcal kcal/portion  ·  $_temp0';
  }

  @override
  String recipeKcalPerServing(int kcal) {
    return '$kcal kcal par portion';
  }

  @override
  String get servingsToLog => 'Portions à enregistrer';

  @override
  String get createRecipeTitle => 'Créer une recette';

  @override
  String get editRecipeTitle => 'Modifier la recette';

  @override
  String get recipeNameLabel => 'Nom de la recette';

  @override
  String get recipeNameRequired => 'Le nom de la recette est requis.';

  @override
  String get recipeDescLabel => 'Description (facultatif)';

  @override
  String get servingsLabel => 'Portions';

  @override
  String get ingredients => 'Ingrédients';

  @override
  String get addAtLeastOne => 'Ajoutez au moins un ingrédient.';

  @override
  String get noIngredientsYet => 'Aucun ingrédient pour l\'instant.';

  @override
  String get nutritionSummary => 'Résumé nutritionnel';

  @override
  String get total => 'Total';

  @override
  String get perServing => 'Par portion';

  @override
  String perServingCount(int count) {
    return 'Par portion ($count portions)';
  }

  @override
  String get createCustomFoodTitle => 'Créer un aliment personnalisé';

  @override
  String get foodDetailsSection => 'Détails de l\'aliment';

  @override
  String get valuesPer100 => 'Les valeurs sont pour 100 g / 100 ml.';

  @override
  String get foodNameLabel => 'Nom de l\'aliment';

  @override
  String get brandOptional => 'Marque (facultatif)';

  @override
  String get nutritionPer100 => 'Nutrition pour 100 g';

  @override
  String get fieldRequired => 'Requis';

  @override
  String get enterValidNumber => 'Saisissez un nombre valide';

  @override
  String get saveAndLog => 'Enregistrer et ajouter la portion';

  @override
  String get removeFavourite => 'Retirer des favoris';

  @override
  String get addToFavourites => 'Ajouter aux favoris';

  @override
  String get servingSizeG => 'Taille de portion (g)';

  @override
  String get unitGram => 'Gramme';

  @override
  String get unitTablespoon => 'Cuillère à soupe';

  @override
  String get unitTeaspoon => 'Cuillère à café';

  @override
  String get unitCup => 'Tasse';

  @override
  String get unitPiece => 'Pièce';

  @override
  String approxGrams(int grams) {
    return '≈ $grams g';
  }

  @override
  String get addToLabel => 'Ajouter à';

  @override
  String addToMeal(String meal) {
    return 'Ajouter à $meal';
  }

  @override
  String get scanBarcodeTitle => 'Scanner un code-barres';

  @override
  String get historyTitle => 'Historique';

  @override
  String get noLoggedDays => 'Aucun jour enregistré pour l\'instant.';

  @override
  String get noEntriesThatDay => 'Aucun aliment enregistré ce jour-là.';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
    );
    return '$_temp0';
  }

  @override
  String get weeklyInsights => 'Analyses hebdomadaires';

  @override
  String get premiumFeature => 'Fonction Premium';

  @override
  String get upgradeToPremium => 'Passer à Premium';

  @override
  String get sevenDayAverage => 'Moyenne sur 7 jours';

  @override
  String kcalAvg(int n) {
    return '$n kcal moy.';
  }

  @override
  String get kcalAvgEmpty => '— kcal moy.';

  @override
  String get weightTrend => 'Tendance du poids';

  @override
  String get prevMonth => 'Mois précédent';

  @override
  String get nextMonth => 'Mois suivant';

  @override
  String get shareDayTitle => 'Partagez votre journée';

  @override
  String dayStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get goalHit => 'Objectif atteint !';

  @override
  String ofGoal(int n) {
    return 'objectif : $n';
  }

  @override
  String get trackedWith => 'suivi avec PlateSimple';

  @override
  String get preparing => 'Préparation…';

  @override
  String get share => 'Partager';

  @override
  String shareText(String url) {
    return 'Ma nutrition aujourd\'hui — suivie avec PlateSimple 🥗\n$url';
  }

  @override
  String get premiumTitle => 'PlateSimple Premium';

  @override
  String get premiumSubtitle =>
      'Analyses hebdo · Tendance du poids · Synchro Santé · Sans pub';

  @override
  String get featInsightsTitle => 'Analyses hebdomadaires (7 jours)';

  @override
  String get featInsightsSub =>
      'Visualisez votre courbe de calories et votre moyenne sur 7 jours d\'un coup d\'œil.';

  @override
  String get featAdFreeTitle => 'Sans publicité';

  @override
  String get featAdFreeSub =>
      'Aucune pub interstitielle ni récompensée. Jamais.';

  @override
  String get featSupportTitle => 'Soutenez un développeur indépendant';

  @override
  String get featSupportSub =>
      'PlateSimple est conçu et maintenu par une seule personne. Votre abonnement le fait vivre.';

  @override
  String get loadPricingError =>
      'Impossible de charger les tarifs.\nVérifiez votre connexion et réessayez.';

  @override
  String get choosePlan => 'Choisissez une formule';

  @override
  String get alreadyPremium => 'Vous êtes déjà Premium ✓';

  @override
  String get subscribe => 'S\'abonner';

  @override
  String get restorePurchases => 'Restaurer les achats';

  @override
  String get privacyPolicy => 'Confidentialité';

  @override
  String get termsOfUse => 'Conditions d\'utilisation';

  @override
  String get subsRenew =>
      'Les abonnements se renouvellent automatiquement. Annulez à tout moment dans les réglages de votre appareil.';

  @override
  String get premiumRestored => 'Premium restauré avec succès !';

  @override
  String get noSubFound => 'Aucun abonnement actif trouvé.';

  @override
  String get paymentPending =>
      'Paiement en attente. Premium se débloquera automatiquement dès que le paiement sera effectué.';

  @override
  String get planYearly => 'Annuel';

  @override
  String get planMonthly => 'Mensuel';

  @override
  String get bestValue => 'MEILLEURE OFFRE';

  @override
  String get billedYearly => 'Facturé une fois par an';

  @override
  String get billedMonthly => 'Facturé mensuellement';

  @override
  String get freeTrial => 'Essai gratuit';

  @override
  String get legendUnder => 'En dessous';

  @override
  String get legendOnTarget => 'Dans l\'objectif';

  @override
  String get legendOver => 'Au-dessus';

  @override
  String get notifTitle => 'C\'est l\'heure d\'enregistrer vos repas 🥗';

  @override
  String get notifBody =>
      'Gardez votre série active — enregistrez ce que vous avez mangé aujourd\'hui !';

  @override
  String get notifChannelName => 'Rappels quotidiens';

  @override
  String get notifChannelDesc =>
      'Vous rappelle d\'enregistrer vos repas chaque jour';

  @override
  String get servingOne => '1 portion';

  @override
  String servingMany(String count) {
    return '$count portions';
  }

  @override
  String get gramsPerServingLabel => 'Taille de portion (g)';

  @override
  String get gramsPerServingHint =>
      'Facultatif. Affiche aussi les quantités en portions, ex. 100 g (2 portions).';

  @override
  String get unlockWithAdToday => 'Regarder une pub pour le voir aujourd’hui';

  @override
  String get unlockedForToday => 'Débloqué pour aujourd’hui';

  @override
  String get unlockAdUnavailable =>
      'Aucune vidéo disponible pour le moment. Réessayez dans un instant.';

  @override
  String get retry => 'Réessayer';

  @override
  String get sectionYourFoods => 'Vos aliments';

  @override
  String get sectionOpenFoodFacts => 'Open Food Facts';

  @override
  String get searchCachedLabel => 'Résultats enregistrés';

  @override
  String get searchOfflineCached => 'Hors ligne · résultats enregistrés';

  @override
  String get searchTypeMore =>
      'Recherche dans Open Food Facts pendant la saisie…';

  @override
  String get searchEmptyPrompt =>
      'Recherchez dans Open Food Facts ou scannez un code-barres.\nLes aliments que vous enregistrez apparaîtront ici.';

  @override
  String noMatchFor(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get noMatchHint =>
      'Ajoutez-le vous-même : quelques secondes suffisent, et vous pourrez le réutiliser.';

  @override
  String get addAsCustomFood => 'Ajouter comme aliment personnalisé';

  @override
  String get quickAddCalories => 'Ajout rapide de calories';

  @override
  String get quickAddTitle => 'Ajout rapide';

  @override
  String get quickAddNameLabel => 'Nom (facultatif)';

  @override
  String get optionalMacros => 'Macros (facultatif)';

  @override
  String get weightUnitTitle => 'Unité de poids';

  @override
  String get weightUnitSub => 'Pour la saisie et le graphique de tendance.';

  @override
  String get goalsWeightSubtitle =>
      'Enregistrez votre pesée ici ou depuis Aujourd\'hui. Le graphique de tendance est dans l\'Historique.';

  @override
  String weightTrendDays(int n) {
    return '$n jours';
  }

  @override
  String weightTrendChange(String delta, int days) {
    return '$delta sur $days jours';
  }

  @override
  String get weightTrendNoChange =>
      'Enregistrez à nouveau votre poids dans quelques jours pour voir l\'évolution.';

  @override
  String get weightTrendNeedMore =>
      'Enregistrez votre poids encore une ou deux fois et la tendance s\'affichera ici.';

  @override
  String get weightTrendTeaserSub =>
      'Graphique sur 30 et 90 jours avec une moyenne sur 7 jours qui lisse les variations quotidiennes.';

  @override
  String get weightTrendLoggedLegend => 'Enregistré';

  @override
  String get weightTrendAverageLegend => 'Moyenne 7 jours';

  @override
  String get healthSyncSettingApple => 'Synchroniser avec Apple Santé';

  @override
  String get healthSyncSettingGoogle => 'Synchroniser avec Santé Connect';

  @override
  String get healthSyncSettingSubtitle =>
      'Gardez votre app santé à jour avec ce que vous enregistrez ici.';

  @override
  String get healthSyncExplainApple =>
      'Une fois activé, PlateSimple écrit dans Apple Santé les calories, macros et poids que vous enregistrez, et y lit vos pas, vos calories actives et votre poids. Vous choisissez exactement ce que vous autorisez dans la demande de Santé. Rien n\'est envoyé ailleurs.';

  @override
  String get healthSyncExplainGoogle =>
      'Une fois activé, PlateSimple écrit dans Santé Connect les calories, macros et poids que vous enregistrez, et y lit vos calories actives et votre poids. Vous choisissez exactement ce que vous autorisez dans la demande de Santé Connect. Rien n\'est envoyé ailleurs.';

  @override
  String get healthSyncPremiumOnly =>
      'La synchro Santé fait partie de Premium.';

  @override
  String get healthSyncTeaserSub =>
      'Envoyez ce que vous enregistrez vers Apple Santé ou Santé Connect, et récupérez vos pas et votre poids.';

  @override
  String get statWeight => 'Poids';

  @override
  String get healthWeightImported => 'Poids de Santé ajouté à votre journal.';

  @override
  String healthAddWeightToLog(String weight) {
    return 'Ajouter $weight au journal';
  }

  @override
  String get featWeightTrendTitle => 'Tendance du poids';

  @override
  String get featWeightTrendSub =>
      'Graphique sur 30 et 90 jours avec moyenne sur 7 jours et votre évolution sur la période.';

  @override
  String get featHealthSyncTitle => 'Synchro Santé';

  @override
  String get featHealthSyncSub =>
      'Les calories et le poids enregistrés partent vers Apple Santé ou Santé Connect ; les pas et le poids reviennent.';

  @override
  String get privacyOptions => 'Options de confidentialité';

  @override
  String get privacyOptionsSubtitle =>
      'Modifiez votre consentement aux annonces personnalisées';

  @override
  String get appearanceTitle => 'Apparence';

  @override
  String get appearanceSubtitle =>
      'Comme votre téléphone, ou choisissez un style.';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get goalReachedToast => 'Pile dans l\'objectif aujourd\'hui. Bravo !';

  @override
  String get waterGoalToast => 'Objectif d\'eau atteint. Santé !';

  @override
  String foodLoggedToast(String food, String meal) {
    return '$food ajouté à $meal';
  }

  @override
  String get greetingMorning => 'Bonjour';

  @override
  String get greetingAfternoon => 'Bon après-midi';

  @override
  String get greetingEvening => 'Bonsoir';

  @override
  String get searchStartTitle => 'Qu\'y a-t-il dans votre assiette ?';

  @override
  String get mealEmptyHint => 'Rien pour l\'instant';

  @override
  String get scanHint => 'Placez le code-barres dans le cadre';

  @override
  String get torchTooltip => 'Lampe torche';

  @override
  String get waterAddGlass => 'Ajouter un verre';

  @override
  String get waterRemoveGlass => 'Retirer un verre';

  @override
  String get premiumTag => 'Premium';

  @override
  String get adNotReadyTitle => 'Pas de vidéo pour le moment';

  @override
  String get adNotReadyPremiumHint =>
      'Premium le débloque pour de bon, sans publicité.';

  @override
  String get shareFailed => 'Le partage a échoué. Réessayez.';

  @override
  String get reminderPermissionDenied =>
      'Les notifications de PlateSimple sont désactivées. Activez-les dans les réglages pour recevoir des rappels.';

  @override
  String get privacyPolicySubtitle => 'Comment PlateSimple traite vos données';

  @override
  String get foodSearchUnreachable =>
      'Impossible de joindre la base de données alimentaire. Vérifiez votre connexion et réessayez.';

  @override
  String get unitServing => 'Portion';

  @override
  String get yesterday => 'Hier';

  @override
  String get undo => 'Annuler';

  @override
  String get chooseDay => 'Choisir un jour';

  @override
  String get sameAsYesterday => 'Comme hier';

  @override
  String get copyToToday => 'Copier vers aujourd\'hui';

  @override
  String copiedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments copiés vers aujourd\'hui.',
      one: '1 élément copié vers aujourd\'hui.',
    );
    return '$_temp0';
  }

  @override
  String get productWithoutCalories =>
      'Ce produit n\'a pas de calories dans la base de données. Recopiez-les depuis l\'emballage.';

  @override
  String get recipeWithoutWeight =>
      'Les ingrédients de cette recette n\'ont pas encore de poids. Modifiez d\'abord la recette.';

  @override
  String get backupCreate => 'Tout sauvegarder';

  @override
  String get backupCreateSub =>
      'Un fichier avec votre journal, vos aliments, vos recettes et vos réglages';

  @override
  String get backupSubject => 'Sauvegarde PlateSimple';

  @override
  String get backupSaveHere => 'Enregistrer sur cet appareil';

  @override
  String get backupSend => 'Envoyer vers une autre app';

  @override
  String get backupSaved => 'Sauvegarde enregistrée';

  @override
  String get backupNotSaved =>
      'L\'enregistrement de la sauvegarde a échoué. Réessayez.';

  @override
  String get backupRestore => 'Restaurer une sauvegarde';

  @override
  String get backupRestoreSub => 'Choisissez un fichier enregistré auparavant';

  @override
  String get restoreTitle => 'Restaurer cette sauvegarde ?';

  @override
  String restoreMadeOn(String date) {
    return 'Créée le $date';
  }

  @override
  String get restoreNote =>
      'Ce qui est nouveau est ajouté. Ce qui est déjà sur cet appareil ne change pas.';

  @override
  String get restoreDiary => 'Entrées du journal';

  @override
  String get restoreHere => 'Déjà sur cet appareil';

  @override
  String get restoreSettings => 'Objectifs et réglages';

  @override
  String get restoreSettingsSub =>
      'Remplace vos objectifs, unités, rappel et apparence';

  @override
  String restoreUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments sont illisibles et seront ignorés.',
      one: '1 élément est illisible et sera ignoré.',
    );
    return '$_temp0';
  }

  @override
  String get restoreAllHere =>
      'Tout le contenu de cette sauvegarde est déjà sur cet appareil.';

  @override
  String get restoreButton => 'Restaurer';

  @override
  String get restoreDone => 'Sauvegarde restaurée';

  @override
  String get restoreNotABackup =>
      'Ce fichier n\'est pas une sauvegarde PlateSimple.';

  @override
  String get restoreTooNew =>
      'Cette sauvegarde vient d\'une version plus récente de PlateSimple. Mettez d\'abord l\'application à jour.';

  @override
  String get restoreFavourites => 'Favoris';

  @override
  String get targetWeight => 'Poids cible';

  @override
  String get targetWeightSub =>
      'Choisissez le poids à atteindre et voyez quand vous y arriverez.';

  @override
  String get targetWeightNeeds =>
      'Votre âge, votre taille et votre activité sont nécessaires pour planifier sans risque.';

  @override
  String get targetWeightNow => 'Votre poids actuel';

  @override
  String get targetWeightPace => 'Évolution par semaine';

  @override
  String targetWeightToGo(String weight) {
    return 'Encore $weight';
  }

  @override
  String targetWeightAround(String date) {
    return 'Vers le $date';
  }

  @override
  String get targetWeightSteady => 'Maintien du poids';

  @override
  String kcalADay(int kcal) {
    return '$kcal kcal par jour';
  }

  @override
  String get targetWeightUseGoal => 'Utiliser comme objectif quotidien';

  @override
  String targetWeightGoalNow(int kcal) {
    return 'Votre objectif quotidien est actuellement de $kcal kcal.';
  }

  @override
  String targetWeightTooLow(String weight) {
    return 'C\'est en dessous d\'un poids sain pour votre taille. Choisissez $weight ou plus.';
  }

  @override
  String get targetWeightMinor =>
      'Vous êtes encore en pleine croissance : PlateSimple ne prévoit donc pas de perte de poids. Si votre poids vous inquiète, parlez-en à un médecin.';

  @override
  String get targetWeightLimited =>
      'Manger moins ne serait pas sain : cela ira donc plus lentement que le rythme choisi. Bouger davantage aide.';

  @override
  String get targetWeightRemoved => 'Poids cible supprimé';

  @override
  String get targetWeightReached => 'Vous avez atteint votre poids cible !';

  @override
  String get targetWeightKeep => 'Garder ce poids';

  @override
  String get targetWeightNew => 'Nouvel objectif';

  @override
  String get adaptiveGoal => 'Objectif adaptatif';

  @override
  String get adaptiveGoalSub =>
      'Déduit de vos repas et de vos pesées ce que vous dépensez vraiment, et vérifie votre objectif chaque semaine.';

  @override
  String adaptiveMeals(int count, int needed) {
    return '$count jours sur $needed avec tous les repas';
  }

  @override
  String adaptiveWeighIns(int count, int needed) {
    return '$count pesées sur $needed';
  }

  @override
  String get adaptiveMeasuring =>
      'Notez tous vos repas et pesez-vous quelques fois. Après deux semaines, PlateSimple saura ce que vous dépensez vraiment.';

  @override
  String adaptiveBurns(int kcal) {
    return 'Vous dépensez environ $kcal kcal par jour, sans compter le sport enregistré.';
  }

  @override
  String adaptiveChange(String change) {
    return 'Votre poids : $change par semaine.';
  }

  @override
  String adaptiveNewGoal(int kcal) {
    return 'Nouvel objectif quotidien : $kcal kcal';
  }

  @override
  String get adaptiveUse => 'Utiliser cet objectif';

  @override
  String get notNow => 'Pas maintenant';

  @override
  String get adaptiveFits => 'Votre objectif quotidien convient toujours.';

  @override
  String adaptiveNextCheck(String date) {
    return 'Prochaine vérification : $date';
  }

  @override
  String adaptiveDueSub(int kcal) {
    return 'Vos dernières semaines montrent que $kcal kcal par jour vous conviennent mieux.';
  }

  @override
  String get nutrientFiber => 'Fibres';

  @override
  String get nutrientSugar => 'Sucres';

  @override
  String get nutrientSaturatedFat => 'Acides gras saturés';

  @override
  String get nutrientSalt => 'Sel';

  @override
  String get nutrientsTitle => 'Fibres, sucres et sel';

  @override
  String get nutrientsSub =>
      'Voyez combien de fibres, de sucres, d\'acides gras saturés et de sel totalise votre journée.';

  @override
  String nutrientAtLeast(String grams) {
    return 'au moins $grams g';
  }

  @override
  String nutrientAtMost(String grams) {
    return 'au plus $grams g';
  }

  @override
  String get nutrientUnknown => 'inconnu';

  @override
  String nutrientsKnown(int known, int total) {
    return 'Indiqué pour $known sur $total aliments. Le total réel peut être plus élevé.';
  }

  @override
  String get nutrientsNoneKnown =>
      'Les aliments de cette journée n\'indiquent pas ces valeurs.';

  @override
  String get nutrientsReference =>
      'Les quantités par jour sont celles d\'usage pour un adulte moyen.';

  @override
  String get moreFromLabel => 'Autres valeurs de l\'étiquette';

  @override
  String get moreFromLabelHint =>
      'Facultatif. Laissez vide ce que l\'étiquette n\'indique pas.';

  @override
  String get sugarAboveCarbs =>
      'Les sucres font partie des glucides et ne peuvent pas les dépasser.';

  @override
  String get saturatedAboveFat =>
      'Les acides gras saturés font partie des lipides et ne peuvent pas les dépasser.';

  @override
  String get editFoodTitle => 'Modifier l\'aliment';

  @override
  String get deleteFoodTitle => 'Supprimer cet aliment ?';

  @override
  String get deleteFoodBody =>
      'Ce que vous avez enregistré avec reste dans votre journal.';

  @override
  String get foodSaved => 'Aliment enregistré';

  @override
  String barcodeKept(String code) {
    return 'La prochaine fois que vous scannerez $code, cet aliment s\'affichera.';
  }

  @override
  String get adaptiveMealsMissing =>
      'Votre journal contient moins de calories qu\'il n\'en faut à un corps : il manque sans doute des repas. Notez tout ce que vous mangez et buvez, et votre vrai chiffre suivra.';

  @override
  String get mealRemindersTitle => 'Rappels de repas';

  @override
  String get mealRemindersSub =>
      'Seulement si le repas n\'est pas encore enregistré';

  @override
  String get mealRemindersNote =>
      'Si le repas est déjà dans votre journal, aucun rappel. Si vous n\'ouvrez pas l\'app pendant deux semaines, les rappels s\'arrêtent d\'eux-mêmes.';

  @override
  String get mealReminderBreakfast => 'Qu\'avez-vous pris au petit-déjeuner ?';

  @override
  String get mealReminderLunch => 'Qu\'avez-vous mangé à midi ?';

  @override
  String get mealReminderDinner => 'Qu\'avez-vous mangé ce soir ?';

  @override
  String get mealReminderBody => 'Touchez pour l\'ajouter à votre journal.';

  @override
  String mealReminderTime(String meal) {
    return '$meal : heure';
  }

  @override
  String get fastingTitle => 'Jeûne';

  @override
  String get fastingSub =>
      'Un minuteur pour les heures entre le dîner et le repas suivant.';

  @override
  String get fastingShow => 'Afficher le minuteur de jeûne';

  @override
  String get fastingShowSub => 'Une carte sur l\'écran Aujourd\'hui';

  @override
  String get fastingNoteTitle => 'Le jeûne ne convient pas à tout le monde';

  @override
  String get fastingNote =>
      'Ne jeûnez pas si vous êtes enceinte, si vous allaitez ou si vous avez ou avez eu un trouble alimentaire. En cas de diabète, d\'une autre maladie ou de traitement régulier, parlez-en d\'abord à votre médecin. Arrêtez si vous ne vous sentez pas bien.';

  @override
  String get fastingTurnOn => 'Activer';

  @override
  String get fastingForAdults =>
      'Le minuteur de jeûne est réservé aux personnes de 18 ans et plus.';

  @override
  String get fastingUnderweight =>
      'Votre poids est inférieur à la zone saine pour votre taille, le minuteur de jeûne reste donc désactivé.';

  @override
  String get fastingNotify => 'Me prévenir quand mon objectif est atteint';

  @override
  String fastHours(int hours) {
    return '$hours h';
  }

  @override
  String fastLength(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get fastStart => 'Commencer le jeûne';

  @override
  String get fastEnd => 'Terminer le jeûne';

  @override
  String get fastStartedEarlier => 'J\'ai commencé plus tôt';

  @override
  String get fastEndedEarlier => 'J\'ai mangé plus tôt';

  @override
  String get fastStarted => 'Début';

  @override
  String fastUntil(String hours, String time) {
    return 'Objectif : $hours, jusqu\'à $time';
  }

  @override
  String fastReached(String hours) {
    return 'Objectif de $hours atteint. Mangez quand vous voulez.';
  }

  @override
  String fastLast(String length) {
    return 'Dernière fois : $length';
  }

  @override
  String get fastRecent => 'Vos derniers jeûnes';

  @override
  String fastSaved(String length) {
    return 'Enregistré : $length';
  }

  @override
  String get fastTooShort =>
      'Arrêté. Moins d\'une heure n\'est pas enregistré.';

  @override
  String fastForgotten(String day) {
    return 'En cours depuis : $day. Quand avez-vous remangé ?';
  }

  @override
  String fastFood(String time) {
    return 'Vous avez enregistré un aliment à $time.';
  }

  @override
  String fastEndAt(String time) {
    return 'Terminer à $time';
  }

  @override
  String get fastGoOn => 'Je jeûne encore';

  @override
  String get fastNotYet => 'Cette heure n\'est pas encore passée.';

  @override
  String get fastOverlap => 'Votre dernier jeûne était encore en cours.';

  @override
  String fastNotifTitle(String hours) {
    return 'Vous avez jeûné $hours';
  }

  @override
  String get fastNotifBody =>
      'Objectif atteint. Mangez quand vous voulez, puis terminez le jeûne dans l\'app.';

  @override
  String get fastDeleted => 'Jeûne supprimé';

  @override
  String get sectionBasicFoods => 'Aliments courants';

  @override
  String get basicFoodsHint => 'Valeurs moyennes, même hors ligne';

  @override
  String get reportTitle => 'Bilan';

  @override
  String get reportSub =>
      'Moyennes, repas, jours de la semaine et aliments les plus enregistrés sur 30 jours, 3 mois ou un an.';

  @override
  String reportMonths(int n) {
    return '$n mois';
  }

  @override
  String get reportPerDay => 'Moyenne par jour';

  @override
  String reportMore(String kcal) {
    return '$kcal kcal de plus que sur la période précédente';
  }

  @override
  String reportLess(String kcal) {
    return '$kcal kcal de moins que sur la période précédente';
  }

  @override
  String get reportSame => 'À peu près comme sur la période précédente';

  @override
  String get reportLoggedDays => 'Jours enregistrés';

  @override
  String reportOnGoal(String goal) {
    return 'Jours proches de votre objectif de $goal kcal';
  }

  @override
  String get reportByMeal => 'Par repas';

  @override
  String get reportByWeekday => 'Par jour de la semaine';

  @override
  String get reportFoods => 'Ce que vous enregistrez le plus';

  @override
  String get reportNote =>
      'Aujourd\'hui n\'est pas terminé et ne compte donc pas. Les jours sans aliment enregistré sont laissés de côté.';

  @override
  String get reportEmptyTitle => 'Pas encore assez de jours';

  @override
  String get reportEmptyBody =>
      'Un bilan demande au moins 3 jours avec des aliments enregistrés, sans compter aujourd\'hui.';

  @override
  String get macSettings => 'Réglages';

  @override
  String get macPreviousDay => 'Jour précédent';

  @override
  String get macNextDay => 'Jour suivant';

  @override
  String get macSearchHint => 'Aliment ou code-barres';

  @override
  String get macSearchEmpty =>
      'Recherchez dans Open Food Facts ou saisissez un code-barres.\nLes aliments que vous enregistrez apparaîtront ici.';

  @override
  String get macBarcodeTitle => 'Saisir un code-barres';

  @override
  String get macBarcodeHint => 'Chiffres sous les barres';

  @override
  String get macBarcodeBody =>
      'Tapez les chiffres sous les barres, puis appuyez sur Entrée. Un lecteur USB fonctionne aussi.';

  @override
  String get macBarcodeInvalid =>
      'Un code-barres compte 8, 12, 13 ou 14 chiffres. Vérifiez le numéro et réessayez.';

  @override
  String macBarcodeKept(String code) {
    return 'La prochaine fois que vous saisirez $code, cet aliment s\'affichera.';
  }

  @override
  String get macChoose => 'Choisir';

  @override
  String get macAddAgain => 'Comme la dernière fois';

  @override
  String get macBack => 'Retour';

  @override
  String macMoveTo(String meal) {
    return 'Déplacer vers $meal';
  }

  @override
  String macShowAll(int count) {
    return 'Tout afficher ($count)';
  }

  @override
  String get macNoRecipes =>
      'Aucune recette pour l\'instant. Composez ce que vous cuisinez souvent et enregistrez-le comme un seul aliment.';

  @override
  String get macWelcome =>
      'Comptage des calories rapide et épuré.\nToute votre journée dans une fenêtre. Sans superflu.';

  @override
  String get macSubsRenew =>
      'Les abonnements se renouvellent automatiquement. Annulez à tout moment dans l\'App Store.';

  @override
  String get macAppearanceSub => 'Comme votre Mac, ou choisissez un style.';

  @override
  String get macReminderBody => 'Cliquez pour l\'ajouter à votre journal.';

  @override
  String get macRemindersOff =>
      'Les notifications de PlateSimple sont désactivées. Activez-les dans Réglages Système pour recevoir des rappels.';

  @override
  String get macOpenSystemSettings => 'Ouvrir Réglages Système';

  @override
  String get macPremiumEverywhere =>
      'Un seul abonnement pour votre iPhone, votre iPad et votre Mac.';

  @override
  String get macManageSubscription => 'Gérer l\'abonnement';

  @override
  String get macExportSaved => 'Export enregistré';

  @override
  String get macExportFailed =>
      'L\'enregistrement de l\'export a échoué. Réessayez.';

  @override
  String get macSaveHere => 'Enregistrer ici';

  @override
  String macTrialDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours gratuits',
      one: '1 jour gratuit',
    );
    return '$_temp0';
  }

  @override
  String get macUnsavedTitle => 'Fermer sans enregistrer ?';

  @override
  String get macUnsavedBody => 'Ce que vous avez saisi ici sera perdu.';

  @override
  String get macDontSave => 'Ne pas enregistrer';
}
