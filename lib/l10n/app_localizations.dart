import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('tr'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'PlateSimple'**
  String get appTitle;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @logAction.
  ///
  /// In en, this message translates to:
  /// **'Log'**
  String get logAction;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @letsGo.
  ///
  /// In en, this message translates to:
  /// **'Let\'s go!'**
  String get letsGo;

  /// No description provided for @skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get skipForNow;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get navGoals;

  /// No description provided for @macroCalories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get macroCalories;

  /// No description provided for @macroProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get macroProtein;

  /// No description provided for @macroCarbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get macroCarbs;

  /// No description provided for @macroFat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get macroFat;

  /// No description provided for @fieldCalories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get fieldCalories;

  /// No description provided for @fieldProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get fieldProtein;

  /// No description provided for @fieldCarbohydrates.
  ///
  /// In en, this message translates to:
  /// **'Carbohydrates'**
  String get fieldCarbohydrates;

  /// No description provided for @fieldFat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get fieldFat;

  /// No description provided for @fieldDailyCalories.
  ///
  /// In en, this message translates to:
  /// **'Daily calories'**
  String get fieldDailyCalories;

  /// No description provided for @fieldProteinPct.
  ///
  /// In en, this message translates to:
  /// **'Protein %'**
  String get fieldProteinPct;

  /// No description provided for @fieldCarbsPct.
  ///
  /// In en, this message translates to:
  /// **'Carbohydrates %'**
  String get fieldCarbsPct;

  /// No description provided for @fieldFatPct.
  ///
  /// In en, this message translates to:
  /// **'Fat %'**
  String get fieldFatPct;

  /// No description provided for @calculatedCalories.
  ///
  /// In en, this message translates to:
  /// **'Calculated calories'**
  String get calculatedCalories;

  /// No description provided for @goalModeManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get goalModeManual;

  /// No description provided for @goalModePercent.
  ///
  /// In en, this message translates to:
  /// **'% → Macros'**
  String get goalModePercent;

  /// No description provided for @goalModeMacros.
  ///
  /// In en, this message translates to:
  /// **'Macros → kcal'**
  String get goalModeMacros;

  /// No description provided for @goalModeManualDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter your calories and macro grams directly.'**
  String get goalModeManualDesc;

  /// No description provided for @goalModePercentDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter total calories and the % split — grams are calculated live.'**
  String get goalModePercentDesc;

  /// No description provided for @goalModeMacrosDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter your macro grams — total calories are calculated live.'**
  String get goalModeMacrosDesc;

  /// No description provided for @pctTotalOk.
  ///
  /// In en, this message translates to:
  /// **'Percentages add up to 100% ✓'**
  String get pctTotalOk;

  /// No description provided for @pctTotalOff.
  ///
  /// In en, this message translates to:
  /// **'Percentages add up to {sum}% (should be 100%)'**
  String pctTotalOff(int sum);

  /// No description provided for @pctHintProtein.
  ///
  /// In en, this message translates to:
  /// **'  → {grams} g protein'**
  String pctHintProtein(int grams);

  /// No description provided for @pctHintCarbs.
  ///
  /// In en, this message translates to:
  /// **'  → {grams} g carbs'**
  String pctHintCarbs(int grams);

  /// No description provided for @pctHintFat.
  ///
  /// In en, this message translates to:
  /// **'  → {grams} g fat'**
  String pctHintFat(int grams);

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to PlateSimple'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fast, clean calorie tracking.\nFree barcode scanning. No clutter.'**
  String get welcomeSubtitle;

  /// No description provided for @onbSetGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Set your daily goals'**
  String get onbSetGoalsTitle;

  /// No description provided for @onbSetGoalsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can change these anytime in Goals.'**
  String get onbSetGoalsSubtitle;

  /// No description provided for @onbStayOnTrackTitle.
  ///
  /// In en, this message translates to:
  /// **'Stay on track'**
  String get onbStayOnTrackTitle;

  /// No description provided for @onbStayOnTrackBody.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications so we can remind you to log meals and keep your streak alive.'**
  String get onbStayOnTrackBody;

  /// No description provided for @goalsDailyTargets.
  ///
  /// In en, this message translates to:
  /// **'Daily nutrition targets'**
  String get goalsDailyTargets;

  /// No description provided for @goalsChooseHow.
  ///
  /// In en, this message translates to:
  /// **'Choose how you want to set your goals.'**
  String get goalsChooseHow;

  /// No description provided for @goalsCalcTdee.
  ///
  /// In en, this message translates to:
  /// **'Calculate with TDEE / BMI'**
  String get goalsCalcTdee;

  /// No description provided for @goalsSaveBtn.
  ///
  /// In en, this message translates to:
  /// **'Save goals'**
  String get goalsSaveBtn;

  /// No description provided for @goalsSavedSnack.
  ///
  /// In en, this message translates to:
  /// **'Goals saved!'**
  String get goalsSavedSnack;

  /// No description provided for @waterTrackingTitle.
  ///
  /// In en, this message translates to:
  /// **'Water tracking'**
  String get waterTrackingTitle;

  /// No description provided for @waterTrackingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track your daily water intake on the home screen.'**
  String get waterTrackingSubtitle;

  /// No description provided for @waterShowTracker.
  ///
  /// In en, this message translates to:
  /// **'Show water tracker'**
  String get waterShowTracker;

  /// No description provided for @waterShowTrackerSub.
  ///
  /// In en, this message translates to:
  /// **'Displays water card on Today screen'**
  String get waterShowTrackerSub;

  /// No description provided for @waterDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get waterDailyGoal;

  /// No description provided for @waterGlassesUnit.
  ///
  /// In en, this message translates to:
  /// **'glasses'**
  String get waterGlassesUnit;

  /// No description provided for @water.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get water;

  /// No description provided for @waterCount.
  ///
  /// In en, this message translates to:
  /// **'{glasses} / {goal} glasses'**
  String waterCount(int glasses, int goal);

  /// No description provided for @resetWaterTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset water?'**
  String get resetWaterTitle;

  /// No description provided for @resetWaterBody.
  ///
  /// In en, this message translates to:
  /// **'Set today\'s water count back to 0?'**
  String get resetWaterBody;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get reminderTitle;

  /// No description provided for @reminderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get a daily nudge to log your meals.'**
  String get reminderSubtitle;

  /// No description provided for @reminderEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable reminder'**
  String get reminderEnable;

  /// No description provided for @reminderEnableSub.
  ///
  /// In en, this message translates to:
  /// **'Sends a daily notification'**
  String get reminderEnableSub;

  /// No description provided for @reminderTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTimeLabel;

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedbackTitle;

  /// No description provided for @feedbackBody.
  ///
  /// In en, this message translates to:
  /// **'I\'m a solo developer and your feedback helps make PlateSimple better. Takes less than a minute!'**
  String get feedbackBody;

  /// No description provided for @feedbackShare.
  ///
  /// In en, this message translates to:
  /// **'Share feedback'**
  String get feedbackShare;

  /// Settings row that opens PlateSimple's store page to leave a rating and review.
  ///
  /// In en, this message translates to:
  /// **'Rate PlateSimple'**
  String get rateApp;

  /// Subtitle of the Rate PlateSimple row in settings.
  ///
  /// In en, this message translates to:
  /// **'A review helps others find PlateSimple'**
  String get rateAppSub;

  /// No description provided for @dataExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup and export'**
  String get dataExportTitle;

  /// No description provided for @dataExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your data stays on this device. Keep a copy somewhere safe.'**
  String get dataExportSubtitle;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export as CSV'**
  String get exportCsv;

  /// No description provided for @exportCsvSub.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheet-compatible format'**
  String get exportCsvSub;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About PlateSimple'**
  String get aboutTitle;

  /// No description provided for @moreFromZiba.
  ///
  /// In en, this message translates to:
  /// **'More from ZiBa'**
  String get moreFromZiba;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersion(String version);

  /// No description provided for @foodDataCredit.
  ///
  /// In en, this message translates to:
  /// **'Food data provided by Open Food Facts (openfoodfacts.org) — open database, open data, made by everyone.'**
  String get foodDataCredit;

  /// No description provided for @premiumBannerUpgradeTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Premium'**
  String get premiumBannerUpgradeTitle;

  /// No description provided for @premiumBannerMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re a Premium member'**
  String get premiumBannerMemberTitle;

  /// No description provided for @premiumBannerUpgradeSub.
  ///
  /// In en, this message translates to:
  /// **'Weekly insights · Weight trend · Health sync · No ads'**
  String get premiumBannerUpgradeSub;

  /// No description provided for @premiumBannerMemberSub.
  ///
  /// In en, this message translates to:
  /// **'Weekly insights · Weight trend · Health sync · No ads'**
  String get premiumBannerMemberSub;

  /// No description provided for @tdeeTitle.
  ///
  /// In en, this message translates to:
  /// **'TDEE Calculator'**
  String get tdeeTitle;

  /// No description provided for @tdeeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your stats to calculate Total Daily Energy Expenditure and auto-set your calorie goal.'**
  String get tdeeSubtitle;

  /// No description provided for @sexMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get sexMale;

  /// No description provided for @sexFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get sexFemale;

  /// No description provided for @fieldAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get fieldAge;

  /// No description provided for @fieldHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get fieldHeight;

  /// No description provided for @fieldWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get fieldWeight;

  /// No description provided for @unitYears.
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get unitYears;

  /// No description provided for @activityLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Activity level'**
  String get activityLevelLabel;

  /// No description provided for @goalLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goalLabel;

  /// No description provided for @calculate.
  ///
  /// In en, this message translates to:
  /// **'Calculate'**
  String get calculate;

  /// No description provided for @tdeeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter valid values for all fields.'**
  String get tdeeInvalid;

  /// No description provided for @yourResults.
  ///
  /// In en, this message translates to:
  /// **'Your Results'**
  String get yourResults;

  /// No description provided for @bmrLabel.
  ///
  /// In en, this message translates to:
  /// **'BMR (base metabolic rate)'**
  String get bmrLabel;

  /// No description provided for @tdeeMaintenance.
  ///
  /// In en, this message translates to:
  /// **'TDEE (maintenance)'**
  String get tdeeMaintenance;

  /// No description provided for @tdeeNoteUnderweight.
  ///
  /// In en, this message translates to:
  /// **'Your weight is already on the low side, so this goal keeps it steady instead of lowering it.'**
  String get tdeeNoteUnderweight;

  /// No description provided for @tdeeNoteMinor.
  ///
  /// In en, this message translates to:
  /// **'You\'re still growing, so this goal covers what you need instead of cutting calories.'**
  String get tdeeNoteMinor;

  /// No description provided for @bmiLabel.
  ///
  /// In en, this message translates to:
  /// **'BMI'**
  String get bmiLabel;

  /// No description provided for @suggestedGoals.
  ///
  /// In en, this message translates to:
  /// **'Suggested goals'**
  String get suggestedGoals;

  /// No description provided for @applyGoals.
  ///
  /// In en, this message translates to:
  /// **'Apply these goals'**
  String get applyGoals;

  /// No description provided for @tdeeAppliedSnack.
  ///
  /// In en, this message translates to:
  /// **'Goals updated from TDEE calculator!'**
  String get tdeeAppliedSnack;

  /// No description provided for @activitySedentary.
  ///
  /// In en, this message translates to:
  /// **'Sedentary (little or no exercise)'**
  String get activitySedentary;

  /// No description provided for @activityLight.
  ///
  /// In en, this message translates to:
  /// **'Lightly active (1–3 days/week)'**
  String get activityLight;

  /// No description provided for @activityModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderately active (3–5 days/week)'**
  String get activityModerate;

  /// No description provided for @activityVery.
  ///
  /// In en, this message translates to:
  /// **'Very active (6–7 days/week)'**
  String get activityVery;

  /// No description provided for @activityExtra.
  ///
  /// In en, this message translates to:
  /// **'Extra active (physical job + training)'**
  String get activityExtra;

  /// No description provided for @goalLose.
  ///
  /// In en, this message translates to:
  /// **'Lose weight'**
  String get goalLose;

  /// No description provided for @goalMaintain.
  ///
  /// In en, this message translates to:
  /// **'Maintain weight'**
  String get goalMaintain;

  /// No description provided for @goalGain.
  ///
  /// In en, this message translates to:
  /// **'Gain weight'**
  String get goalGain;

  /// No description provided for @bmiUnderweight.
  ///
  /// In en, this message translates to:
  /// **'Underweight'**
  String get bmiUnderweight;

  /// No description provided for @bmiNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal weight'**
  String get bmiNormal;

  /// No description provided for @bmiOverweight.
  ///
  /// In en, this message translates to:
  /// **'Overweight'**
  String get bmiOverweight;

  /// No description provided for @bmiObese.
  ///
  /// In en, this message translates to:
  /// **'Obese'**
  String get bmiObese;

  /// No description provided for @todayShareTooltip.
  ///
  /// In en, this message translates to:
  /// **'Share your day'**
  String get todayShareTooltip;

  /// No description provided for @todayCopyTooltip.
  ///
  /// In en, this message translates to:
  /// **'Copy yesterday\'s meals'**
  String get todayCopyTooltip;

  /// No description provided for @logFood.
  ///
  /// In en, this message translates to:
  /// **'Log food'**
  String get logFood;

  /// No description provided for @emptyTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged yet today'**
  String get emptyTodayTitle;

  /// No description provided for @emptyTodayBody.
  ///
  /// In en, this message translates to:
  /// **'Log your first meal to start tracking calories and macros.'**
  String get emptyTodayBody;

  /// No description provided for @copyYesterdayTitle.
  ///
  /// In en, this message translates to:
  /// **'Copy yesterday?'**
  String get copyYesterdayTitle;

  /// No description provided for @copyYesterdayBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Copy 1 item from yesterday to today?} other{Copy {count} items from yesterday to today?}}'**
  String copyYesterdayBody(int count);

  /// No description provided for @copyYesterdayNone.
  ///
  /// In en, this message translates to:
  /// **'No entries logged yesterday.'**
  String get copyYesterdayNone;

  /// No description provided for @copyAction.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyAction;

  /// No description provided for @copiedSnack.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Copied 1 item from yesterday.} other{Copied {count} items from yesterday.}}'**
  String copiedSnack(int count);

  /// No description provided for @kcalEaten.
  ///
  /// In en, this message translates to:
  /// **'kcal eaten'**
  String get kcalEaten;

  /// No description provided for @netKcal.
  ///
  /// In en, this message translates to:
  /// **'net kcal'**
  String get netKcal;

  /// No description provided for @kcalLeft.
  ///
  /// In en, this message translates to:
  /// **'{n} left'**
  String kcalLeft(int n);

  /// No description provided for @kcalOver.
  ///
  /// In en, this message translates to:
  /// **'{n} over'**
  String kcalOver(int n);

  /// No description provided for @kcalBurnedLine.
  ///
  /// In en, this message translates to:
  /// **'−{n} burned'**
  String kcalBurnedLine(int n);

  /// No description provided for @bodyWeight.
  ///
  /// In en, this message translates to:
  /// **'Body weight'**
  String get bodyWeight;

  /// No description provided for @notLoggedToday.
  ///
  /// In en, this message translates to:
  /// **'Not logged today'**
  String get notLoggedToday;

  /// No description provided for @logWeight.
  ///
  /// In en, this message translates to:
  /// **'Log weight'**
  String get logWeight;

  /// No description provided for @weightInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid weight.'**
  String get weightInvalid;

  /// No description provided for @weightSubtitleToday.
  ///
  /// In en, this message translates to:
  /// **'{kg}  ·  logged today'**
  String weightSubtitleToday(String kg);

  /// No description provided for @weightSubtitleDate.
  ///
  /// In en, this message translates to:
  /// **'{kg}  ·  logged {date}'**
  String weightSubtitleDate(String kg, String date);

  /// No description provided for @healthSync.
  ///
  /// In en, this message translates to:
  /// **'Health sync'**
  String get healthSync;

  /// No description provided for @healthConnectApple.
  ///
  /// In en, this message translates to:
  /// **'Connect Apple Health to import calories burned and sync your nutrition.'**
  String get healthConnectApple;

  /// No description provided for @healthConnectGoogle.
  ///
  /// In en, this message translates to:
  /// **'Connect Google Health Connect to import calories burned and sync your nutrition.'**
  String get healthConnectGoogle;

  /// No description provided for @connectHealth.
  ///
  /// In en, this message translates to:
  /// **'Connect Health'**
  String get connectHealth;

  /// No description provided for @healthDeniedIos.
  ///
  /// In en, this message translates to:
  /// **'Open Settings → Privacy & Security → Health → PlateSimple to grant access.'**
  String get healthDeniedIos;

  /// No description provided for @healthDeniedAndroid.
  ///
  /// In en, this message translates to:
  /// **'Open Health Connect and grant PlateSimple permissions.'**
  String get healthDeniedAndroid;

  /// No description provided for @statSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get statSteps;

  /// No description provided for @statBurned.
  ///
  /// In en, this message translates to:
  /// **'Burned'**
  String get statBurned;

  /// No description provided for @syncNutrition.
  ///
  /// In en, this message translates to:
  /// **'Sync nutrition to Health'**
  String get syncNutrition;

  /// No description provided for @healthSynced.
  ///
  /// In en, this message translates to:
  /// **'Nutrition synced to Health!'**
  String get healthSynced;

  /// No description provided for @healthWriteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not write to Health.'**
  String get healthWriteFailed;

  /// No description provided for @healthNotGranted.
  ///
  /// In en, this message translates to:
  /// **'Health access not granted. Check permissions.'**
  String get healthNotGranted;

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// No description provided for @noActivityToday.
  ///
  /// In en, this message translates to:
  /// **'No activity logged today.'**
  String get noActivityToday;

  /// No description provided for @addActivity.
  ///
  /// In en, this message translates to:
  /// **'Add activity'**
  String get addActivity;

  /// No description provided for @logActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Log activity'**
  String get logActivityTitle;

  /// No description provided for @presets.
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get presets;

  /// No description provided for @manual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get manual;

  /// No description provided for @activityNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Activity name'**
  String get activityNameLabel;

  /// No description provided for @activityNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Soccer, Dancing…'**
  String get activityNameHint;

  /// No description provided for @caloriesBurnedLabel.
  ///
  /// In en, this message translates to:
  /// **'Calories burned'**
  String get caloriesBurnedLabel;

  /// No description provided for @durationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get durationLabel;

  /// No description provided for @estimatedBurned.
  ///
  /// In en, this message translates to:
  /// **'Estimated: ~{n} kcal burned'**
  String estimatedBurned(int n);

  /// No description provided for @enterValidDuration.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid duration.'**
  String get enterValidDuration;

  /// No description provided for @enterCaloriesBurned.
  ///
  /// In en, this message translates to:
  /// **'Enter calories burned.'**
  String get enterCaloriesBurned;

  /// No description provided for @selectActivityFirst.
  ///
  /// In en, this message translates to:
  /// **'Select an activity first.'**
  String get selectActivityFirst;

  /// No description provided for @customActivity.
  ///
  /// In en, this message translates to:
  /// **'Custom activity'**
  String get customActivity;

  /// No description provided for @actWalking.
  ///
  /// In en, this message translates to:
  /// **'Walking'**
  String get actWalking;

  /// No description provided for @actRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get actRunning;

  /// No description provided for @actCycling.
  ///
  /// In en, this message translates to:
  /// **'Cycling'**
  String get actCycling;

  /// No description provided for @actSwimming.
  ///
  /// In en, this message translates to:
  /// **'Swimming'**
  String get actSwimming;

  /// No description provided for @actWeightTraining.
  ///
  /// In en, this message translates to:
  /// **'Weight training'**
  String get actWeightTraining;

  /// No description provided for @actYoga.
  ///
  /// In en, this message translates to:
  /// **'Yoga'**
  String get actYoga;

  /// No description provided for @actHIIT.
  ///
  /// In en, this message translates to:
  /// **'HIIT'**
  String get actHIIT;

  /// No description provided for @actHiking.
  ///
  /// In en, this message translates to:
  /// **'Hiking'**
  String get actHiking;

  /// No description provided for @mealBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get mealBreakfast;

  /// No description provided for @mealLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get mealLunch;

  /// No description provided for @mealDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get mealDinner;

  /// No description provided for @mealSnack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get mealSnack;

  /// No description provided for @deleteEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete entry?'**
  String get deleteEntryTitle;

  /// No description provided for @deleteEntryBody.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" from {meal}?'**
  String deleteEntryBody(String name, String meal);

  /// No description provided for @tapToEdit.
  ///
  /// In en, this message translates to:
  /// **'tap to edit'**
  String get tapToEdit;

  /// No description provided for @servingSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Serving size'**
  String get servingSizeLabel;

  /// No description provided for @addFoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Add food'**
  String get addFoodTitle;

  /// No description provided for @pickIngredientTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick ingredient'**
  String get pickIngredientTitle;

  /// No description provided for @tabSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get tabSearch;

  /// No description provided for @tabRecentFav.
  ///
  /// In en, this message translates to:
  /// **'Recent & Favourites'**
  String get tabRecentFav;

  /// No description provided for @tabRecipes.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get tabRecipes;

  /// No description provided for @tabMyFoods.
  ///
  /// In en, this message translates to:
  /// **'My Foods'**
  String get tabMyFoods;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search foods…'**
  String get searchHint;

  /// No description provided for @scanTooltip.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get scanTooltip;

  /// No description provided for @createCustomFood.
  ///
  /// In en, this message translates to:
  /// **'Create custom food'**
  String get createCustomFood;

  /// No description provided for @sectionFavourites.
  ///
  /// In en, this message translates to:
  /// **'Favourites ⭐'**
  String get sectionFavourites;

  /// No description provided for @sectionRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get sectionRecent;

  /// No description provided for @noFoodsYet.
  ///
  /// In en, this message translates to:
  /// **'No foods yet.'**
  String get noFoodsYet;

  /// No description provided for @unlockScannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock barcode scanner'**
  String get unlockScannerTitle;

  /// No description provided for @unlockScannerBody.
  ///
  /// In en, this message translates to:
  /// **'Watch a short ad to unlock the barcode scanner for the rest of the day.'**
  String get unlockScannerBody;

  /// No description provided for @watchAd.
  ///
  /// In en, this message translates to:
  /// **'Watch ad'**
  String get watchAd;

  /// No description provided for @adUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Ad unavailable right now. Try again in a moment.'**
  String get adUnavailable;

  /// No description provided for @productNotFound.
  ///
  /// In en, this message translates to:
  /// **'Product not found in database.'**
  String get productNotFound;

  /// No description provided for @createNewRecipe.
  ///
  /// In en, this message translates to:
  /// **'Create new recipe'**
  String get createNewRecipe;

  /// No description provided for @noRecipesYet.
  ///
  /// In en, this message translates to:
  /// **'No recipes yet.\nTap \"Create new recipe\" to start.'**
  String get noRecipesYet;

  /// No description provided for @recipePerServing.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal/serving  ·  {count, plural, =1{1 serving} other{{count} servings}}'**
  String recipePerServing(int kcal, int count);

  /// No description provided for @recipeKcalPerServing.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal per serving'**
  String recipeKcalPerServing(int kcal);

  /// No description provided for @servingsToLog.
  ///
  /// In en, this message translates to:
  /// **'Servings to log'**
  String get servingsToLog;

  /// No description provided for @createRecipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Create recipe'**
  String get createRecipeTitle;

  /// No description provided for @editRecipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit recipe'**
  String get editRecipeTitle;

  /// No description provided for @recipeNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Recipe name'**
  String get recipeNameLabel;

  /// No description provided for @recipeNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Recipe name is required.'**
  String get recipeNameRequired;

  /// No description provided for @recipeDescLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get recipeDescLabel;

  /// No description provided for @servingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Servings'**
  String get servingsLabel;

  /// No description provided for @ingredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get ingredients;

  /// No description provided for @addAtLeastOne.
  ///
  /// In en, this message translates to:
  /// **'Add at least one ingredient.'**
  String get addAtLeastOne;

  /// No description provided for @noIngredientsYet.
  ///
  /// In en, this message translates to:
  /// **'No ingredients yet.'**
  String get noIngredientsYet;

  /// No description provided for @nutritionSummary.
  ///
  /// In en, this message translates to:
  /// **'Nutrition summary'**
  String get nutritionSummary;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @perServing.
  ///
  /// In en, this message translates to:
  /// **'Per serving'**
  String get perServing;

  /// No description provided for @perServingCount.
  ///
  /// In en, this message translates to:
  /// **'Per serving ({count} servings)'**
  String perServingCount(int count);

  /// No description provided for @createCustomFoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Create custom food'**
  String get createCustomFoodTitle;

  /// No description provided for @foodDetailsSection.
  ///
  /// In en, this message translates to:
  /// **'Food details'**
  String get foodDetailsSection;

  /// No description provided for @valuesPer100.
  ///
  /// In en, this message translates to:
  /// **'Values are per 100 g / 100 ml.'**
  String get valuesPer100;

  /// No description provided for @foodNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Food name'**
  String get foodNameLabel;

  /// No description provided for @brandOptional.
  ///
  /// In en, this message translates to:
  /// **'Brand (optional)'**
  String get brandOptional;

  /// No description provided for @nutritionPer100.
  ///
  /// In en, this message translates to:
  /// **'Nutrition per 100 g'**
  String get nutritionPer100;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @enterValidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get enterValidNumber;

  /// No description provided for @saveAndLog.
  ///
  /// In en, this message translates to:
  /// **'Save & log serving'**
  String get saveAndLog;

  /// No description provided for @removeFavourite.
  ///
  /// In en, this message translates to:
  /// **'Remove favourite'**
  String get removeFavourite;

  /// No description provided for @addToFavourites.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get addToFavourites;

  /// No description provided for @servingSizeG.
  ///
  /// In en, this message translates to:
  /// **'Serving size (g)'**
  String get servingSizeG;

  /// No description provided for @unitGram.
  ///
  /// In en, this message translates to:
  /// **'Gram'**
  String get unitGram;

  /// No description provided for @unitTablespoon.
  ///
  /// In en, this message translates to:
  /// **'Tablespoon'**
  String get unitTablespoon;

  /// No description provided for @unitTeaspoon.
  ///
  /// In en, this message translates to:
  /// **'Teaspoon'**
  String get unitTeaspoon;

  /// No description provided for @unitCup.
  ///
  /// In en, this message translates to:
  /// **'Cup'**
  String get unitCup;

  /// No description provided for @unitPiece.
  ///
  /// In en, this message translates to:
  /// **'Piece'**
  String get unitPiece;

  /// No description provided for @approxGrams.
  ///
  /// In en, this message translates to:
  /// **'≈ {grams} g'**
  String approxGrams(int grams);

  /// No description provided for @addToLabel.
  ///
  /// In en, this message translates to:
  /// **'Add to'**
  String get addToLabel;

  /// No description provided for @addToMeal.
  ///
  /// In en, this message translates to:
  /// **'Add to {meal}'**
  String addToMeal(String meal);

  /// No description provided for @scanBarcodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get scanBarcodeTitle;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @noLoggedDays.
  ///
  /// In en, this message translates to:
  /// **'No logged days yet.'**
  String get noLoggedDays;

  /// No description provided for @noEntriesThatDay.
  ///
  /// In en, this message translates to:
  /// **'No foods logged on this day.'**
  String get noEntriesThatDay;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String itemsCount(int count);

  /// No description provided for @weeklyInsights.
  ///
  /// In en, this message translates to:
  /// **'Weekly Insights'**
  String get weeklyInsights;

  /// No description provided for @premiumFeature.
  ///
  /// In en, this message translates to:
  /// **'Premium feature'**
  String get premiumFeature;

  /// No description provided for @upgradeToPremium.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Premium'**
  String get upgradeToPremium;

  /// No description provided for @sevenDayAverage.
  ///
  /// In en, this message translates to:
  /// **'7-Day Average'**
  String get sevenDayAverage;

  /// No description provided for @kcalAvg.
  ///
  /// In en, this message translates to:
  /// **'{n} kcal avg'**
  String kcalAvg(int n);

  /// No description provided for @kcalAvgEmpty.
  ///
  /// In en, this message translates to:
  /// **'— kcal avg'**
  String get kcalAvgEmpty;

  /// No description provided for @weightTrend.
  ///
  /// In en, this message translates to:
  /// **'Weight trend'**
  String get weightTrend;

  /// No description provided for @prevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get prevMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @shareDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Share your day'**
  String get shareDayTitle;

  /// No description provided for @dayStreak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String dayStreak(int count);

  /// No description provided for @goalHit.
  ///
  /// In en, this message translates to:
  /// **'Goal hit!'**
  String get goalHit;

  /// No description provided for @ofGoal.
  ///
  /// In en, this message translates to:
  /// **'of {n} goal'**
  String ofGoal(int n);

  /// No description provided for @trackedWith.
  ///
  /// In en, this message translates to:
  /// **'tracked with PlateSimple'**
  String get trackedWith;

  /// No description provided for @preparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing…'**
  String get preparing;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareText.
  ///
  /// In en, this message translates to:
  /// **'My nutrition today — tracked with PlateSimple 🥗\n{url}'**
  String shareText(String url);

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'PlateSimple Premium'**
  String get premiumTitle;

  /// No description provided for @premiumSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly insights · Weight trend · Health sync · No ads'**
  String get premiumSubtitle;

  /// No description provided for @featInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'7-day weekly insights'**
  String get featInsightsTitle;

  /// No description provided for @featInsightsSub.
  ///
  /// In en, this message translates to:
  /// **'See your calorie sparkline and 7-day average at a glance.'**
  String get featInsightsSub;

  /// No description provided for @featAdFreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Ad-free experience'**
  String get featAdFreeTitle;

  /// No description provided for @featAdFreeSub.
  ///
  /// In en, this message translates to:
  /// **'No interstitial ads, no rewarded ads. Ever.'**
  String get featAdFreeSub;

  /// No description provided for @featSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support a solo developer'**
  String get featSupportTitle;

  /// No description provided for @featSupportSub.
  ///
  /// In en, this message translates to:
  /// **'PlateSimple is built and maintained by one person. Your subscription keeps it going.'**
  String get featSupportSub;

  /// No description provided for @loadPricingError.
  ///
  /// In en, this message translates to:
  /// **'Could not load pricing.\nCheck your connection and try again.'**
  String get loadPricingError;

  /// No description provided for @choosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose a plan'**
  String get choosePlan;

  /// No description provided for @alreadyPremium.
  ///
  /// In en, this message translates to:
  /// **'You\'re already Premium ✓'**
  String get alreadyPremium;

  /// No description provided for @subscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get subscribe;

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restorePurchases;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get termsOfUse;

  /// No description provided for @subsRenew.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions renew automatically. Cancel anytime in your device settings.'**
  String get subsRenew;

  /// No description provided for @premiumRestored.
  ///
  /// In en, this message translates to:
  /// **'Premium restored successfully!'**
  String get premiumRestored;

  /// No description provided for @noSubFound.
  ///
  /// In en, this message translates to:
  /// **'No active subscription found.'**
  String get noSubFound;

  /// Shown on the paywall when a subscription was bought with a pay-later method (cash voucher, bank transfer) that is not paid yet.
  ///
  /// In en, this message translates to:
  /// **'Payment pending. Premium unlocks automatically once it\'s paid.'**
  String get paymentPending;

  /// No description provided for @planYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get planYearly;

  /// No description provided for @planMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get planMonthly;

  /// No description provided for @bestValue.
  ///
  /// In en, this message translates to:
  /// **'BEST VALUE'**
  String get bestValue;

  /// No description provided for @billedYearly.
  ///
  /// In en, this message translates to:
  /// **'Billed once per year'**
  String get billedYearly;

  /// No description provided for @billedMonthly.
  ///
  /// In en, this message translates to:
  /// **'Billed monthly'**
  String get billedMonthly;

  /// No description provided for @freeTrial.
  ///
  /// In en, this message translates to:
  /// **'Free trial'**
  String get freeTrial;

  /// No description provided for @legendUnder.
  ///
  /// In en, this message translates to:
  /// **'Under'**
  String get legendUnder;

  /// No description provided for @legendOnTarget.
  ///
  /// In en, this message translates to:
  /// **'On target'**
  String get legendOnTarget;

  /// No description provided for @legendOver.
  ///
  /// In en, this message translates to:
  /// **'Over'**
  String get legendOver;

  /// No description provided for @notifTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to log your meals 🥗'**
  String get notifTitle;

  /// No description provided for @notifBody.
  ///
  /// In en, this message translates to:
  /// **'Keep your streak going — log what you ate today!'**
  String get notifBody;

  /// No description provided for @notifChannelName.
  ///
  /// In en, this message translates to:
  /// **'Daily Reminders'**
  String get notifChannelName;

  /// No description provided for @notifChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Reminds you to log your meals each day'**
  String get notifChannelDesc;

  /// No description provided for @servingOne.
  ///
  /// In en, this message translates to:
  /// **'1 serving'**
  String get servingOne;

  /// No description provided for @servingMany.
  ///
  /// In en, this message translates to:
  /// **'{count} servings'**
  String servingMany(String count);

  /// No description provided for @gramsPerServingLabel.
  ///
  /// In en, this message translates to:
  /// **'Serving size (g)'**
  String get gramsPerServingLabel;

  /// No description provided for @gramsPerServingHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. Lets amounts show as servings, e.g. 100 g (2 servings).'**
  String get gramsPerServingHint;

  /// No description provided for @unlockWithAdToday.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad to see it today'**
  String get unlockWithAdToday;

  /// No description provided for @unlockedForToday.
  ///
  /// In en, this message translates to:
  /// **'Unlocked for today'**
  String get unlockedForToday;

  /// No description provided for @unlockAdUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No video available right now. Try again in a moment.'**
  String get unlockAdUnavailable;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @sectionYourFoods.
  ///
  /// In en, this message translates to:
  /// **'Your foods'**
  String get sectionYourFoods;

  /// No description provided for @sectionOpenFoodFacts.
  ///
  /// In en, this message translates to:
  /// **'Open Food Facts'**
  String get sectionOpenFoodFacts;

  /// No description provided for @searchCachedLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved results'**
  String get searchCachedLabel;

  /// No description provided for @searchOfflineCached.
  ///
  /// In en, this message translates to:
  /// **'Offline · saved results'**
  String get searchOfflineCached;

  /// No description provided for @searchTypeMore.
  ///
  /// In en, this message translates to:
  /// **'Searching Open Food Facts as you type…'**
  String get searchTypeMore;

  /// No description provided for @searchEmptyPrompt.
  ///
  /// In en, this message translates to:
  /// **'Search Open Food Facts or scan a barcode.\nFoods you log will show up here.'**
  String get searchEmptyPrompt;

  /// No description provided for @noMatchFor.
  ///
  /// In en, this message translates to:
  /// **'No match for \"{query}\"'**
  String noMatchFor(String query);

  /// No description provided for @noMatchHint.
  ///
  /// In en, this message translates to:
  /// **'Add it yourself — it takes a few seconds and it\'s yours to reuse.'**
  String get noMatchHint;

  /// No description provided for @addAsCustomFood.
  ///
  /// In en, this message translates to:
  /// **'Add as custom food'**
  String get addAsCustomFood;

  /// No description provided for @quickAddCalories.
  ///
  /// In en, this message translates to:
  /// **'Quick add calories'**
  String get quickAddCalories;

  /// No description provided for @quickAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get quickAddTitle;

  /// No description provided for @quickAddNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get quickAddNameLabel;

  /// No description provided for @optionalMacros.
  ///
  /// In en, this message translates to:
  /// **'Macros (optional)'**
  String get optionalMacros;

  /// No description provided for @weightUnitTitle.
  ///
  /// In en, this message translates to:
  /// **'Weight unit'**
  String get weightUnitTitle;

  /// No description provided for @weightUnitSub.
  ///
  /// In en, this message translates to:
  /// **'For logging and the trend chart.'**
  String get weightUnitSub;

  /// No description provided for @goalsWeightSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log a weigh-in here or from Today. The trend chart is under History.'**
  String get goalsWeightSubtitle;

  /// No description provided for @weightTrendDays.
  ///
  /// In en, this message translates to:
  /// **'{n} days'**
  String weightTrendDays(int n);

  /// No description provided for @weightTrendChange.
  ///
  /// In en, this message translates to:
  /// **'{delta} over {days} days'**
  String weightTrendChange(String delta, int days);

  /// No description provided for @weightTrendNoChange.
  ///
  /// In en, this message translates to:
  /// **'Log again in a few days to see the change.'**
  String get weightTrendNoChange;

  /// No description provided for @weightTrendNeedMore.
  ///
  /// In en, this message translates to:
  /// **'Log your weight a couple more times and the trend will show here.'**
  String get weightTrendNeedMore;

  /// No description provided for @weightTrendTeaserSub.
  ///
  /// In en, this message translates to:
  /// **'30- and 90-day chart with a 7-day average that smooths out daily swings.'**
  String get weightTrendTeaserSub;

  /// No description provided for @weightTrendLoggedLegend.
  ///
  /// In en, this message translates to:
  /// **'Logged'**
  String get weightTrendLoggedLegend;

  /// No description provided for @weightTrendAverageLegend.
  ///
  /// In en, this message translates to:
  /// **'7-day average'**
  String get weightTrendAverageLegend;

  /// No description provided for @healthSyncSettingApple.
  ///
  /// In en, this message translates to:
  /// **'Sync with Apple Health'**
  String get healthSyncSettingApple;

  /// No description provided for @healthSyncSettingGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sync with Health Connect'**
  String get healthSyncSettingGoogle;

  /// No description provided for @healthSyncSettingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your health app in step with what you log here.'**
  String get healthSyncSettingSubtitle;

  /// No description provided for @healthSyncExplainApple.
  ///
  /// In en, this message translates to:
  /// **'When on, PlateSimple writes the calories, macros and weight you log to Apple Health, and reads your steps, active calories and weight from it. You choose exactly what to allow in the Health prompt. Nothing is sent anywhere else.'**
  String get healthSyncExplainApple;

  /// No description provided for @healthSyncExplainGoogle.
  ///
  /// In en, this message translates to:
  /// **'When on, PlateSimple writes the calories, macros and weight you log to Health Connect, and reads your active calories and weight from it. You choose exactly what to allow in the Health Connect prompt. Nothing is sent anywhere else.'**
  String get healthSyncExplainGoogle;

  /// No description provided for @healthSyncPremiumOnly.
  ///
  /// In en, this message translates to:
  /// **'Health sync is part of Premium.'**
  String get healthSyncPremiumOnly;

  /// No description provided for @healthSyncTeaserSub.
  ///
  /// In en, this message translates to:
  /// **'Send what you log to Apple Health or Health Connect, and bring steps and weight back.'**
  String get healthSyncTeaserSub;

  /// No description provided for @statWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get statWeight;

  /// No description provided for @healthWeightImported.
  ///
  /// In en, this message translates to:
  /// **'Weight from Health added to your log.'**
  String get healthWeightImported;

  /// No description provided for @healthAddWeightToLog.
  ///
  /// In en, this message translates to:
  /// **'Add {weight} to log'**
  String healthAddWeightToLog(String weight);

  /// No description provided for @featWeightTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'Weight trend'**
  String get featWeightTrendTitle;

  /// No description provided for @featWeightTrendSub.
  ///
  /// In en, this message translates to:
  /// **'30- and 90-day chart with a 7-day average and your change over the period.'**
  String get featWeightTrendSub;

  /// No description provided for @featHealthSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Health sync'**
  String get featHealthSyncTitle;

  /// No description provided for @featHealthSyncSub.
  ///
  /// In en, this message translates to:
  /// **'Logged calories and weight go to Apple Health or Health Connect; steps and weight come back.'**
  String get featHealthSyncSub;

  /// Settings entry that reopens the ad consent form (GDPR).
  ///
  /// In en, this message translates to:
  /// **'Privacy options'**
  String get privacyOptions;

  /// No description provided for @privacyOptionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Change your consent for personalised ads'**
  String get privacyOptionsSubtitle;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @appearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Follow your phone\'s setting or pick a look.'**
  String get appearanceSubtitle;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Celebration toast when the day's calories enter the 85-110% target window.
  ///
  /// In en, this message translates to:
  /// **'Right on target today. Nicely done!'**
  String get goalReachedToast;

  /// No description provided for @waterGoalToast.
  ///
  /// In en, this message translates to:
  /// **'Water goal reached. Cheers!'**
  String get waterGoalToast;

  /// Toast on Today after a food or recipe is logged.
  ///
  /// In en, this message translates to:
  /// **'{food} added to {meal}'**
  String foodLoggedToast(String food, String meal);

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// Title of the empty search state before anything is typed.
  ///
  /// In en, this message translates to:
  /// **'What\'s on your plate?'**
  String get searchStartTitle;

  /// No description provided for @mealEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet'**
  String get mealEmptyHint;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Line up the barcode inside the frame'**
  String get scanHint;

  /// No description provided for @torchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Flashlight'**
  String get torchTooltip;

  /// No description provided for @waterAddGlass.
  ///
  /// In en, this message translates to:
  /// **'Add a glass'**
  String get waterAddGlass;

  /// No description provided for @waterRemoveGlass.
  ///
  /// In en, this message translates to:
  /// **'Remove a glass'**
  String get waterRemoveGlass;

  /// Short badge on cards whose feature is part of Premium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumTag;

  /// Dialog title when a rewarded ad is requested but none is available.
  ///
  /// In en, this message translates to:
  /// **'No video right now'**
  String get adNotReadyTitle;

  /// Second line of the no-ad dialog: Premium as the alternative.
  ///
  /// In en, this message translates to:
  /// **'Premium unlocks this for good, with no ads.'**
  String get adNotReadyPremiumHint;

  /// Snackbar when the share sheet or an export fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t share right now. Please try again.'**
  String get shareFailed;

  /// Shown when the user turns on reminders but notification permission is denied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for PlateSimple. Turn them on in Settings to get reminders.'**
  String get reminderPermissionDenied;

  /// Subtitle of the Privacy Policy row in settings.
  ///
  /// In en, this message translates to:
  /// **'How PlateSimple handles your data'**
  String get privacyPolicySubtitle;

  /// Shown with a Retry button when a food search or barcode lookup fails because the food database could not be reached (offline or timed out).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the food database. Check your connection and try again.'**
  String get foodSearchUnreachable;

  /// Unit chip: one serving as the food declares it.
  ///
  /// In en, this message translates to:
  /// **'Serving'**
  String get unitServing;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @chooseDay.
  ///
  /// In en, this message translates to:
  /// **'Choose a day'**
  String get chooseDay;

  /// No description provided for @sameAsYesterday.
  ///
  /// In en, this message translates to:
  /// **'Same as yesterday'**
  String get sameAsYesterday;

  /// No description provided for @copyToToday.
  ///
  /// In en, this message translates to:
  /// **'Copy to today'**
  String get copyToToday;

  /// No description provided for @copiedToToday.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item copied to today.} other{{count} items copied to today.}}'**
  String copiedToToday(int count);

  /// No description provided for @productWithoutCalories.
  ///
  /// In en, this message translates to:
  /// **'This product has no calories in the database. Copy them from the pack.'**
  String get productWithoutCalories;

  /// No description provided for @recipeWithoutWeight.
  ///
  /// In en, this message translates to:
  /// **'The ingredients of this recipe have no weight yet. Edit the recipe first.'**
  String get recipeWithoutWeight;

  /// No description provided for @backupCreate.
  ///
  /// In en, this message translates to:
  /// **'Back up everything'**
  String get backupCreate;

  /// No description provided for @backupCreateSub.
  ///
  /// In en, this message translates to:
  /// **'One file with your diary, foods, recipes and settings'**
  String get backupCreateSub;

  /// No description provided for @backupSubject.
  ///
  /// In en, this message translates to:
  /// **'PlateSimple backup'**
  String get backupSubject;

  /// No description provided for @backupSaveHere.
  ///
  /// In en, this message translates to:
  /// **'Save on this device'**
  String get backupSaveHere;

  /// No description provided for @backupSend.
  ///
  /// In en, this message translates to:
  /// **'Send to another app'**
  String get backupSend;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get backupSaved;

  /// No description provided for @backupNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the backup. Please try again.'**
  String get backupNotSaved;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get backupRestore;

  /// No description provided for @backupRestoreSub.
  ///
  /// In en, this message translates to:
  /// **'Choose a file you saved earlier'**
  String get backupRestoreSub;

  /// No description provided for @restoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get restoreTitle;

  /// No description provided for @restoreMadeOn.
  ///
  /// In en, this message translates to:
  /// **'Made on {date}'**
  String restoreMadeOn(String date);

  /// No description provided for @restoreNote.
  ///
  /// In en, this message translates to:
  /// **'New items are added. What is already on this device stays as it is.'**
  String get restoreNote;

  /// No description provided for @restoreDiary.
  ///
  /// In en, this message translates to:
  /// **'Diary entries'**
  String get restoreDiary;

  /// No description provided for @restoreHere.
  ///
  /// In en, this message translates to:
  /// **'Already on this device'**
  String get restoreHere;

  /// No description provided for @restoreSettings.
  ///
  /// In en, this message translates to:
  /// **'Goals and settings'**
  String get restoreSettings;

  /// No description provided for @restoreSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Replaces your goals, units, reminder and appearance'**
  String get restoreSettingsSub;

  /// No description provided for @restoreUnreadable.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item can\'t be read and is left out.} other{{count} items can\'t be read and are left out.}}'**
  String restoreUnreadable(int count);

  /// No description provided for @restoreAllHere.
  ///
  /// In en, this message translates to:
  /// **'Everything in this backup is already on this device.'**
  String get restoreAllHere;

  /// No description provided for @restoreButton.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreButton;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get restoreDone;

  /// No description provided for @restoreNotABackup.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t a PlateSimple backup.'**
  String get restoreNotABackup;

  /// No description provided for @restoreTooNew.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of PlateSimple. Update the app first.'**
  String get restoreTooNew;

  /// No description provided for @restoreFavourites.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get restoreFavourites;

  /// No description provided for @targetWeight.
  ///
  /// In en, this message translates to:
  /// **'Target weight'**
  String get targetWeight;

  /// No description provided for @targetWeightSub.
  ///
  /// In en, this message translates to:
  /// **'Pick a weight to work towards and see when you\'ll get there.'**
  String get targetWeightSub;

  /// No description provided for @targetWeightNeeds.
  ///
  /// In en, this message translates to:
  /// **'Your age, height and activity are needed to plan this safely.'**
  String get targetWeightNeeds;

  /// No description provided for @targetWeightNow.
  ///
  /// In en, this message translates to:
  /// **'Your weight now'**
  String get targetWeightNow;

  /// No description provided for @targetWeightPace.
  ///
  /// In en, this message translates to:
  /// **'Change per week'**
  String get targetWeightPace;

  /// No description provided for @targetWeightToGo.
  ///
  /// In en, this message translates to:
  /// **'{weight} to go'**
  String targetWeightToGo(String weight);

  /// No description provided for @targetWeightAround.
  ///
  /// In en, this message translates to:
  /// **'Around {date}'**
  String targetWeightAround(String date);

  /// No description provided for @targetWeightSteady.
  ///
  /// In en, this message translates to:
  /// **'Holding steady'**
  String get targetWeightSteady;

  /// No description provided for @kcalADay.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal a day'**
  String kcalADay(int kcal);

  /// No description provided for @targetWeightUseGoal.
  ///
  /// In en, this message translates to:
  /// **'Use as my daily goal'**
  String get targetWeightUseGoal;

  /// No description provided for @targetWeightGoalNow.
  ///
  /// In en, this message translates to:
  /// **'Your daily goal is {kcal} kcal at the moment.'**
  String targetWeightGoalNow(int kcal);

  /// No description provided for @targetWeightTooLow.
  ///
  /// In en, this message translates to:
  /// **'That\'s below a healthy weight for your height. Choose {weight} or more.'**
  String targetWeightTooLow(String weight);

  /// No description provided for @targetWeightMinor.
  ///
  /// In en, this message translates to:
  /// **'You\'re still growing, so PlateSimple doesn\'t plan weight loss for you. If your weight worries you, talk to a doctor.'**
  String get targetWeightMinor;

  /// No description provided for @targetWeightLimited.
  ///
  /// In en, this message translates to:
  /// **'Eating less than this isn\'t healthy, so it goes slower than the pace you chose. Moving more helps.'**
  String get targetWeightLimited;

  /// No description provided for @targetWeightRemoved.
  ///
  /// In en, this message translates to:
  /// **'Target weight removed'**
  String get targetWeightRemoved;

  /// No description provided for @targetWeightReached.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached your target weight!'**
  String get targetWeightReached;

  /// No description provided for @targetWeightKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep this weight'**
  String get targetWeightKeep;

  /// No description provided for @targetWeightNew.
  ///
  /// In en, this message translates to:
  /// **'New target'**
  String get targetWeightNew;

  /// No description provided for @adaptiveGoal.
  ///
  /// In en, this message translates to:
  /// **'Adaptive goal'**
  String get adaptiveGoal;

  /// No description provided for @adaptiveGoalSub.
  ///
  /// In en, this message translates to:
  /// **'Learns what you really burn from your meals and weigh-ins, and checks your daily goal every week.'**
  String get adaptiveGoalSub;

  /// No description provided for @adaptiveMeals.
  ///
  /// In en, this message translates to:
  /// **'{count} of {needed} days with all your meals'**
  String adaptiveMeals(int count, int needed);

  /// No description provided for @adaptiveWeighIns.
  ///
  /// In en, this message translates to:
  /// **'{count} of {needed} weigh-ins'**
  String adaptiveWeighIns(int count, int needed);

  /// No description provided for @adaptiveMeasuring.
  ///
  /// In en, this message translates to:
  /// **'Log all your meals and weigh yourself a few times. After two weeks PlateSimple can tell what you really burn.'**
  String get adaptiveMeasuring;

  /// No description provided for @adaptiveBurns.
  ///
  /// In en, this message translates to:
  /// **'You burn about {kcal} kcal a day, not counting logged exercise.'**
  String adaptiveBurns(int kcal);

  /// No description provided for @adaptiveChange.
  ///
  /// In en, this message translates to:
  /// **'Your weight: {change} per week.'**
  String adaptiveChange(String change);

  /// No description provided for @adaptiveNewGoal.
  ///
  /// In en, this message translates to:
  /// **'New daily goal: {kcal} kcal'**
  String adaptiveNewGoal(int kcal);

  /// No description provided for @adaptiveUse.
  ///
  /// In en, this message translates to:
  /// **'Use this goal'**
  String get adaptiveUse;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @adaptiveFits.
  ///
  /// In en, this message translates to:
  /// **'Your daily goal still fits.'**
  String get adaptiveFits;

  /// No description provided for @adaptiveNextCheck.
  ///
  /// In en, this message translates to:
  /// **'Next check: {date}'**
  String adaptiveNextCheck(String date);

  /// No description provided for @adaptiveDueSub.
  ///
  /// In en, this message translates to:
  /// **'Your last weeks show that {kcal} kcal a day suits you better.'**
  String adaptiveDueSub(int kcal);

  /// No description provided for @nutrientFiber.
  ///
  /// In en, this message translates to:
  /// **'Fibre'**
  String get nutrientFiber;

  /// No description provided for @nutrientSugar.
  ///
  /// In en, this message translates to:
  /// **'Sugar'**
  String get nutrientSugar;

  /// No description provided for @nutrientSaturatedFat.
  ///
  /// In en, this message translates to:
  /// **'Saturated fat'**
  String get nutrientSaturatedFat;

  /// No description provided for @nutrientSalt.
  ///
  /// In en, this message translates to:
  /// **'Salt'**
  String get nutrientSalt;

  /// No description provided for @nutrientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Fibre, sugar and salt'**
  String get nutrientsTitle;

  /// No description provided for @nutrientsSub.
  ///
  /// In en, this message translates to:
  /// **'See how much fibre, sugar, saturated fat and salt your day adds up to.'**
  String get nutrientsSub;

  /// No description provided for @nutrientAtLeast.
  ///
  /// In en, this message translates to:
  /// **'at least {grams} g'**
  String nutrientAtLeast(String grams);

  /// No description provided for @nutrientAtMost.
  ///
  /// In en, this message translates to:
  /// **'at most {grams} g'**
  String nutrientAtMost(String grams);

  /// No description provided for @nutrientUnknown.
  ///
  /// In en, this message translates to:
  /// **'unknown'**
  String get nutrientUnknown;

  /// No description provided for @nutrientsKnown.
  ///
  /// In en, this message translates to:
  /// **'Stated for {known} of {total} foods. The real total can be higher.'**
  String nutrientsKnown(int known, int total);

  /// No description provided for @nutrientsNoneKnown.
  ///
  /// In en, this message translates to:
  /// **'The foods of this day don\'t state these values.'**
  String get nutrientsNoneKnown;

  /// No description provided for @nutrientsReference.
  ///
  /// In en, this message translates to:
  /// **'The daily amounts are the usual ones for an average adult.'**
  String get nutrientsReference;

  /// No description provided for @moreFromLabel.
  ///
  /// In en, this message translates to:
  /// **'More from the label'**
  String get moreFromLabel;

  /// No description provided for @moreFromLabelHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. Leave empty what the label doesn\'t say.'**
  String get moreFromLabelHint;

  /// No description provided for @sugarAboveCarbs.
  ///
  /// In en, this message translates to:
  /// **'Sugar is part of the carbohydrates, so it can\'t be more.'**
  String get sugarAboveCarbs;

  /// No description provided for @saturatedAboveFat.
  ///
  /// In en, this message translates to:
  /// **'Saturated fat is part of the fat, so it can\'t be more.'**
  String get saturatedAboveFat;

  /// No description provided for @editFoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit food'**
  String get editFoodTitle;

  /// No description provided for @deleteFoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this food?'**
  String get deleteFoodTitle;

  /// No description provided for @deleteFoodBody.
  ///
  /// In en, this message translates to:
  /// **'What you logged with it stays in your diary.'**
  String get deleteFoodBody;

  /// No description provided for @foodSaved.
  ///
  /// In en, this message translates to:
  /// **'Food saved'**
  String get foodSaved;

  /// No description provided for @barcodeKept.
  ///
  /// In en, this message translates to:
  /// **'Next time you scan {code}, this food comes up.'**
  String barcodeKept(String code);

  /// No description provided for @adaptiveMealsMissing.
  ///
  /// In en, this message translates to:
  /// **'Your diary adds up to less than a body needs, so some meals are probably missing. Log everything you eat and drink, and your real number will follow.'**
  String get adaptiveMealsMissing;

  /// No description provided for @mealRemindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Meal reminders'**
  String get mealRemindersTitle;

  /// No description provided for @mealRemindersSub.
  ///
  /// In en, this message translates to:
  /// **'Only when you haven\'t logged the meal yet'**
  String get mealRemindersSub;

  /// No description provided for @mealRemindersNote.
  ///
  /// In en, this message translates to:
  /// **'A meal that is already in your diary stays quiet. If you don\'t open the app for two weeks, the reminders stop by themselves.'**
  String get mealRemindersNote;

  /// No description provided for @mealReminderBreakfast.
  ///
  /// In en, this message translates to:
  /// **'What did you have for breakfast?'**
  String get mealReminderBreakfast;

  /// No description provided for @mealReminderLunch.
  ///
  /// In en, this message translates to:
  /// **'What did you have for lunch?'**
  String get mealReminderLunch;

  /// No description provided for @mealReminderDinner.
  ///
  /// In en, this message translates to:
  /// **'What did you have for dinner?'**
  String get mealReminderDinner;

  /// No description provided for @mealReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to add it to your diary.'**
  String get mealReminderBody;

  /// Read aloud for the button with the time of a meal reminder
  ///
  /// In en, this message translates to:
  /// **'{meal}: time'**
  String mealReminderTime(String meal);

  /// No description provided for @fastingTitle.
  ///
  /// In en, this message translates to:
  /// **'Fasting'**
  String get fastingTitle;

  /// No description provided for @fastingSub.
  ///
  /// In en, this message translates to:
  /// **'A timer for the hours between dinner and your next meal.'**
  String get fastingSub;

  /// No description provided for @fastingShow.
  ///
  /// In en, this message translates to:
  /// **'Show fasting timer'**
  String get fastingShow;

  /// No description provided for @fastingShowSub.
  ///
  /// In en, this message translates to:
  /// **'A card on the Today screen'**
  String get fastingShowSub;

  /// No description provided for @fastingNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Fasting isn\'t for everyone'**
  String get fastingNoteTitle;

  /// No description provided for @fastingNote.
  ///
  /// In en, this message translates to:
  /// **'Don\'t fast if you are pregnant or breastfeeding, or if you have or have had an eating disorder. With diabetes, another condition or regular medicine, ask your doctor first. Stop when you feel unwell.'**
  String get fastingNote;

  /// No description provided for @fastingTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get fastingTurnOn;

  /// No description provided for @fastingForAdults.
  ///
  /// In en, this message translates to:
  /// **'The fasting timer is for people of 18 and over.'**
  String get fastingForAdults;

  /// No description provided for @fastingUnderweight.
  ///
  /// In en, this message translates to:
  /// **'Your weight is below the healthy range for your height, so the fasting timer stays off.'**
  String get fastingUnderweight;

  /// No description provided for @fastingNotify.
  ///
  /// In en, this message translates to:
  /// **'Tell me when I reach my goal'**
  String get fastingNotify;

  /// No description provided for @fastHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String fastHours(int hours);

  /// No description provided for @fastLength.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String fastLength(int hours, int minutes);

  /// No description provided for @fastStart.
  ///
  /// In en, this message translates to:
  /// **'Start fast'**
  String get fastStart;

  /// No description provided for @fastEnd.
  ///
  /// In en, this message translates to:
  /// **'End fast'**
  String get fastEnd;

  /// No description provided for @fastStartedEarlier.
  ///
  /// In en, this message translates to:
  /// **'I started earlier'**
  String get fastStartedEarlier;

  /// No description provided for @fastEndedEarlier.
  ///
  /// In en, this message translates to:
  /// **'I ate earlier'**
  String get fastEndedEarlier;

  /// No description provided for @fastStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get fastStarted;

  /// No description provided for @fastUntil.
  ///
  /// In en, this message translates to:
  /// **'Goal: {hours}, until {time}'**
  String fastUntil(String hours, String time);

  /// No description provided for @fastReached.
  ///
  /// In en, this message translates to:
  /// **'Goal of {hours} reached. Eat when you like.'**
  String fastReached(String hours);

  /// No description provided for @fastLast.
  ///
  /// In en, this message translates to:
  /// **'Last time: {length}'**
  String fastLast(String length);

  /// No description provided for @fastRecent.
  ///
  /// In en, this message translates to:
  /// **'Your last fasts'**
  String get fastRecent;

  /// No description provided for @fastSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved: {length}'**
  String fastSaved(String length);

  /// No description provided for @fastTooShort.
  ///
  /// In en, this message translates to:
  /// **'Stopped. Less than an hour isn\'t saved.'**
  String get fastTooShort;

  /// No description provided for @fastForgotten.
  ///
  /// In en, this message translates to:
  /// **'Running since {day}. When did you eat again?'**
  String fastForgotten(String day);

  /// No description provided for @fastFood.
  ///
  /// In en, this message translates to:
  /// **'You logged food at {time}.'**
  String fastFood(String time);

  /// No description provided for @fastEndAt.
  ///
  /// In en, this message translates to:
  /// **'End at {time}'**
  String fastEndAt(String time);

  /// No description provided for @fastGoOn.
  ///
  /// In en, this message translates to:
  /// **'Still fasting'**
  String get fastGoOn;

  /// No description provided for @fastNotYet.
  ///
  /// In en, this message translates to:
  /// **'That time is still to come.'**
  String get fastNotYet;

  /// No description provided for @fastOverlap.
  ///
  /// In en, this message translates to:
  /// **'Your last fast was still running then.'**
  String get fastOverlap;

  /// No description provided for @fastNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ve fasted for {hours}'**
  String fastNotifTitle(String hours);

  /// No description provided for @fastNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Goal reached. Eat when you like, and end your fast in the app.'**
  String get fastNotifBody;

  /// No description provided for @fastDeleted.
  ///
  /// In en, this message translates to:
  /// **'Fast deleted'**
  String get fastDeleted;

  /// Header in the food search over foods without a label that come with the app: apple, boiled rice, fried egg.
  ///
  /// In en, this message translates to:
  /// **'Common foods'**
  String get sectionBasicFoods;

  /// Under that header.
  ///
  /// In en, this message translates to:
  /// **'Average values, also offline'**
  String get basicFoodsHint;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportTitle;

  /// No description provided for @reportSub.
  ///
  /// In en, this message translates to:
  /// **'Averages, meals, weekdays and the foods you log most, over 30 days, 3 months or a year.'**
  String get reportSub;

  /// No description provided for @reportMonths.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 month} other{{n} months}}'**
  String reportMonths(int n);

  /// No description provided for @reportPerDay.
  ///
  /// In en, this message translates to:
  /// **'Average per day'**
  String get reportPerDay;

  /// No description provided for @reportMore.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal more than in the period before'**
  String reportMore(String kcal);

  /// No description provided for @reportLess.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal less than in the period before'**
  String reportLess(String kcal);

  /// No description provided for @reportSame.
  ///
  /// In en, this message translates to:
  /// **'About the same as in the period before'**
  String get reportSame;

  /// No description provided for @reportLoggedDays.
  ///
  /// In en, this message translates to:
  /// **'Days with food logged'**
  String get reportLoggedDays;

  /// No description provided for @reportOnGoal.
  ///
  /// In en, this message translates to:
  /// **'Days around your goal of {goal} kcal'**
  String reportOnGoal(String goal);

  /// No description provided for @reportByMeal.
  ///
  /// In en, this message translates to:
  /// **'By meal'**
  String get reportByMeal;

  /// No description provided for @reportByWeekday.
  ///
  /// In en, this message translates to:
  /// **'By weekday'**
  String get reportByWeekday;

  /// No description provided for @reportFoods.
  ///
  /// In en, this message translates to:
  /// **'What you log most'**
  String get reportFoods;

  /// No description provided for @reportNote.
  ///
  /// In en, this message translates to:
  /// **'Today isn\'t over yet, so it doesn\'t count. Days without food in your diary are left out.'**
  String get reportNote;

  /// No description provided for @reportEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Not enough days yet'**
  String get reportEmptyTitle;

  /// No description provided for @reportEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'A report needs at least 3 days with food in your diary, not counting today.'**
  String get reportEmptyBody;

  /// No description provided for @macSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get macSettings;

  /// No description provided for @macPreviousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get macPreviousDay;

  /// No description provided for @macNextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get macNextDay;

  /// No description provided for @macSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search foods or type a barcode'**
  String get macSearchHint;

  /// No description provided for @macSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'Search Open Food Facts or type a barcode.\nFoods you log will show up here.'**
  String get macSearchEmpty;

  /// No description provided for @macBarcodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a barcode'**
  String get macBarcodeTitle;

  /// No description provided for @macBarcodeHint.
  ///
  /// In en, this message translates to:
  /// **'Digits under the bars'**
  String get macBarcodeHint;

  /// No description provided for @macBarcodeBody.
  ///
  /// In en, this message translates to:
  /// **'Type the digits under the bars and press Return. A USB scanner works too.'**
  String get macBarcodeBody;

  /// No description provided for @macBarcodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'A barcode has 8, 12, 13 or 14 digits. Check the number and try again.'**
  String get macBarcodeInvalid;

  /// No description provided for @macBarcodeKept.
  ///
  /// In en, this message translates to:
  /// **'Next time you enter {code}, this food comes up.'**
  String macBarcodeKept(String code);

  /// No description provided for @macChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get macChoose;

  /// No description provided for @macAddAgain.
  ///
  /// In en, this message translates to:
  /// **'Add as last time'**
  String get macAddAgain;

  /// No description provided for @macBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get macBack;

  /// No description provided for @macMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to {meal}'**
  String macMoveTo(String meal);

  /// No description provided for @macShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all ({count})'**
  String macShowAll(int count);

  /// No description provided for @macNoRecipes.
  ///
  /// In en, this message translates to:
  /// **'No recipes yet. Put together what you cook often and log it as one food.'**
  String get macNoRecipes;

  /// No description provided for @macWelcome.
  ///
  /// In en, this message translates to:
  /// **'Fast, clean calorie tracking.\nYour whole day in one window. No clutter.'**
  String get macWelcome;

  /// No description provided for @macSubsRenew.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions renew automatically. Cancel anytime in the App Store.'**
  String get macSubsRenew;

  /// No description provided for @macAppearanceSub.
  ///
  /// In en, this message translates to:
  /// **'Follow your Mac\'s setting or pick a look.'**
  String get macAppearanceSub;

  /// No description provided for @macReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Click to add it to your diary.'**
  String get macReminderBody;

  /// No description provided for @macRemindersOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for PlateSimple. Turn them on in System Settings to get reminders.'**
  String get macRemindersOff;

  /// No description provided for @macOpenSystemSettings.
  ///
  /// In en, this message translates to:
  /// **'Open System Settings'**
  String get macOpenSystemSettings;

  /// No description provided for @macPremiumEverywhere.
  ///
  /// In en, this message translates to:
  /// **'One subscription for your iPhone, iPad and Mac.'**
  String get macPremiumEverywhere;

  /// No description provided for @macManageSubscription.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get macManageSubscription;

  /// No description provided for @macExportSaved.
  ///
  /// In en, this message translates to:
  /// **'Export saved'**
  String get macExportSaved;

  /// No description provided for @macExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the export. Please try again.'**
  String get macExportFailed;

  /// No description provided for @macSaveHere.
  ///
  /// In en, this message translates to:
  /// **'Save here'**
  String get macSaveHere;

  /// No description provided for @macTrialDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day free} other{{count} days free}}'**
  String macTrialDays(int count);

  /// No description provided for @macUnsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Close without saving?'**
  String get macUnsavedTitle;

  /// No description provided for @macUnsavedBody.
  ///
  /// In en, this message translates to:
  /// **'What you entered here will be lost.'**
  String get macUnsavedBody;

  /// No description provided for @macDontSave.
  ///
  /// In en, this message translates to:
  /// **'Don\'t save'**
  String get macDontSave;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'ja',
    'nl',
    'pl',
    'pt',
    'tr',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'tr':
      return AppLocalizationsTr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
