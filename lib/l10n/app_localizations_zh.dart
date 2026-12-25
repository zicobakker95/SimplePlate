// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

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
  String get foodSearchUnreachable => '无法连接食品数据库。请检查网络连接后重试。';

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

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get appTitle => 'PlateSimple';

  @override
  String get cancel => '取消';

  @override
  String get save => '儲存';

  @override
  String get delete => '刪除';

  @override
  String get update => '更新';

  @override
  String get reset => '重設';

  @override
  String get remove => '移除';

  @override
  String get edit => '編輯';

  @override
  String get add => '新增';

  @override
  String get logAction => '記錄';

  @override
  String get getStarted => '開始使用';

  @override
  String get continueLabel => '繼續';

  @override
  String get letsGo => '出發吧！';

  @override
  String get skipForNow => '先跳過';

  @override
  String get openSettings => '開啟設定';

  @override
  String get tryAgain => '再試一次';

  @override
  String get navToday => '今天';

  @override
  String get navHistory => '紀錄';

  @override
  String get navGoals => '目標';

  @override
  String get macroCalories => '卡路里';

  @override
  String get macroProtein => '蛋白質';

  @override
  String get macroCarbs => '碳水';

  @override
  String get macroFat => '脂肪';

  @override
  String get fieldCalories => '卡路里';

  @override
  String get fieldProtein => '蛋白質';

  @override
  String get fieldCarbohydrates => '碳水化合物';

  @override
  String get fieldFat => '脂肪';

  @override
  String get fieldDailyCalories => '每日卡路里';

  @override
  String get fieldProteinPct => '蛋白質 %';

  @override
  String get fieldCarbsPct => '碳水化合物 %';

  @override
  String get fieldFatPct => '脂肪 %';

  @override
  String get calculatedCalories => '計算後的卡路里';

  @override
  String get goalModeManual => '手動';

  @override
  String get goalModePercent => '% → 營養素';

  @override
  String get goalModeMacros => '營養素 → kcal';

  @override
  String get goalModeManualDesc => '直接輸入卡路里與各營養素的公克數。';

  @override
  String get goalModePercentDesc => '輸入總卡路里與百分比分配，公克數會即時計算。';

  @override
  String get goalModeMacrosDesc => '輸入各營養素的公克數，總卡路里會即時計算。';

  @override
  String get pctTotalOk => '百分比總和為 100% ✓';

  @override
  String pctTotalOff(int sum) {
    return '百分比總和為 $sum%（應為 100%）';
  }

  @override
  String pctHintProtein(int grams) {
    return '  → $grams g 蛋白質';
  }

  @override
  String pctHintCarbs(int grams) {
    return '  → $grams g 碳水化合物';
  }

  @override
  String pctHintFat(int grams) {
    return '  → $grams g 脂肪';
  }

  @override
  String get welcomeTitle => '歡迎使用 PlateSimple';

  @override
  String get welcomeSubtitle => '快速、簡潔的卡路里記錄。\n免費掃描條碼，介面清爽不雜亂。';

  @override
  String get onbSetGoalsTitle => '設定每日目標';

  @override
  String get onbSetGoalsSubtitle => '之後隨時都可以在「目標」中修改。';

  @override
  String get onbStayOnTrackTitle => '保持節奏';

  @override
  String get onbStayOnTrackBody => '開啟通知，我們就能提醒你記錄餐點，讓連續天數不中斷。';

  @override
  String get goalsDailyTargets => '每日營養目標';

  @override
  String get goalsChooseHow => '選擇你想設定目標的方式。';

  @override
  String get goalsCalcTdee => '用 TDEE / BMI 計算';

  @override
  String get goalsSaveBtn => '儲存目標';

  @override
  String get goalsSavedSnack => '目標已儲存！';

  @override
  String get waterTrackingTitle => '飲水紀錄';

  @override
  String get waterTrackingSubtitle => '在主畫面記錄你每天的飲水量。';

  @override
  String get waterShowTracker => '顯示飲水紀錄';

  @override
  String get waterShowTrackerSub => '在「今天」畫面顯示飲水卡片';

  @override
  String get waterDailyGoal => '每日目標';

  @override
  String get waterGlassesUnit => '杯';

  @override
  String get water => '飲水';

  @override
  String waterCount(int glasses, int goal) {
    return '$glasses / $goal 杯';
  }

  @override
  String get resetWaterTitle => '重設飲水量？';

  @override
  String get resetWaterBody => '要將今天的飲水量重設為 0 嗎？';

  @override
  String get reminderTitle => '每日提醒';

  @override
  String get reminderSubtitle => '每天提醒你記錄餐點。';

  @override
  String get reminderEnable => '開啟提醒';

  @override
  String get reminderEnableSub => '每天發送一則通知';

  @override
  String get reminderTimeLabel => '提醒時間';

  @override
  String get feedbackTitle => '意見回饋';

  @override
  String get feedbackBody => '我是獨立開發者，你的意見能讓 PlateSimple 變得更好。只需不到一分鐘！';

  @override
  String get feedbackShare => '分享意見';

  @override
  String get rateApp => '為 PlateSimple 評分';

  @override
  String get rateAppSub => '一則評價能幫助更多人找到 PlateSimple';

  @override
  String get dataExportTitle => '備份與匯出';

  @override
  String get dataExportSubtitle => '你的資料都留在這台裝置上，請在安全的地方保留一份備份。';

  @override
  String get exportCsv => '匯出為 CSV';

  @override
  String get exportCsvSub => '可用試算表開啟的格式';

  @override
  String get aboutTitle => '關於 PlateSimple';

  @override
  String get moreFromZiba => '更多 ZiBa App';

  @override
  String appVersion(String version) {
    return '版本 $version';
  }

  @override
  String get foodDataCredit =>
      '食品資料由 Open Food Facts（openfoodfacts.org）提供，是大家共同建立的開放資料庫。';

  @override
  String get premiumBannerUpgradeTitle => '升級至 Premium';

  @override
  String get premiumBannerMemberTitle => '你是 Premium 會員';

  @override
  String get premiumBannerUpgradeSub => '每週分析 · 體重趨勢 · 健康資料同步 · 無廣告';

  @override
  String get premiumBannerMemberSub => '每週分析 · 體重趨勢 · 健康資料同步 · 無廣告';

  @override
  String get tdeeTitle => 'TDEE 計算機';

  @override
  String get tdeeSubtitle => '輸入你的身體資料，計算每日總能量消耗 (TDEE)，並自動設定卡路里目標。';

  @override
  String get sexMale => '男';

  @override
  String get sexFemale => '女';

  @override
  String get fieldAge => '年齡';

  @override
  String get fieldHeight => '身高';

  @override
  String get fieldWeight => '體重';

  @override
  String get unitYears => '歲';

  @override
  String get activityLevelLabel => '活動量';

  @override
  String get goalLabel => '目標';

  @override
  String get calculate => '計算';

  @override
  String get tdeeInvalid => '請在所有欄位輸入有效的數值。';

  @override
  String get yourResults => '你的結果';

  @override
  String get bmrLabel => 'BMR（基礎代謝率）';

  @override
  String get tdeeMaintenance => 'TDEE（維持體重）';

  @override
  String get tdeeNoteUnderweight => '你的體重已經偏低，因此這個目標會維持體重，而不是減重。';

  @override
  String get tdeeNoteMinor => '你還在成長階段，因此這個目標會滿足身體所需，而不是減少熱量。';

  @override
  String get bmiLabel => 'BMI';

  @override
  String get suggestedGoals => '建議目標';

  @override
  String get applyGoals => '套用這些目標';

  @override
  String get tdeeAppliedSnack => '已根據 TDEE 計算機更新目標！';

  @override
  String get activitySedentary => '久坐（幾乎不運動）';

  @override
  String get activityLight => '輕度活動（每週 1–3 天）';

  @override
  String get activityModerate => '中度活動（每週 3–5 天）';

  @override
  String get activityVery => '高度活動（每週 6–7 天）';

  @override
  String get activityExtra => '極高活動（體力工作＋訓練）';

  @override
  String get goalLose => '減重';

  @override
  String get goalMaintain => '維持體重';

  @override
  String get goalGain => '增重';

  @override
  String get bmiUnderweight => '體重過輕';

  @override
  String get bmiNormal => '正常體重';

  @override
  String get bmiOverweight => '體重過重';

  @override
  String get bmiObese => '肥胖';

  @override
  String get todayShareTooltip => '分享你的一天';

  @override
  String get todayCopyTooltip => '複製昨天的餐點';

  @override
  String get logFood => '記錄食物';

  @override
  String get emptyTodayTitle => '今天還沒有任何紀錄';

  @override
  String get emptyTodayBody => '記錄第一餐，開始追蹤卡路里與營養素。';

  @override
  String get copyYesterdayTitle => '複製昨天的紀錄？';

  @override
  String copyYesterdayBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '要將昨天的 $count 個項目複製到今天嗎？',
    );
    return '$_temp0';
  }

  @override
  String get copyYesterdayNone => '昨天沒有任何紀錄。';

  @override
  String get copyAction => '複製';

  @override
  String copiedSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已複製昨天的 $count 個項目。',
    );
    return '$_temp0';
  }

  @override
  String get kcalEaten => 'kcal 已攝取';

  @override
  String get netKcal => '淨 kcal';

  @override
  String kcalLeft(int n) {
    return '還剩 $n';
  }

  @override
  String kcalOver(int n) {
    return '超過 $n';
  }

  @override
  String kcalBurnedLine(int n) {
    return '−$n 已消耗';
  }

  @override
  String get bodyWeight => '體重';

  @override
  String get notLoggedToday => '今天尚未記錄';

  @override
  String get logWeight => '記錄體重';

  @override
  String get weightInvalid => '請輸入有效的體重。';

  @override
  String weightSubtitleToday(String kg) {
    return '$kg  ·  今天已記錄';
  }

  @override
  String weightSubtitleDate(String kg, String date) {
    return '$kg  ·  記錄於 $date';
  }

  @override
  String get healthSync => '健康資料同步';

  @override
  String get healthConnectApple => '連結 Apple 健康，即可匯入消耗的卡路里並同步你的營養資料。';

  @override
  String get healthConnectGoogle =>
      '連結 Google Health Connect，即可匯入消耗的卡路里並同步你的營養資料。';

  @override
  String get connectHealth => '連結健康資料';

  @override
  String get healthDeniedIos => '請前往「設定」→「隱私權與安全性」→「健康」→ PlateSimple 授予存取權限。';

  @override
  String get healthDeniedAndroid => '請開啟 Health Connect 並授予 PlateSimple 權限。';

  @override
  String get statSteps => '步數';

  @override
  String get statBurned => '已消耗';

  @override
  String get syncNutrition => '將營養資料同步至健康';

  @override
  String get healthSynced => '營養資料已同步至健康！';

  @override
  String get healthWriteFailed => '無法寫入健康資料。';

  @override
  String get healthNotGranted => '尚未授予健康資料存取權限，請檢查權限設定。';

  @override
  String get activity => '運動';

  @override
  String get noActivityToday => '今天沒有運動紀錄。';

  @override
  String get addActivity => '新增運動';

  @override
  String get logActivityTitle => '記錄運動';

  @override
  String get presets => '預設項目';

  @override
  String get manual => '手動';

  @override
  String get activityNameLabel => '運動名稱';

  @override
  String get activityNameHint => '例如：足球、跳舞…';

  @override
  String get caloriesBurnedLabel => '消耗的卡路里';

  @override
  String get durationLabel => '時間長度';

  @override
  String estimatedBurned(int n) {
    return '預估：約消耗 $n kcal';
  }

  @override
  String get enterValidDuration => '請輸入有效的時間長度。';

  @override
  String get enterCaloriesBurned => '請輸入消耗的卡路里。';

  @override
  String get selectActivityFirst => '請先選擇一項運動。';

  @override
  String get customActivity => '自訂運動';

  @override
  String get actWalking => '步行';

  @override
  String get actRunning => '跑步';

  @override
  String get actCycling => '騎腳踏車';

  @override
  String get actSwimming => '游泳';

  @override
  String get actWeightTraining => '重量訓練';

  @override
  String get actYoga => '瑜伽';

  @override
  String get actHIIT => 'HIIT';

  @override
  String get actHiking => '健行';

  @override
  String get mealBreakfast => '早餐';

  @override
  String get mealLunch => '午餐';

  @override
  String get mealDinner => '晚餐';

  @override
  String get mealSnack => '點心';

  @override
  String get deleteEntryTitle => '刪除這筆紀錄？';

  @override
  String deleteEntryBody(String name, String meal) {
    return '要將「$name」從$meal中移除嗎？';
  }

  @override
  String get tapToEdit => '點一下編輯';

  @override
  String get servingSizeLabel => '份量';

  @override
  String get addFoodTitle => '新增食物';

  @override
  String get pickIngredientTitle => '選擇食材';

  @override
  String get tabSearch => '搜尋';

  @override
  String get tabRecentFav => '最近與我的最愛';

  @override
  String get tabRecipes => '食譜';

  @override
  String get tabMyFoods => '我的食物';

  @override
  String get searchHint => '搜尋食物…';

  @override
  String get scanTooltip => '掃描條碼';

  @override
  String get createCustomFood => '建立自訂食物';

  @override
  String get sectionFavourites => '我的最愛 ⭐';

  @override
  String get sectionRecent => '最近';

  @override
  String get noFoodsYet => '還沒有任何食物。';

  @override
  String get unlockScannerTitle => '解鎖條碼掃描';

  @override
  String get unlockScannerBody => '觀看一則短廣告，即可解鎖條碼掃描功能直到今天結束。';

  @override
  String get watchAd => '觀看廣告';

  @override
  String get adUnavailable => '目前沒有可用的廣告，請稍後再試。';

  @override
  String get productNotFound => '資料庫中找不到此商品。';

  @override
  String get createNewRecipe => '建立新食譜';

  @override
  String get noRecipesYet => '還沒有任何食譜。\n點一下「建立新食譜」即可開始。';

  @override
  String recipePerServing(int kcal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 份',
    );
    return '$kcal kcal/份  ·  $_temp0';
  }

  @override
  String recipeKcalPerServing(int kcal) {
    return '每份 $kcal kcal';
  }

  @override
  String get servingsToLog => '要記錄的份數';

  @override
  String get createRecipeTitle => '建立食譜';

  @override
  String get editRecipeTitle => '編輯食譜';

  @override
  String get recipeNameLabel => '食譜名稱';

  @override
  String get recipeNameRequired => '請輸入食譜名稱。';

  @override
  String get recipeDescLabel => '說明（選填）';

  @override
  String get servingsLabel => '份數';

  @override
  String get ingredients => '食材';

  @override
  String get addAtLeastOne => '請至少新增一項食材。';

  @override
  String get noIngredientsYet => '還沒有任何食材。';

  @override
  String get nutritionSummary => '營養摘要';

  @override
  String get total => '總計';

  @override
  String get perServing => '每份';

  @override
  String perServingCount(int count) {
    return '每份（共 $count 份）';
  }

  @override
  String get createCustomFoodTitle => '建立自訂食物';

  @override
  String get foodDetailsSection => '食物資訊';

  @override
  String get valuesPer100 => '數值以每 100 g / 100 ml 計算。';

  @override
  String get foodNameLabel => '食物名稱';

  @override
  String get brandOptional => '品牌（選填）';

  @override
  String get nutritionPer100 => '每 100 g 營養成分';

  @override
  String get fieldRequired => '必填';

  @override
  String get enterValidNumber => '請輸入有效的數字';

  @override
  String get saveAndLog => '儲存並記錄此份量';

  @override
  String get removeFavourite => '從我的最愛移除';

  @override
  String get addToFavourites => '加入我的最愛';

  @override
  String get servingSizeG => '份量 (g)';

  @override
  String get unitGram => '公克';

  @override
  String get unitTablespoon => '湯匙';

  @override
  String get unitTeaspoon => '茶匙';

  @override
  String get unitCup => '杯';

  @override
  String get unitPiece => '個';

  @override
  String approxGrams(int grams) {
    return '≈ $grams g';
  }

  @override
  String get addToLabel => '加入至';

  @override
  String addToMeal(String meal) {
    return '加入$meal';
  }

  @override
  String get scanBarcodeTitle => '掃描條碼';

  @override
  String get historyTitle => '紀錄';

  @override
  String get noLoggedDays => '還沒有任何紀錄的日子。';

  @override
  String get noEntriesThatDay => '這一天沒有記錄任何食物。';

  @override
  String get today => '今天';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個項目',
    );
    return '$_temp0';
  }

  @override
  String get weeklyInsights => '每週分析';

  @override
  String get premiumFeature => 'Premium 功能';

  @override
  String get upgradeToPremium => '升級至 Premium';

  @override
  String get sevenDayAverage => '7 天平均';

  @override
  String kcalAvg(int n) {
    return '平均 $n kcal';
  }

  @override
  String get kcalAvgEmpty => '平均 — kcal';

  @override
  String get weightTrend => '體重趨勢';

  @override
  String get prevMonth => '上個月';

  @override
  String get nextMonth => '下個月';

  @override
  String get shareDayTitle => '分享你的一天';

  @override
  String dayStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
    );
    return '$_temp0';
  }

  @override
  String get goalHit => '達成目標！';

  @override
  String ofGoal(int n) {
    return '目標 $n';
  }

  @override
  String get trackedWith => '使用 PlateSimple 記錄';

  @override
  String get preparing => '準備中…';

  @override
  String get share => '分享';

  @override
  String shareText(String url) {
    return '我今天的飲食紀錄，使用 PlateSimple 🥗\n$url';
  }

  @override
  String get premiumTitle => 'PlateSimple Premium';

  @override
  String get premiumSubtitle => '每週分析 · 體重趨勢 · 健康資料同步 · 無廣告';

  @override
  String get featInsightsTitle => '7 天每週分析';

  @override
  String get featInsightsSub => '卡路里走勢圖與 7 天平均，一眼就看懂。';

  @override
  String get featAdFreeTitle => '無廣告體驗';

  @override
  String get featAdFreeSub => '沒有插頁廣告，也沒有獎勵廣告。一律沒有。';

  @override
  String get featSupportTitle => '支持獨立開發者';

  @override
  String get featSupportSub => 'PlateSimple 由一個人開發與維護，你的訂閱讓它得以持續下去。';

  @override
  String get loadPricingError => '無法載入價格。\n請檢查網路連線後再試一次。';

  @override
  String get choosePlan => '選擇方案';

  @override
  String get alreadyPremium => '你已經是 Premium 會員 ✓';

  @override
  String get subscribe => '訂閱';

  @override
  String get restorePurchases => '還原購買項目';

  @override
  String get privacyPolicy => '隱私權政策';

  @override
  String get termsOfUse => '使用條款';

  @override
  String get subsRenew => '訂閱會自動續訂，你可以隨時在裝置設定中取消。';

  @override
  String get premiumRestored => 'Premium 已成功還原！';

  @override
  String get noSubFound => '找不到有效的訂閱。';

  @override
  String get paymentPending => '付款處理中。付款完成後，Premium 會自動解鎖。';

  @override
  String get planYearly => '年繳';

  @override
  String get planMonthly => '月繳';

  @override
  String get bestValue => '最划算';

  @override
  String get billedYearly => '每年收費一次';

  @override
  String get billedMonthly => '每月收費';

  @override
  String get freeTrial => '免費試用';

  @override
  String get legendUnder => '不足';

  @override
  String get legendOnTarget => '達標';

  @override
  String get legendOver => '超過';

  @override
  String get notifTitle => '該記錄餐點囉 🥗';

  @override
  String get notifBody => '保持連續記錄，記下今天吃了什麼吧！';

  @override
  String get notifChannelName => '每日提醒';

  @override
  String get notifChannelDesc => '每天提醒你記錄餐點';

  @override
  String get servingOne => '1 份';

  @override
  String servingMany(String count) {
    return '$count 份';
  }

  @override
  String get gramsPerServingLabel => '份量 (g)';

  @override
  String get gramsPerServingHint => '選填。可讓數量以份數顯示，例如 100 g（2 份）。';

  @override
  String get unlockWithAdToday => '觀看廣告，今天即可使用';

  @override
  String get unlockedForToday => '今天已解鎖';

  @override
  String get unlockAdUnavailable => '目前沒有可用的影片，請稍後再試。';

  @override
  String get retry => '重試';

  @override
  String get sectionYourFoods => '你的食物';

  @override
  String get sectionOpenFoodFacts => 'Open Food Facts';

  @override
  String get searchCachedLabel => '已儲存的結果';

  @override
  String get searchOfflineCached => '離線 · 已儲存的結果';

  @override
  String get searchTypeMore => '輸入時同步搜尋 Open Food Facts…';

  @override
  String get searchEmptyPrompt => '搜尋 Open Food Facts 或掃描條碼。\n你記錄過的食物會顯示在這裡。';

  @override
  String noMatchFor(String query) {
    return '找不到「$query」的相符結果';
  }

  @override
  String get noMatchHint => '自己新增吧，只要幾秒鐘，而且之後都能重複使用。';

  @override
  String get addAsCustomFood => '新增為自訂食物';

  @override
  String get quickAddCalories => '快速新增卡路里';

  @override
  String get quickAddTitle => '快速新增';

  @override
  String get quickAddNameLabel => '名稱（選填）';

  @override
  String get optionalMacros => '營養素（選填）';

  @override
  String get weightUnitTitle => '體重單位';

  @override
  String get weightUnitSub => '用於記錄與趨勢圖。';

  @override
  String get goalsWeightSubtitle => '在這裡或「今天」記錄體重。趨勢圖在「紀錄」中。';

  @override
  String weightTrendDays(int n) {
    return '$n 天';
  }

  @override
  String weightTrendChange(String delta, int days) {
    return '$days 天內 $delta';
  }

  @override
  String get weightTrendNoChange => '過幾天再記錄一次，就能看到變化。';

  @override
  String get weightTrendNeedMore => '再多記錄幾次體重，趨勢就會顯示在這裡。';

  @override
  String get weightTrendTeaserSub => '30 天與 90 天圖表，搭配 7 天平均，抹平每日的起伏。';

  @override
  String get weightTrendLoggedLegend => '已記錄';

  @override
  String get weightTrendAverageLegend => '7 天平均';

  @override
  String get healthSyncSettingApple => '與 Apple 健康同步';

  @override
  String get healthSyncSettingGoogle => '與 Health Connect 同步';

  @override
  String get healthSyncSettingSubtitle => '讓你的健康 App 與這裡的紀錄保持一致。';

  @override
  String get healthSyncExplainApple =>
      '開啟後，PlateSimple 會將你記錄的卡路里、營養素與體重寫入 Apple 健康，並從中讀取你的步數、活動消耗的卡路里與體重。你可以在「健康」的授權畫面中自行決定允許哪些項目。資料不會傳送到其他地方。';

  @override
  String get healthSyncExplainGoogle =>
      '開啟後，PlateSimple 會將你記錄的卡路里、營養素與體重寫入 Health Connect，並從中讀取你的活動消耗卡路里與體重。你可以在 Health Connect 的授權畫面中自行決定允許哪些項目。資料不會傳送到其他地方。';

  @override
  String get healthSyncPremiumOnly => '健康資料同步為 Premium 功能。';

  @override
  String get healthSyncTeaserSub =>
      '將你的紀錄傳送到 Apple 健康或 Health Connect，並匯入步數與體重。';

  @override
  String get statWeight => '體重';

  @override
  String get healthWeightImported => '已將健康中的體重加入你的紀錄。';

  @override
  String healthAddWeightToLog(String weight) {
    return '將 $weight 加入紀錄';
  }

  @override
  String get featWeightTrendTitle => '體重趨勢';

  @override
  String get featWeightTrendSub => '30 天與 90 天圖表，搭配 7 天平均，並顯示期間內的變化。';

  @override
  String get featHealthSyncTitle => '健康資料同步';

  @override
  String get featHealthSyncSub =>
      '記錄的卡路里與體重會傳送到 Apple 健康或 Health Connect，步數與體重則會匯入回來。';

  @override
  String get privacyOptions => '隱私權選項';

  @override
  String get privacyOptionsSubtitle => '變更你對個人化廣告的同意設定';

  @override
  String get appearanceTitle => '外觀';

  @override
  String get appearanceSubtitle => '跟隨手機設定，或自行選擇外觀。';

  @override
  String get themeSystem => '跟隨系統';

  @override
  String get themeLight => '淺色';

  @override
  String get themeDark => '深色';

  @override
  String get goalReachedToast => '今天剛好達標，做得好！';

  @override
  String get waterGoalToast => '已達成飲水目標，乾杯！';

  @override
  String foodLoggedToast(String food, String meal) {
    return '已將 $food 加入$meal';
  }

  @override
  String get greetingMorning => '早安';

  @override
  String get greetingAfternoon => '午安';

  @override
  String get greetingEvening => '晚上好';

  @override
  String get searchStartTitle => '今天盤子裡有什麼？';

  @override
  String get mealEmptyHint => '還沒有內容';

  @override
  String get scanHint => '將條碼對準框內';

  @override
  String get torchTooltip => '手電筒';

  @override
  String get waterAddGlass => '加一杯';

  @override
  String get waterRemoveGlass => '減一杯';

  @override
  String get premiumTag => 'Premium';

  @override
  String get adNotReadyTitle => '目前沒有影片';

  @override
  String get adNotReadyPremiumHint => '升級 Premium 即可永久解鎖，而且沒有廣告。';

  @override
  String get shareFailed => '目前無法分享，請再試一次。';

  @override
  String get reminderPermissionDenied => 'PlateSimple 的通知已關閉。請在設定中開啟，才能收到提醒。';

  @override
  String get privacyPolicySubtitle => 'PlateSimple 如何處理你的資料';

  @override
  String get foodSearchUnreachable => '無法連線至食品資料庫。請檢查網路連線後再試一次。';

  @override
  String get unitServing => '份';

  @override
  String get yesterday => '昨天';

  @override
  String get undo => '復原';

  @override
  String get chooseDay => '選擇日期';

  @override
  String get sameAsYesterday => '和昨天一樣';

  @override
  String get copyToToday => '複製到今天';

  @override
  String copiedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $count 個項目複製到今天。',
    );
    return '$_temp0';
  }

  @override
  String get productWithoutCalories => '資料庫中沒有這項產品的卡路里，請依包裝上的標示填寫。';

  @override
  String get recipeWithoutWeight => '這份食譜的食材還沒有重量，請先編輯食譜。';

  @override
  String get backupCreate => '備份全部資料';

  @override
  String get backupCreateSub => '將日記、食物、食譜和設定存成一個檔案';

  @override
  String get backupSubject => 'PlateSimple 備份';

  @override
  String get backupSaveHere => '儲存到這台裝置';

  @override
  String get backupSend => '傳送到其他 App';

  @override
  String get backupSaved => '已儲存備份';

  @override
  String get backupNotSaved => '無法儲存備份，請再試一次。';

  @override
  String get backupRestore => '還原備份';

  @override
  String get backupRestoreSub => '選擇先前儲存的檔案';

  @override
  String get restoreTitle => '要還原這份備份嗎？';

  @override
  String restoreMadeOn(String date) {
    return '建立於 $date';
  }

  @override
  String get restoreNote => '只會加入新的項目，這台裝置上已有的資料保持不變。';

  @override
  String get restoreDiary => '飲食紀錄';

  @override
  String get restoreHere => '這台裝置上已經有了';

  @override
  String get restoreSettings => '目標與設定';

  @override
  String get restoreSettingsSub => '取代你的目標、單位、提醒和外觀';

  @override
  String restoreUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 個項目無法讀取，將會略過。',
    );
    return '$_temp0';
  }

  @override
  String get restoreAllHere => '這份備份的內容都已經在這台裝置上了。';

  @override
  String get restoreButton => '還原';

  @override
  String get restoreDone => '已還原備份';

  @override
  String get restoreNotABackup => '這個檔案不是 PlateSimple 的備份。';

  @override
  String get restoreTooNew => '這份備份來自較新版本的 PlateSimple，請先更新 App。';

  @override
  String get restoreFavourites => '我的最愛';

  @override
  String get targetWeight => '目標體重';

  @override
  String get targetWeightSub => '選一個想達到的體重，看看大約什麼時候能達成。';

  @override
  String get targetWeightNeeds => '需要你的年齡、身高和活動量，才能安全地規劃。';

  @override
  String get targetWeightNow => '目前體重';

  @override
  String get targetWeightPace => '每週變化';

  @override
  String targetWeightToGo(String weight) {
    return '還差 $weight';
  }

  @override
  String targetWeightAround(String date) {
    return '$date左右';
  }

  @override
  String get targetWeightSteady => '維持體重';

  @override
  String kcalADay(int kcal) {
    return '每天 $kcal kcal';
  }

  @override
  String get targetWeightUseGoal => '設為每日目標';

  @override
  String targetWeightGoalNow(int kcal) {
    return '你目前的每日目標是 $kcal kcal。';
  }

  @override
  String targetWeightTooLow(String weight) {
    return '這低於你身高的健康體重，請選擇 $weight 或以上。';
  }

  @override
  String get targetWeightMinor =>
      '你還在成長，所以 PlateSimple 不會為你規劃減重。如果擔心自己的體重，請和醫師談談。';

  @override
  String get targetWeightLimited => '吃得比這更少並不健康，所以會比你選的速度慢。多活動會有幫助。';

  @override
  String get targetWeightRemoved => '已移除目標體重';

  @override
  String get targetWeightReached => '你達到目標體重了！';

  @override
  String get targetWeightKeep => '維持這個體重';

  @override
  String get targetWeightNew => '新目標';

  @override
  String get adaptiveGoal => '自動調整目標';

  @override
  String get adaptiveGoalSub => '從你的餐點和體重記錄了解你實際消耗多少，每週檢查一次每日目標。';

  @override
  String adaptiveMeals(int count, int needed) {
    return '餐點記錄完整的天數：$count/$needed';
  }

  @override
  String adaptiveWeighIns(int count, int needed) {
    return '量體重次數：$count/$needed';
  }

  @override
  String get adaptiveMeasuring => '記錄所有餐點，並量幾次體重。兩週後 PlateSimple 就能知道你實際消耗多少。';

  @override
  String adaptiveBurns(int kcal) {
    return '不計已記錄的運動，你每天大約消耗 $kcal kcal。';
  }

  @override
  String adaptiveChange(String change) {
    return '你的體重：每週 $change';
  }

  @override
  String adaptiveNewGoal(int kcal) {
    return '新的每日目標：$kcal kcal';
  }

  @override
  String get adaptiveUse => '使用這個目標';

  @override
  String get notNow => '先不要';

  @override
  String get adaptiveFits => '你的每日目標仍然合適。';

  @override
  String adaptiveNextCheck(String date) {
    return '下次檢查：$date';
  }

  @override
  String adaptiveDueSub(int kcal) {
    return '從你最近幾週的記錄來看，每天 $kcal kcal 更適合你。';
  }

  @override
  String get nutrientFiber => '膳食纖維';

  @override
  String get nutrientSugar => '糖';

  @override
  String get nutrientSaturatedFat => '飽和脂肪';

  @override
  String get nutrientSalt => '鹽';

  @override
  String get nutrientsTitle => '膳食纖維、糖與鹽';

  @override
  String get nutrientsSub => '看看一天下來總共攝取了多少膳食纖維、糖、飽和脂肪和鹽。';

  @override
  String nutrientAtLeast(String grams) {
    return '至少 $grams g';
  }

  @override
  String nutrientAtMost(String grams) {
    return '最多 $grams g';
  }

  @override
  String get nutrientUnknown => '不明';

  @override
  String nutrientsKnown(int known, int total) {
    return '$total 項食物中有 $known 項標示。實際總量可能更高。';
  }

  @override
  String get nutrientsNoneKnown => '這一天的食物沒有標示這些數值。';

  @override
  String get nutrientsReference => '每日份量是一般成人的常用參考值。';

  @override
  String get moreFromLabel => '更多標示數值';

  @override
  String get moreFromLabelHint => '可不填。標示上沒有的請留空。';

  @override
  String get sugarAboveCarbs => '糖是碳水化合物的一部分，不會比它多。';

  @override
  String get saturatedAboveFat => '飽和脂肪是脂肪的一部分，不會比它多。';

  @override
  String get editFoodTitle => '編輯食物';

  @override
  String get deleteFoodTitle => '要刪除這項食物嗎？';

  @override
  String get deleteFoodBody => '你用它登錄過的內容會留在日記裡。';

  @override
  String get foodSaved => '已儲存食物';

  @override
  String barcodeKept(String code) {
    return '下次掃描 $code 時，就會出現這項食物。';
  }

  @override
  String get adaptiveMealsMissing =>
      '你記錄的熱量低於身體所需，可能漏記了幾餐。把吃的喝的都記下來，就能看到你的實際數字。';

  @override
  String get mealRemindersTitle => '用餐提醒';

  @override
  String get mealRemindersSub => '只在你還沒記錄這一餐時提醒';

  @override
  String get mealRemindersNote => '已經記錄的餐點不會再提醒。如果兩週沒有打開 App，提醒會自動停止。';

  @override
  String get mealReminderBreakfast => '早餐吃了什麼？';

  @override
  String get mealReminderLunch => '午餐吃了什麼？';

  @override
  String get mealReminderDinner => '晚餐吃了什麼？';

  @override
  String get mealReminderBody => '點一下就能記錄。';

  @override
  String mealReminderTime(String meal) {
    return '$meal時間';
  }

  @override
  String get fastingTitle => '斷食';

  @override
  String get fastingSub => '計算從晚餐到下一餐之間的時間。';

  @override
  String get fastingShow => '顯示斷食計時器';

  @override
  String get fastingShowSub => '在「今天」畫面顯示卡片';

  @override
  String get fastingNoteTitle => '斷食並不適合每個人';

  @override
  String get fastingNote =>
      '懷孕、哺乳中，或有（曾有）飲食失調的人請不要斷食。如果有糖尿病、其他疾病或長期服藥，請先詢問醫師。感到不適時請停止。';

  @override
  String get fastingTurnOn => '開啟';

  @override
  String get fastingForAdults => '斷食計時器僅供 18 歲以上使用。';

  @override
  String get fastingUnderweight => '你的體重低於身高對應的健康範圍，因此斷食計時器維持關閉。';

  @override
  String get fastingNotify => '達到目標時通知我';

  @override
  String fastHours(int hours) {
    return '$hours 小時';
  }

  @override
  String fastLength(int hours, int minutes) {
    return '$hours 小時 $minutes 分';
  }

  @override
  String get fastStart => '開始斷食';

  @override
  String get fastEnd => '結束斷食';

  @override
  String get fastStartedEarlier => '我更早就開始了';

  @override
  String get fastEndedEarlier => '我更早就吃了';

  @override
  String get fastStarted => '開始時間';

  @override
  String fastUntil(String hours, String time) {
    return '目標：$hours，到 $time';
  }

  @override
  String fastReached(String hours) {
    return '已達到 $hours 的目標，想吃就吃吧。';
  }

  @override
  String fastLast(String length) {
    return '上次：$length';
  }

  @override
  String get fastRecent => '最近的斷食';

  @override
  String fastSaved(String length) {
    return '已儲存：$length';
  }

  @override
  String get fastTooShort => '已停止。不到一小時不會儲存。';

  @override
  String fastForgotten(String day) {
    return '從 $day 開始計時。你什麼時候又吃東西了？';
  }

  @override
  String fastFood(String time) {
    return '你在 $time 記錄了食物。';
  }

  @override
  String fastEndAt(String time) {
    return '在 $time 結束';
  }

  @override
  String get fastGoOn => '我還在斷食';

  @override
  String get fastNotYet => '那個時間還沒到。';

  @override
  String get fastOverlap => '那時上一次斷食還沒結束。';

  @override
  String fastNotifTitle(String hours) {
    return '你已斷食 $hours';
  }

  @override
  String get fastNotifBody => '目標達成。想吃就吃，並在 App 中結束斷食。';

  @override
  String get fastDeleted => '已刪除斷食記錄';

  @override
  String get sectionBasicFoods => '常見食物';

  @override
  String get basicFoodsHint => '平均數值，離線也能用';

  @override
  String get reportTitle => '報告';

  @override
  String get reportSub => '30 天、3 個月或一年的平均值、各餐與各星期的熱量，以及你最常記錄的食物。';

  @override
  String reportMonths(int n) {
    return '$n 個月';
  }

  @override
  String get reportPerDay => '每日平均';

  @override
  String reportMore(String kcal) {
    return '比前一段期間多 $kcal kcal';
  }

  @override
  String reportLess(String kcal) {
    return '比前一段期間少 $kcal kcal';
  }

  @override
  String get reportSame => '與前一段期間差不多';

  @override
  String get reportLoggedDays => '有紀錄的日子';

  @override
  String reportOnGoal(String goal) {
    return '接近 $goal kcal 目標的日子';
  }

  @override
  String get reportByMeal => '依餐別';

  @override
  String get reportByWeekday => '依星期';

  @override
  String get reportFoods => '最常記錄的食物';

  @override
  String get reportNote => '今天還沒結束，所以不列入計算。沒有記錄食物的日子也不計入。';

  @override
  String get reportEmptyTitle => '天數還不夠';

  @override
  String get reportEmptyBody => '報告至少需要 3 天的食物紀錄，今天不算在內。';

  @override
  String get macSettings => '設定';

  @override
  String get macPreviousDay => '前一天';

  @override
  String get macNextDay => '後一天';

  @override
  String get macSearchHint => '搜尋食物或輸入條碼';

  @override
  String get macSearchEmpty => '搜尋 Open Food Facts 或輸入條碼。\n你記錄過的食物會顯示在這裡。';

  @override
  String get macBarcodeTitle => '輸入條碼';

  @override
  String get macBarcodeHint => '條紋下方的數字';

  @override
  String get macBarcodeBody => '輸入條紋下方的數字，再按 Return 鍵。也可以使用 USB 掃描器。';

  @override
  String get macBarcodeInvalid => '條碼有 8、12、13 或 14 位數字。請檢查號碼後再試一次。';

  @override
  String macBarcodeKept(String code) {
    return '下次輸入 $code 時，就會出現這項食物。';
  }

  @override
  String get macChoose => '選擇';

  @override
  String get macAddAgain => '照上次的份量加入';

  @override
  String get macBack => '返回';

  @override
  String macMoveTo(String meal) {
    return '移到$meal';
  }

  @override
  String macShowAll(int count) {
    return '全部顯示（$count）';
  }

  @override
  String get macNoRecipes => '還沒有任何食譜。把常煮的料理組合起來，就能當成一項食物記錄。';

  @override
  String get macWelcome => '快速、簡潔的卡路里記錄。\n一整天都在同一個視窗裡，清爽不雜亂。';

  @override
  String get macSubsRenew => '訂閱會自動續訂，你可以隨時在 App Store 取消。';

  @override
  String get macAppearanceSub => '跟隨 Mac 設定，或自行選擇外觀。';

  @override
  String get macReminderBody => '按一下就能記錄。';

  @override
  String get macRemindersOff => 'PlateSimple 的通知已關閉。請在「系統設定」中開啟，才能收到提醒。';

  @override
  String get macOpenSystemSettings => '開啟「系統設定」';

  @override
  String get macPremiumEverywhere => '一次訂閱，iPhone、iPad 和 Mac 都能使用。';

  @override
  String get macManageSubscription => '管理訂閱';

  @override
  String get macExportSaved => '已儲存匯出檔案';

  @override
  String get macExportFailed => '無法儲存匯出檔案，請再試一次。';

  @override
  String get macSaveHere => '儲存在這裡';

  @override
  String macTrialDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '免費 $count 天',
    );
    return '$_temp0';
  }

  @override
  String get macUnsavedTitle => '不儲存就關閉？';

  @override
  String get macUnsavedBody => '你在這裡輸入的內容會遺失。';

  @override
  String get macDontSave => '不儲存';
}
