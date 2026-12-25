// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'PlateSimple';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get update => 'Update';

  @override
  String get reset => 'Reset';

  @override
  String get remove => 'Remove';

  @override
  String get edit => 'Edit';

  @override
  String get add => 'Add';

  @override
  String get logAction => 'Log';

  @override
  String get getStarted => 'Get started';

  @override
  String get continueLabel => 'Continue';

  @override
  String get letsGo => 'Let\'s go!';

  @override
  String get skipForNow => 'Skip for now';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get tryAgain => 'Try again';

  @override
  String get navToday => 'Today';

  @override
  String get navHistory => 'History';

  @override
  String get navGoals => 'Goals';

  @override
  String get macroCalories => 'Calories';

  @override
  String get macroProtein => 'Protein';

  @override
  String get macroCarbs => 'Carbs';

  @override
  String get macroFat => 'Fat';

  @override
  String get fieldCalories => 'Calories';

  @override
  String get fieldProtein => 'Protein';

  @override
  String get fieldCarbohydrates => 'Carbohydrates';

  @override
  String get fieldFat => 'Fat';

  @override
  String get fieldDailyCalories => 'Daily calories';

  @override
  String get fieldProteinPct => 'Protein %';

  @override
  String get fieldCarbsPct => 'Carbohydrates %';

  @override
  String get fieldFatPct => 'Fat %';

  @override
  String get calculatedCalories => 'Calculated calories';

  @override
  String get goalModeManual => 'Manual';

  @override
  String get goalModePercent => '% → Macros';

  @override
  String get goalModeMacros => 'Macros → kcal';

  @override
  String get goalModeManualDesc =>
      'Enter your calories and macro grams directly.';

  @override
  String get goalModePercentDesc =>
      'Enter total calories and the % split — grams are calculated live.';

  @override
  String get goalModeMacrosDesc =>
      'Enter your macro grams — total calories are calculated live.';

  @override
  String get pctTotalOk => 'Percentages add up to 100% ✓';

  @override
  String pctTotalOff(int sum) {
    return 'Percentages add up to $sum% (should be 100%)';
  }

  @override
  String pctHintProtein(int grams) {
    return '  → $grams g protein';
  }

  @override
  String pctHintCarbs(int grams) {
    return '  → $grams g carbs';
  }

  @override
  String pctHintFat(int grams) {
    return '  → $grams g fat';
  }

  @override
  String get welcomeTitle => 'Welcome to PlateSimple';

  @override
  String get welcomeSubtitle =>
      'Fast, clean calorie tracking.\nFree barcode scanning. No clutter.';

  @override
  String get onbSetGoalsTitle => 'Set your daily goals';

  @override
  String get onbSetGoalsSubtitle => 'You can change these anytime in Goals.';

  @override
  String get onbStayOnTrackTitle => 'Stay on track';

  @override
  String get onbStayOnTrackBody =>
      'Allow notifications so we can remind you to log meals and keep your streak alive.';

  @override
  String get goalsDailyTargets => 'Daily nutrition targets';

  @override
  String get goalsChooseHow => 'Choose how you want to set your goals.';

  @override
  String get goalsCalcTdee => 'Calculate with TDEE / BMI';

  @override
  String get goalsSaveBtn => 'Save goals';

  @override
  String get goalsSavedSnack => 'Goals saved!';

  @override
  String get waterTrackingTitle => 'Water tracking';

  @override
  String get waterTrackingSubtitle =>
      'Track your daily water intake on the home screen.';

  @override
  String get waterShowTracker => 'Show water tracker';

  @override
  String get waterShowTrackerSub => 'Displays water card on Today screen';

  @override
  String get waterDailyGoal => 'Daily goal';

  @override
  String get waterGlassesUnit => 'glasses';

  @override
  String get water => 'Water';

  @override
  String waterCount(int glasses, int goal) {
    return '$glasses / $goal glasses';
  }

  @override
  String get resetWaterTitle => 'Reset water?';

  @override
  String get resetWaterBody => 'Set today\'s water count back to 0?';

  @override
  String get reminderTitle => 'Daily reminder';

  @override
  String get reminderSubtitle => 'Get a daily nudge to log your meals.';

  @override
  String get reminderEnable => 'Enable reminder';

  @override
  String get reminderEnableSub => 'Sends a daily notification';

  @override
  String get reminderTimeLabel => 'Reminder time';

  @override
  String get feedbackTitle => 'Feedback';

  @override
  String get feedbackBody =>
      'I\'m a solo developer and your feedback helps make PlateSimple better. Takes less than a minute!';

  @override
  String get feedbackShare => 'Share feedback';

  @override
  String get rateApp => 'Rate PlateSimple';

  @override
  String get rateAppSub => 'A review helps others find PlateSimple';

  @override
  String get dataExportTitle => 'Backup and export';

  @override
  String get dataExportSubtitle =>
      'Your data stays on this device. Keep a copy somewhere safe.';

  @override
  String get exportCsv => 'Export as CSV';

  @override
  String get exportCsvSub => 'Spreadsheet-compatible format';

  @override
  String get aboutTitle => 'About PlateSimple';

  @override
  String get moreFromZiba => 'More from ZiBa';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get foodDataCredit =>
      'Food data provided by Open Food Facts (openfoodfacts.org) — open database, open data, made by everyone.';

  @override
  String get premiumBannerUpgradeTitle => 'Upgrade to Premium';

  @override
  String get premiumBannerMemberTitle => 'You\'re a Premium member';

  @override
  String get premiumBannerUpgradeSub =>
      'Weekly insights · Weight trend · Health sync · No ads';

  @override
  String get premiumBannerMemberSub =>
      'Weekly insights · Weight trend · Health sync · No ads';

  @override
  String get tdeeTitle => 'TDEE Calculator';

  @override
  String get tdeeSubtitle =>
      'Enter your stats to calculate Total Daily Energy Expenditure and auto-set your calorie goal.';

  @override
  String get sexMale => 'Male';

  @override
  String get sexFemale => 'Female';

  @override
  String get fieldAge => 'Age';

  @override
  String get fieldHeight => 'Height';

  @override
  String get fieldWeight => 'Weight';

  @override
  String get unitYears => 'years';

  @override
  String get activityLevelLabel => 'Activity level';

  @override
  String get goalLabel => 'Goal';

  @override
  String get calculate => 'Calculate';

  @override
  String get tdeeInvalid => 'Please enter valid values for all fields.';

  @override
  String get yourResults => 'Your Results';

  @override
  String get bmrLabel => 'BMR (base metabolic rate)';

  @override
  String get tdeeMaintenance => 'TDEE (maintenance)';

  @override
  String get tdeeNoteUnderweight =>
      'Your weight is already on the low side, so this goal keeps it steady instead of lowering it.';

  @override
  String get tdeeNoteMinor =>
      'You\'re still growing, so this goal covers what you need instead of cutting calories.';

  @override
  String get bmiLabel => 'BMI';

  @override
  String get suggestedGoals => 'Suggested goals';

  @override
  String get applyGoals => 'Apply these goals';

  @override
  String get tdeeAppliedSnack => 'Goals updated from TDEE calculator!';

  @override
  String get activitySedentary => 'Sedentary (little or no exercise)';

  @override
  String get activityLight => 'Lightly active (1–3 days/week)';

  @override
  String get activityModerate => 'Moderately active (3–5 days/week)';

  @override
  String get activityVery => 'Very active (6–7 days/week)';

  @override
  String get activityExtra => 'Extra active (physical job + training)';

  @override
  String get goalLose => 'Lose weight';

  @override
  String get goalMaintain => 'Maintain weight';

  @override
  String get goalGain => 'Gain weight';

  @override
  String get bmiUnderweight => 'Underweight';

  @override
  String get bmiNormal => 'Normal weight';

  @override
  String get bmiOverweight => 'Overweight';

  @override
  String get bmiObese => 'Obese';

  @override
  String get todayShareTooltip => 'Share your day';

  @override
  String get todayCopyTooltip => 'Copy yesterday\'s meals';

  @override
  String get logFood => 'Log food';

  @override
  String get emptyTodayTitle => 'Nothing logged yet today';

  @override
  String get emptyTodayBody =>
      'Log your first meal to start tracking calories and macros.';

  @override
  String get copyYesterdayTitle => 'Copy yesterday?';

  @override
  String copyYesterdayBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copy $count items from yesterday to today?',
      one: 'Copy 1 item from yesterday to today?',
    );
    return '$_temp0';
  }

  @override
  String get copyYesterdayNone => 'No entries logged yesterday.';

  @override
  String get copyAction => 'Copy';

  @override
  String copiedSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copied $count items from yesterday.',
      one: 'Copied 1 item from yesterday.',
    );
    return '$_temp0';
  }

  @override
  String get kcalEaten => 'kcal eaten';

  @override
  String get netKcal => 'net kcal';

  @override
  String kcalLeft(int n) {
    return '$n left';
  }

  @override
  String kcalOver(int n) {
    return '$n over';
  }

  @override
  String kcalBurnedLine(int n) {
    return '−$n burned';
  }

  @override
  String get bodyWeight => 'Body weight';

  @override
  String get notLoggedToday => 'Not logged today';

  @override
  String get logWeight => 'Log weight';

  @override
  String get weightInvalid => 'Enter a valid weight.';

  @override
  String weightSubtitleToday(String kg) {
    return '$kg  ·  logged today';
  }

  @override
  String weightSubtitleDate(String kg, String date) {
    return '$kg  ·  logged $date';
  }

  @override
  String get healthSync => 'Health sync';

  @override
  String get healthConnectApple =>
      'Connect Apple Health to import calories burned and sync your nutrition.';

  @override
  String get healthConnectGoogle =>
      'Connect Google Health Connect to import calories burned and sync your nutrition.';

  @override
  String get connectHealth => 'Connect Health';

  @override
  String get healthDeniedIos =>
      'Open Settings → Privacy & Security → Health → PlateSimple to grant access.';

  @override
  String get healthDeniedAndroid =>
      'Open Health Connect and grant PlateSimple permissions.';

  @override
  String get statSteps => 'Steps';

  @override
  String get statBurned => 'Burned';

  @override
  String get syncNutrition => 'Sync nutrition to Health';

  @override
  String get healthSynced => 'Nutrition synced to Health!';

  @override
  String get healthWriteFailed => 'Could not write to Health.';

  @override
  String get healthNotGranted =>
      'Health access not granted. Check permissions.';

  @override
  String get activity => 'Activity';

  @override
  String get noActivityToday => 'No activity logged today.';

  @override
  String get addActivity => 'Add activity';

  @override
  String get logActivityTitle => 'Log activity';

  @override
  String get presets => 'Presets';

  @override
  String get manual => 'Manual';

  @override
  String get activityNameLabel => 'Activity name';

  @override
  String get activityNameHint => 'e.g. Soccer, Dancing…';

  @override
  String get caloriesBurnedLabel => 'Calories burned';

  @override
  String get durationLabel => 'Duration';

  @override
  String estimatedBurned(int n) {
    return 'Estimated: ~$n kcal burned';
  }

  @override
  String get enterValidDuration => 'Enter a valid duration.';

  @override
  String get enterCaloriesBurned => 'Enter calories burned.';

  @override
  String get selectActivityFirst => 'Select an activity first.';

  @override
  String get customActivity => 'Custom activity';

  @override
  String get actWalking => 'Walking';

  @override
  String get actRunning => 'Running';

  @override
  String get actCycling => 'Cycling';

  @override
  String get actSwimming => 'Swimming';

  @override
  String get actWeightTraining => 'Weight training';

  @override
  String get actYoga => 'Yoga';

  @override
  String get actHIIT => 'HIIT';

  @override
  String get actHiking => 'Hiking';

  @override
  String get mealBreakfast => 'Breakfast';

  @override
  String get mealLunch => 'Lunch';

  @override
  String get mealDinner => 'Dinner';

  @override
  String get mealSnack => 'Snack';

  @override
  String get deleteEntryTitle => 'Delete entry?';

  @override
  String deleteEntryBody(String name, String meal) {
    return 'Remove \"$name\" from $meal?';
  }

  @override
  String get tapToEdit => 'tap to edit';

  @override
  String get servingSizeLabel => 'Serving size';

  @override
  String get addFoodTitle => 'Add food';

  @override
  String get pickIngredientTitle => 'Pick ingredient';

  @override
  String get tabSearch => 'Search';

  @override
  String get tabRecentFav => 'Recent & Favourites';

  @override
  String get tabRecipes => 'Recipes';

  @override
  String get tabMyFoods => 'My Foods';

  @override
  String get searchHint => 'Search foods…';

  @override
  String get scanTooltip => 'Scan barcode';

  @override
  String get createCustomFood => 'Create custom food';

  @override
  String get sectionFavourites => 'Favourites ⭐';

  @override
  String get sectionRecent => 'Recent';

  @override
  String get noFoodsYet => 'No foods yet.';

  @override
  String get unlockScannerTitle => 'Unlock barcode scanner';

  @override
  String get unlockScannerBody =>
      'Watch a short ad to unlock the barcode scanner for the rest of the day.';

  @override
  String get watchAd => 'Watch ad';

  @override
  String get adUnavailable =>
      'Ad unavailable right now. Try again in a moment.';

  @override
  String get productNotFound => 'Product not found in database.';

  @override
  String get createNewRecipe => 'Create new recipe';

  @override
  String get noRecipesYet =>
      'No recipes yet.\nTap \"Create new recipe\" to start.';

  @override
  String recipePerServing(int kcal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servings',
      one: '1 serving',
    );
    return '$kcal kcal/serving  ·  $_temp0';
  }

  @override
  String recipeKcalPerServing(int kcal) {
    return '$kcal kcal per serving';
  }

  @override
  String get servingsToLog => 'Servings to log';

  @override
  String get createRecipeTitle => 'Create recipe';

  @override
  String get editRecipeTitle => 'Edit recipe';

  @override
  String get recipeNameLabel => 'Recipe name';

  @override
  String get recipeNameRequired => 'Recipe name is required.';

  @override
  String get recipeDescLabel => 'Description (optional)';

  @override
  String get servingsLabel => 'Servings';

  @override
  String get ingredients => 'Ingredients';

  @override
  String get addAtLeastOne => 'Add at least one ingredient.';

  @override
  String get noIngredientsYet => 'No ingredients yet.';

  @override
  String get nutritionSummary => 'Nutrition summary';

  @override
  String get total => 'Total';

  @override
  String get perServing => 'Per serving';

  @override
  String perServingCount(int count) {
    return 'Per serving ($count servings)';
  }

  @override
  String get createCustomFoodTitle => 'Create custom food';

  @override
  String get foodDetailsSection => 'Food details';

  @override
  String get valuesPer100 => 'Values are per 100 g / 100 ml.';

  @override
  String get foodNameLabel => 'Food name';

  @override
  String get brandOptional => 'Brand (optional)';

  @override
  String get nutritionPer100 => 'Nutrition per 100 g';

  @override
  String get fieldRequired => 'Required';

  @override
  String get enterValidNumber => 'Enter a valid number';

  @override
  String get saveAndLog => 'Save & log serving';

  @override
  String get removeFavourite => 'Remove favourite';

  @override
  String get addToFavourites => 'Add to favourites';

  @override
  String get servingSizeG => 'Serving size (g)';

  @override
  String get unitGram => 'Gram';

  @override
  String get unitTablespoon => 'Tablespoon';

  @override
  String get unitTeaspoon => 'Teaspoon';

  @override
  String get unitCup => 'Cup';

  @override
  String get unitPiece => 'Piece';

  @override
  String approxGrams(int grams) {
    return '≈ $grams g';
  }

  @override
  String get addToLabel => 'Add to';

  @override
  String addToMeal(String meal) {
    return 'Add to $meal';
  }

  @override
  String get scanBarcodeTitle => 'Scan barcode';

  @override
  String get historyTitle => 'History';

  @override
  String get noLoggedDays => 'No logged days yet.';

  @override
  String get noEntriesThatDay => 'No foods logged on this day.';

  @override
  String get today => 'Today';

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
  String get weeklyInsights => 'Weekly Insights';

  @override
  String get premiumFeature => 'Premium feature';

  @override
  String get upgradeToPremium => 'Upgrade to Premium';

  @override
  String get sevenDayAverage => '7-Day Average';

  @override
  String kcalAvg(int n) {
    return '$n kcal avg';
  }

  @override
  String get kcalAvgEmpty => '— kcal avg';

  @override
  String get weightTrend => 'Weight trend';

  @override
  String get prevMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get shareDayTitle => 'Share your day';

  @override
  String dayStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get goalHit => 'Goal hit!';

  @override
  String ofGoal(int n) {
    return 'of $n goal';
  }

  @override
  String get trackedWith => 'tracked with PlateSimple';

  @override
  String get preparing => 'Preparing…';

  @override
  String get share => 'Share';

  @override
  String shareText(String url) {
    return 'My nutrition today — tracked with PlateSimple 🥗\n$url';
  }

  @override
  String get premiumTitle => 'PlateSimple Premium';

  @override
  String get premiumSubtitle =>
      'Weekly insights · Weight trend · Health sync · No ads';

  @override
  String get featInsightsTitle => '7-day weekly insights';

  @override
  String get featInsightsSub =>
      'See your calorie sparkline and 7-day average at a glance.';

  @override
  String get featAdFreeTitle => 'Ad-free experience';

  @override
  String get featAdFreeSub => 'No interstitial ads, no rewarded ads. Ever.';

  @override
  String get featSupportTitle => 'Support a solo developer';

  @override
  String get featSupportSub =>
      'PlateSimple is built and maintained by one person. Your subscription keeps it going.';

  @override
  String get loadPricingError =>
      'Could not load pricing.\nCheck your connection and try again.';

  @override
  String get choosePlan => 'Choose a plan';

  @override
  String get alreadyPremium => 'You\'re already Premium ✓';

  @override
  String get subscribe => 'Subscribe';

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfUse => 'Terms of Use';

  @override
  String get subsRenew =>
      'Subscriptions renew automatically. Cancel anytime in your device settings.';

  @override
  String get premiumRestored => 'Premium restored successfully!';

  @override
  String get noSubFound => 'No active subscription found.';

  @override
  String get paymentPending =>
      'Payment pending. Premium unlocks automatically once it\'s paid.';

  @override
  String get planYearly => 'Yearly';

  @override
  String get planMonthly => 'Monthly';

  @override
  String get bestValue => 'BEST VALUE';

  @override
  String get billedYearly => 'Billed once per year';

  @override
  String get billedMonthly => 'Billed monthly';

  @override
  String get freeTrial => 'Free trial';

  @override
  String get legendUnder => 'Under';

  @override
  String get legendOnTarget => 'On target';

  @override
  String get legendOver => 'Over';

  @override
  String get notifTitle => 'Time to log your meals 🥗';

  @override
  String get notifBody => 'Keep your streak going — log what you ate today!';

  @override
  String get notifChannelName => 'Daily Reminders';

  @override
  String get notifChannelDesc => 'Reminds you to log your meals each day';

  @override
  String get servingOne => '1 serving';

  @override
  String servingMany(String count) {
    return '$count servings';
  }

  @override
  String get gramsPerServingLabel => 'Serving size (g)';

  @override
  String get gramsPerServingHint =>
      'Optional. Lets amounts show as servings, e.g. 100 g (2 servings).';

  @override
  String get unlockWithAdToday => 'Watch an ad to see it today';

  @override
  String get unlockedForToday => 'Unlocked for today';

  @override
  String get unlockAdUnavailable =>
      'No video available right now. Try again in a moment.';

  @override
  String get retry => 'Retry';

  @override
  String get sectionYourFoods => 'Your foods';

  @override
  String get sectionOpenFoodFacts => 'Open Food Facts';

  @override
  String get searchCachedLabel => 'Saved results';

  @override
  String get searchOfflineCached => 'Offline · saved results';

  @override
  String get searchTypeMore => 'Searching Open Food Facts as you type…';

  @override
  String get searchEmptyPrompt =>
      'Search Open Food Facts or scan a barcode.\nFoods you log will show up here.';

  @override
  String noMatchFor(String query) {
    return 'No match for \"$query\"';
  }

  @override
  String get noMatchHint =>
      'Add it yourself — it takes a few seconds and it\'s yours to reuse.';

  @override
  String get addAsCustomFood => 'Add as custom food';

  @override
  String get quickAddCalories => 'Quick add calories';

  @override
  String get quickAddTitle => 'Quick add';

  @override
  String get quickAddNameLabel => 'Name (optional)';

  @override
  String get optionalMacros => 'Macros (optional)';

  @override
  String get weightUnitTitle => 'Weight unit';

  @override
  String get weightUnitSub => 'For logging and the trend chart.';

  @override
  String get goalsWeightSubtitle =>
      'Log a weigh-in here or from Today. The trend chart is under History.';

  @override
  String weightTrendDays(int n) {
    return '$n days';
  }

  @override
  String weightTrendChange(String delta, int days) {
    return '$delta over $days days';
  }

  @override
  String get weightTrendNoChange =>
      'Log again in a few days to see the change.';

  @override
  String get weightTrendNeedMore =>
      'Log your weight a couple more times and the trend will show here.';

  @override
  String get weightTrendTeaserSub =>
      '30- and 90-day chart with a 7-day average that smooths out daily swings.';

  @override
  String get weightTrendLoggedLegend => 'Logged';

  @override
  String get weightTrendAverageLegend => '7-day average';

  @override
  String get healthSyncSettingApple => 'Sync with Apple Health';

  @override
  String get healthSyncSettingGoogle => 'Sync with Health Connect';

  @override
  String get healthSyncSettingSubtitle =>
      'Keep your health app in step with what you log here.';

  @override
  String get healthSyncExplainApple =>
      'When on, PlateSimple writes the calories, macros and weight you log to Apple Health, and reads your steps, active calories and weight from it. You choose exactly what to allow in the Health prompt. Nothing is sent anywhere else.';

  @override
  String get healthSyncExplainGoogle =>
      'When on, PlateSimple writes the calories, macros and weight you log to Health Connect, and reads your active calories and weight from it. You choose exactly what to allow in the Health Connect prompt. Nothing is sent anywhere else.';

  @override
  String get healthSyncPremiumOnly => 'Health sync is part of Premium.';

  @override
  String get healthSyncTeaserSub =>
      'Send what you log to Apple Health or Health Connect, and bring steps and weight back.';

  @override
  String get statWeight => 'Weight';

  @override
  String get healthWeightImported => 'Weight from Health added to your log.';

  @override
  String healthAddWeightToLog(String weight) {
    return 'Add $weight to log';
  }

  @override
  String get featWeightTrendTitle => 'Weight trend';

  @override
  String get featWeightTrendSub =>
      '30- and 90-day chart with a 7-day average and your change over the period.';

  @override
  String get featHealthSyncTitle => 'Health sync';

  @override
  String get featHealthSyncSub =>
      'Logged calories and weight go to Apple Health or Health Connect; steps and weight come back.';

  @override
  String get privacyOptions => 'Privacy options';

  @override
  String get privacyOptionsSubtitle =>
      'Change your consent for personalised ads';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get appearanceSubtitle =>
      'Follow your phone\'s setting or pick a look.';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get goalReachedToast => 'Right on target today. Nicely done!';

  @override
  String get waterGoalToast => 'Water goal reached. Cheers!';

  @override
  String foodLoggedToast(String food, String meal) {
    return '$food added to $meal';
  }

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get searchStartTitle => 'What\'s on your plate?';

  @override
  String get mealEmptyHint => 'Nothing yet';

  @override
  String get scanHint => 'Line up the barcode inside the frame';

  @override
  String get torchTooltip => 'Flashlight';

  @override
  String get waterAddGlass => 'Add a glass';

  @override
  String get waterRemoveGlass => 'Remove a glass';

  @override
  String get premiumTag => 'Premium';

  @override
  String get adNotReadyTitle => 'No video right now';

  @override
  String get adNotReadyPremiumHint =>
      'Premium unlocks this for good, with no ads.';

  @override
  String get shareFailed => 'Couldn\'t share right now. Please try again.';

  @override
  String get reminderPermissionDenied =>
      'Notifications are off for PlateSimple. Turn them on in Settings to get reminders.';

  @override
  String get privacyPolicySubtitle => 'How PlateSimple handles your data';

  @override
  String get foodSearchUnreachable =>
      'Couldn\'t reach the food database. Check your connection and try again.';

  @override
  String get unitServing => 'Serving';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get undo => 'Undo';

  @override
  String get chooseDay => 'Choose a day';

  @override
  String get sameAsYesterday => 'Same as yesterday';

  @override
  String get copyToToday => 'Copy to today';

  @override
  String copiedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items copied to today.',
      one: '1 item copied to today.',
    );
    return '$_temp0';
  }

  @override
  String get productWithoutCalories =>
      'This product has no calories in the database. Copy them from the pack.';

  @override
  String get recipeWithoutWeight =>
      'The ingredients of this recipe have no weight yet. Edit the recipe first.';

  @override
  String get backupCreate => 'Back up everything';

  @override
  String get backupCreateSub =>
      'One file with your diary, foods, recipes and settings';

  @override
  String get backupSubject => 'PlateSimple backup';

  @override
  String get backupSaveHere => 'Save on this device';

  @override
  String get backupSend => 'Send to another app';

  @override
  String get backupSaved => 'Backup saved';

  @override
  String get backupNotSaved => 'Couldn\'t save the backup. Please try again.';

  @override
  String get backupRestore => 'Restore a backup';

  @override
  String get backupRestoreSub => 'Choose a file you saved earlier';

  @override
  String get restoreTitle => 'Restore this backup?';

  @override
  String restoreMadeOn(String date) {
    return 'Made on $date';
  }

  @override
  String get restoreNote =>
      'New items are added. What is already on this device stays as it is.';

  @override
  String get restoreDiary => 'Diary entries';

  @override
  String get restoreHere => 'Already on this device';

  @override
  String get restoreSettings => 'Goals and settings';

  @override
  String get restoreSettingsSub =>
      'Replaces your goals, units, reminder and appearance';

  @override
  String restoreUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items can\'t be read and are left out.',
      one: '1 item can\'t be read and is left out.',
    );
    return '$_temp0';
  }

  @override
  String get restoreAllHere =>
      'Everything in this backup is already on this device.';

  @override
  String get restoreButton => 'Restore';

  @override
  String get restoreDone => 'Backup restored';

  @override
  String get restoreNotABackup => 'This file isn\'t a PlateSimple backup.';

  @override
  String get restoreTooNew =>
      'This backup was made by a newer version of PlateSimple. Update the app first.';

  @override
  String get restoreFavourites => 'Favourites';

  @override
  String get targetWeight => 'Target weight';

  @override
  String get targetWeightSub =>
      'Pick a weight to work towards and see when you\'ll get there.';

  @override
  String get targetWeightNeeds =>
      'Your age, height and activity are needed to plan this safely.';

  @override
  String get targetWeightNow => 'Your weight now';

  @override
  String get targetWeightPace => 'Change per week';

  @override
  String targetWeightToGo(String weight) {
    return '$weight to go';
  }

  @override
  String targetWeightAround(String date) {
    return 'Around $date';
  }

  @override
  String get targetWeightSteady => 'Holding steady';

  @override
  String kcalADay(int kcal) {
    return '$kcal kcal a day';
  }

  @override
  String get targetWeightUseGoal => 'Use as my daily goal';

  @override
  String targetWeightGoalNow(int kcal) {
    return 'Your daily goal is $kcal kcal at the moment.';
  }

  @override
  String targetWeightTooLow(String weight) {
    return 'That\'s below a healthy weight for your height. Choose $weight or more.';
  }

  @override
  String get targetWeightMinor =>
      'You\'re still growing, so PlateSimple doesn\'t plan weight loss for you. If your weight worries you, talk to a doctor.';

  @override
  String get targetWeightLimited =>
      'Eating less than this isn\'t healthy, so it goes slower than the pace you chose. Moving more helps.';

  @override
  String get targetWeightRemoved => 'Target weight removed';

  @override
  String get targetWeightReached => 'You\'ve reached your target weight!';

  @override
  String get targetWeightKeep => 'Keep this weight';

  @override
  String get targetWeightNew => 'New target';

  @override
  String get adaptiveGoal => 'Adaptive goal';

  @override
  String get adaptiveGoalSub =>
      'Learns what you really burn from your meals and weigh-ins, and checks your daily goal every week.';

  @override
  String adaptiveMeals(int count, int needed) {
    return '$count of $needed days with all your meals';
  }

  @override
  String adaptiveWeighIns(int count, int needed) {
    return '$count of $needed weigh-ins';
  }

  @override
  String get adaptiveMeasuring =>
      'Log all your meals and weigh yourself a few times. After two weeks PlateSimple can tell what you really burn.';

  @override
  String adaptiveBurns(int kcal) {
    return 'You burn about $kcal kcal a day, not counting logged exercise.';
  }

  @override
  String adaptiveChange(String change) {
    return 'Your weight: $change per week.';
  }

  @override
  String adaptiveNewGoal(int kcal) {
    return 'New daily goal: $kcal kcal';
  }

  @override
  String get adaptiveUse => 'Use this goal';

  @override
  String get notNow => 'Not now';

  @override
  String get adaptiveFits => 'Your daily goal still fits.';

  @override
  String adaptiveNextCheck(String date) {
    return 'Next check: $date';
  }

  @override
  String adaptiveDueSub(int kcal) {
    return 'Your last weeks show that $kcal kcal a day suits you better.';
  }

  @override
  String get nutrientFiber => 'Fibre';

  @override
  String get nutrientSugar => 'Sugar';

  @override
  String get nutrientSaturatedFat => 'Saturated fat';

  @override
  String get nutrientSalt => 'Salt';

  @override
  String get nutrientsTitle => 'Fibre, sugar and salt';

  @override
  String get nutrientsSub =>
      'See how much fibre, sugar, saturated fat and salt your day adds up to.';

  @override
  String nutrientAtLeast(String grams) {
    return 'at least $grams g';
  }

  @override
  String nutrientAtMost(String grams) {
    return 'at most $grams g';
  }

  @override
  String get nutrientUnknown => 'unknown';

  @override
  String nutrientsKnown(int known, int total) {
    return 'Stated for $known of $total foods. The real total can be higher.';
  }

  @override
  String get nutrientsNoneKnown =>
      'The foods of this day don\'t state these values.';

  @override
  String get nutrientsReference =>
      'The daily amounts are the usual ones for an average adult.';

  @override
  String get moreFromLabel => 'More from the label';

  @override
  String get moreFromLabelHint =>
      'Optional. Leave empty what the label doesn\'t say.';

  @override
  String get sugarAboveCarbs =>
      'Sugar is part of the carbohydrates, so it can\'t be more.';

  @override
  String get saturatedAboveFat =>
      'Saturated fat is part of the fat, so it can\'t be more.';

  @override
  String get editFoodTitle => 'Edit food';

  @override
  String get deleteFoodTitle => 'Delete this food?';

  @override
  String get deleteFoodBody => 'What you logged with it stays in your diary.';

  @override
  String get foodSaved => 'Food saved';

  @override
  String barcodeKept(String code) {
    return 'Next time you scan $code, this food comes up.';
  }

  @override
  String get adaptiveMealsMissing =>
      'Your diary adds up to less than a body needs, so some meals are probably missing. Log everything you eat and drink, and your real number will follow.';

  @override
  String get mealRemindersTitle => 'Meal reminders';

  @override
  String get mealRemindersSub => 'Only when you haven\'t logged the meal yet';

  @override
  String get mealRemindersNote =>
      'A meal that is already in your diary stays quiet. If you don\'t open the app for two weeks, the reminders stop by themselves.';

  @override
  String get mealReminderBreakfast => 'What did you have for breakfast?';

  @override
  String get mealReminderLunch => 'What did you have for lunch?';

  @override
  String get mealReminderDinner => 'What did you have for dinner?';

  @override
  String get mealReminderBody => 'Tap to add it to your diary.';

  @override
  String mealReminderTime(String meal) {
    return '$meal: time';
  }

  @override
  String get fastingTitle => 'Fasting';

  @override
  String get fastingSub =>
      'A timer for the hours between dinner and your next meal.';

  @override
  String get fastingShow => 'Show fasting timer';

  @override
  String get fastingShowSub => 'A card on the Today screen';

  @override
  String get fastingNoteTitle => 'Fasting isn\'t for everyone';

  @override
  String get fastingNote =>
      'Don\'t fast if you are pregnant or breastfeeding, or if you have or have had an eating disorder. With diabetes, another condition or regular medicine, ask your doctor first. Stop when you feel unwell.';

  @override
  String get fastingTurnOn => 'Turn on';

  @override
  String get fastingForAdults =>
      'The fasting timer is for people of 18 and over.';

  @override
  String get fastingUnderweight =>
      'Your weight is below the healthy range for your height, so the fasting timer stays off.';

  @override
  String get fastingNotify => 'Tell me when I reach my goal';

  @override
  String fastHours(int hours) {
    return '$hours h';
  }

  @override
  String fastLength(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get fastStart => 'Start fast';

  @override
  String get fastEnd => 'End fast';

  @override
  String get fastStartedEarlier => 'I started earlier';

  @override
  String get fastEndedEarlier => 'I ate earlier';

  @override
  String get fastStarted => 'Started';

  @override
  String fastUntil(String hours, String time) {
    return 'Goal: $hours, until $time';
  }

  @override
  String fastReached(String hours) {
    return 'Goal of $hours reached. Eat when you like.';
  }

  @override
  String fastLast(String length) {
    return 'Last time: $length';
  }

  @override
  String get fastRecent => 'Your last fasts';

  @override
  String fastSaved(String length) {
    return 'Saved: $length';
  }

  @override
  String get fastTooShort => 'Stopped. Less than an hour isn\'t saved.';

  @override
  String fastForgotten(String day) {
    return 'Running since $day. When did you eat again?';
  }

  @override
  String fastFood(String time) {
    return 'You logged food at $time.';
  }

  @override
  String fastEndAt(String time) {
    return 'End at $time';
  }

  @override
  String get fastGoOn => 'Still fasting';

  @override
  String get fastNotYet => 'That time is still to come.';

  @override
  String get fastOverlap => 'Your last fast was still running then.';

  @override
  String fastNotifTitle(String hours) {
    return 'You\'ve fasted for $hours';
  }

  @override
  String get fastNotifBody =>
      'Goal reached. Eat when you like, and end your fast in the app.';

  @override
  String get fastDeleted => 'Fast deleted';

  @override
  String get sectionBasicFoods => 'Common foods';

  @override
  String get basicFoodsHint => 'Average values, also offline';

  @override
  String get reportTitle => 'Report';

  @override
  String get reportSub =>
      'Averages, meals, weekdays and the foods you log most, over 30 days, 3 months or a year.';

  @override
  String reportMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get reportPerDay => 'Average per day';

  @override
  String reportMore(String kcal) {
    return '$kcal kcal more than in the period before';
  }

  @override
  String reportLess(String kcal) {
    return '$kcal kcal less than in the period before';
  }

  @override
  String get reportSame => 'About the same as in the period before';

  @override
  String get reportLoggedDays => 'Days with food logged';

  @override
  String reportOnGoal(String goal) {
    return 'Days around your goal of $goal kcal';
  }

  @override
  String get reportByMeal => 'By meal';

  @override
  String get reportByWeekday => 'By weekday';

  @override
  String get reportFoods => 'What you log most';

  @override
  String get reportNote =>
      'Today isn\'t over yet, so it doesn\'t count. Days without food in your diary are left out.';

  @override
  String get reportEmptyTitle => 'Not enough days yet';

  @override
  String get reportEmptyBody =>
      'A report needs at least 3 days with food in your diary, not counting today.';

  @override
  String get macSettings => 'Settings';

  @override
  String get macPreviousDay => 'Previous day';

  @override
  String get macNextDay => 'Next day';

  @override
  String get macSearchHint => 'Search foods or type a barcode';

  @override
  String get macSearchEmpty =>
      'Search Open Food Facts or type a barcode.\nFoods you log will show up here.';

  @override
  String get macBarcodeTitle => 'Enter a barcode';

  @override
  String get macBarcodeHint => 'Digits under the bars';

  @override
  String get macBarcodeBody =>
      'Type the digits under the bars and press Return. A USB scanner works too.';

  @override
  String get macBarcodeInvalid =>
      'A barcode has 8, 12, 13 or 14 digits. Check the number and try again.';

  @override
  String macBarcodeKept(String code) {
    return 'Next time you enter $code, this food comes up.';
  }

  @override
  String get macChoose => 'Choose';

  @override
  String get macAddAgain => 'Add as last time';

  @override
  String get macBack => 'Back';

  @override
  String macMoveTo(String meal) {
    return 'Move to $meal';
  }

  @override
  String macShowAll(int count) {
    return 'Show all ($count)';
  }

  @override
  String get macNoRecipes =>
      'No recipes yet. Put together what you cook often and log it as one food.';

  @override
  String get macWelcome =>
      'Fast, clean calorie tracking.\nYour whole day in one window. No clutter.';

  @override
  String get macSubsRenew =>
      'Subscriptions renew automatically. Cancel anytime in the App Store.';

  @override
  String get macAppearanceSub => 'Follow your Mac\'s setting or pick a look.';

  @override
  String get macReminderBody => 'Click to add it to your diary.';

  @override
  String get macRemindersOff =>
      'Notifications are off for PlateSimple. Turn them on in System Settings to get reminders.';

  @override
  String get macOpenSystemSettings => 'Open System Settings';

  @override
  String get macPremiumEverywhere =>
      'One subscription for your iPhone, iPad and Mac.';

  @override
  String get macManageSubscription => 'Manage subscription';

  @override
  String get macExportSaved => 'Export saved';

  @override
  String get macExportFailed => 'Couldn\'t save the export. Please try again.';

  @override
  String get macSaveHere => 'Save here';

  @override
  String macTrialDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days free',
      one: '1 day free',
    );
    return '$_temp0';
  }

  @override
  String get macUnsavedTitle => 'Close without saving?';

  @override
  String get macUnsavedBody => 'What you entered here will be lost.';

  @override
  String get macDontSave => 'Don\'t save';
}
