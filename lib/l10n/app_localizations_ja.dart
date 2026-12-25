// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'PlateSimple';

  @override
  String get cancel => 'キャンセル';

  @override
  String get save => '保存';

  @override
  String get delete => '削除';

  @override
  String get update => '更新';

  @override
  String get reset => 'リセット';

  @override
  String get remove => '削除';

  @override
  String get edit => '編集';

  @override
  String get add => '追加';

  @override
  String get logAction => '記録';

  @override
  String get getStarted => 'はじめる';

  @override
  String get continueLabel => '次へ';

  @override
  String get letsGo => 'はじめましょう！';

  @override
  String get skipForNow => '今はスキップ';

  @override
  String get openSettings => '設定を開く';

  @override
  String get tryAgain => '再試行';

  @override
  String get navToday => '今日';

  @override
  String get navHistory => '履歴';

  @override
  String get navGoals => '目標';

  @override
  String get macroCalories => 'カロリー';

  @override
  String get macroProtein => 'たんぱく質';

  @override
  String get macroCarbs => '炭水化物';

  @override
  String get macroFat => '脂質';

  @override
  String get fieldCalories => 'カロリー';

  @override
  String get fieldProtein => 'たんぱく質';

  @override
  String get fieldCarbohydrates => '炭水化物';

  @override
  String get fieldFat => '脂質';

  @override
  String get fieldDailyCalories => '1日のカロリー';

  @override
  String get fieldProteinPct => 'たんぱく質 %';

  @override
  String get fieldCarbsPct => '炭水化物 %';

  @override
  String get fieldFatPct => '脂質 %';

  @override
  String get calculatedCalories => '計算されたカロリー';

  @override
  String get goalModeManual => '手動';

  @override
  String get goalModePercent => '% → マクロ';

  @override
  String get goalModeMacros => 'マクロ → kcal';

  @override
  String get goalModeManualDesc => 'カロリーとマクロのグラム数を直接入力します。';

  @override
  String get goalModePercentDesc => '合計カロリーと%配分を入力すると、グラム数がリアルタイムで計算されます。';

  @override
  String get goalModeMacrosDesc => 'マクロのグラム数を入力すると、合計カロリーがリアルタイムで計算されます。';

  @override
  String get pctTotalOk => '合計が100%です ✓';

  @override
  String pctTotalOff(int sum) {
    return '合計が$sum%です（100%にしてください）';
  }

  @override
  String pctHintProtein(int grams) {
    return '  → たんぱく質 $grams g';
  }

  @override
  String pctHintCarbs(int grams) {
    return '  → 炭水化物 $grams g';
  }

  @override
  String pctHintFat(int grams) {
    return '  → 脂質 $grams g';
  }

  @override
  String get welcomeTitle => 'PlateSimpleへようこそ';

  @override
  String get welcomeSubtitle => '速くてすっきりしたカロリー記録。\n無料のバーコードスキャン。余計なものなし。';

  @override
  String get onbSetGoalsTitle => '1日の目標を設定';

  @override
  String get onbSetGoalsSubtitle => '目標はいつでも変更できます。';

  @override
  String get onbStayOnTrackTitle => '継続しよう';

  @override
  String get onbStayOnTrackBody => '通知を許可すると、食事の記録をお知らせして連続記録を維持できます。';

  @override
  String get goalsDailyTargets => '1日の栄養目標';

  @override
  String get goalsChooseHow => '目標の設定方法を選んでください。';

  @override
  String get goalsCalcTdee => 'TDEE / BMI で計算';

  @override
  String get goalsSaveBtn => '目標を保存';

  @override
  String get goalsSavedSnack => '目標を保存しました！';

  @override
  String get waterTrackingTitle => '水分記録';

  @override
  String get waterTrackingSubtitle => 'ホーム画面で1日の水分摂取を記録します。';

  @override
  String get waterShowTracker => '水分トラッカーを表示';

  @override
  String get waterShowTrackerSub => '「今日」画面に水分カードを表示します';

  @override
  String get waterDailyGoal => '1日の目標';

  @override
  String get waterGlassesUnit => '杯';

  @override
  String get water => '水分';

  @override
  String waterCount(int glasses, int goal) {
    return '$glasses / $goal 杯';
  }

  @override
  String get resetWaterTitle => '水分をリセットしますか？';

  @override
  String get resetWaterBody => '今日の水分カウントを0に戻しますか？';

  @override
  String get reminderTitle => '毎日のリマインダー';

  @override
  String get reminderSubtitle => '食事の記録を毎日お知らせします。';

  @override
  String get reminderEnable => 'リマインダーを有効化';

  @override
  String get reminderEnableSub => '毎日通知を送ります';

  @override
  String get reminderTimeLabel => 'リマインダーの時刻';

  @override
  String get feedbackTitle => 'フィードバック';

  @override
  String get feedbackBody =>
      '個人開発者です。あなたのフィードバックがPlateSimpleの改善に役立ちます。1分もかかりません！';

  @override
  String get feedbackShare => 'フィードバックを送る';

  @override
  String get rateApp => 'PlateSimple を評価';

  @override
  String get rateAppSub => 'レビューは他の方が PlateSimple を見つける助けになります';

  @override
  String get dataExportTitle => 'バックアップと書き出し';

  @override
  String get dataExportSubtitle => 'データはこの端末の中だけにあります。安全な場所にコピーを残しておきましょう。';

  @override
  String get exportCsv => 'CSVでエクスポート';

  @override
  String get exportCsvSub => '表計算ソフト対応の形式';

  @override
  String get aboutTitle => 'PlateSimpleについて';

  @override
  String get moreFromZiba => 'ZiBa のその他のアプリ';

  @override
  String appVersion(String version) {
    return 'バージョン $version';
  }

  @override
  String get foodDataCredit =>
      '食品データは Open Food Facts（openfoodfacts.org）が提供しています。みんなで作るオープンなデータベースです。';

  @override
  String get premiumBannerUpgradeTitle => 'プレミアムにアップグレード';

  @override
  String get premiumBannerMemberTitle => 'あなたはプレミアム会員です';

  @override
  String get premiumBannerUpgradeSub => '週間インサイト・体重の推移・ヘルス同期・広告なし';

  @override
  String get premiumBannerMemberSub => '週間インサイト・体重の推移・ヘルス同期・広告なし';

  @override
  String get tdeeTitle => 'TDEE計算機';

  @override
  String get tdeeSubtitle => '情報を入力して総消費カロリーを計算し、カロリー目標を自動設定します。';

  @override
  String get sexMale => '男性';

  @override
  String get sexFemale => '女性';

  @override
  String get fieldAge => '年齢';

  @override
  String get fieldHeight => '身長';

  @override
  String get fieldWeight => '体重';

  @override
  String get unitYears => '歳';

  @override
  String get activityLevelLabel => '活動レベル';

  @override
  String get goalLabel => '目標';

  @override
  String get calculate => '計算';

  @override
  String get tdeeInvalid => 'すべての項目に有効な値を入力してください。';

  @override
  String get yourResults => '結果';

  @override
  String get bmrLabel => 'BMR（基礎代謝量）';

  @override
  String get tdeeMaintenance => 'TDEE（維持）';

  @override
  String get tdeeNoteUnderweight => '体重がすでに低めなので、減らすのではなく維持する目標にしています。';

  @override
  String get tdeeNoteMinor => '成長期なので、カロリーを減らさず、必要な量をとる目標にしています。';

  @override
  String get bmiLabel => 'BMI';

  @override
  String get suggestedGoals => '推奨目標';

  @override
  String get applyGoals => 'この目標を適用';

  @override
  String get tdeeAppliedSnack => 'TDEE計算機から目標を更新しました！';

  @override
  String get activitySedentary => '座りがち（運動ほぼなし）';

  @override
  String get activityLight => '軽い活動（週1〜3日）';

  @override
  String get activityModerate => '中程度の活動（週3〜5日）';

  @override
  String get activityVery => '活発（週6〜7日）';

  @override
  String get activityExtra => '非常に活発（肉体労働＋トレーニング）';

  @override
  String get goalLose => '減量';

  @override
  String get goalMaintain => '体重維持';

  @override
  String get goalGain => '増量';

  @override
  String get bmiUnderweight => '低体重';

  @override
  String get bmiNormal => '標準体重';

  @override
  String get bmiOverweight => '過体重';

  @override
  String get bmiObese => '肥満';

  @override
  String get todayShareTooltip => '今日をシェア';

  @override
  String get todayCopyTooltip => '昨日の食事をコピー';

  @override
  String get logFood => '食事を記録';

  @override
  String get emptyTodayTitle => '今日はまだ記録がありません';

  @override
  String get emptyTodayBody => '最初の食事を記録して、カロリーとマクロの管理を始めましょう。';

  @override
  String get copyYesterdayTitle => '昨日をコピーしますか？';

  @override
  String copyYesterdayBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '昨日の$count件を今日にコピーしますか？',
    );
    return '$_temp0';
  }

  @override
  String get copyYesterdayNone => '昨日は記録がありません。';

  @override
  String get copyAction => 'コピー';

  @override
  String copiedSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '昨日の$count件をコピーしました。',
    );
    return '$_temp0';
  }

  @override
  String get kcalEaten => 'kcal 摂取';

  @override
  String get netKcal => '正味 kcal';

  @override
  String kcalLeft(int n) {
    return '残り $n';
  }

  @override
  String kcalOver(int n) {
    return '$n オーバー';
  }

  @override
  String kcalBurnedLine(int n) {
    return '−$n 消費';
  }

  @override
  String get bodyWeight => '体重';

  @override
  String get notLoggedToday => '今日は未記録';

  @override
  String get logWeight => '体重を記録';

  @override
  String get weightInvalid => '有効な体重を入力してください。';

  @override
  String weightSubtitleToday(String kg) {
    return '$kg  ·  今日記録';
  }

  @override
  String weightSubtitleDate(String kg, String date) {
    return '$kg  ·  $date 記録';
  }

  @override
  String get healthSync => 'ヘルス同期';

  @override
  String get healthConnectApple => 'Apple ヘルスケアと連携して、消費カロリーを取り込み、栄養データを同期します。';

  @override
  String get healthConnectGoogle => 'ヘルスコネクトと連携して、消費カロリーを取り込み、栄養データを同期します。';

  @override
  String get connectHealth => 'ヘルスケアと連携';

  @override
  String get healthDeniedIos =>
      '設定 → プライバシーとセキュリティ → ヘルスケア → PlateSimple でアクセスを許可してください。';

  @override
  String get healthDeniedAndroid => 'ヘルスコネクトを開いて、PlateSimple に権限を許可してください。';

  @override
  String get statSteps => '歩数';

  @override
  String get statBurned => '消費';

  @override
  String get syncNutrition => '栄養データをヘルスケアに同期';

  @override
  String get healthSynced => '栄養データをヘルスケアに同期しました！';

  @override
  String get healthWriteFailed => 'ヘルスケアに書き込めませんでした。';

  @override
  String get healthNotGranted => 'ヘルスケアへのアクセスが許可されていません。権限を確認してください。';

  @override
  String get activity => 'アクティビティ';

  @override
  String get noActivityToday => '今日のアクティビティ記録はありません。';

  @override
  String get addActivity => 'アクティビティを追加';

  @override
  String get logActivityTitle => 'アクティビティを記録';

  @override
  String get presets => 'プリセット';

  @override
  String get manual => '手動';

  @override
  String get activityNameLabel => 'アクティビティ名';

  @override
  String get activityNameHint => '例：サッカー、ダンス…';

  @override
  String get caloriesBurnedLabel => '消費カロリー';

  @override
  String get durationLabel => '時間';

  @override
  String estimatedBurned(int n) {
    return '推定：約 $n kcal 消費';
  }

  @override
  String get enterValidDuration => '有効な時間を入力してください。';

  @override
  String get enterCaloriesBurned => '消費カロリーを入力してください。';

  @override
  String get selectActivityFirst => '先にアクティビティを選択してください。';

  @override
  String get customActivity => 'カスタムアクティビティ';

  @override
  String get actWalking => 'ウォーキング';

  @override
  String get actRunning => 'ランニング';

  @override
  String get actCycling => 'サイクリング';

  @override
  String get actSwimming => '水泳';

  @override
  String get actWeightTraining => '筋トレ';

  @override
  String get actYoga => 'ヨガ';

  @override
  String get actHIIT => 'HIIT';

  @override
  String get actHiking => 'ハイキング';

  @override
  String get mealBreakfast => '朝食';

  @override
  String get mealLunch => '昼食';

  @override
  String get mealDinner => '夕食';

  @override
  String get mealSnack => '間食';

  @override
  String get deleteEntryTitle => '項目を削除しますか？';

  @override
  String deleteEntryBody(String name, String meal) {
    return '$mealから「$name」を削除しますか？';
  }

  @override
  String get tapToEdit => 'タップで編集';

  @override
  String get servingSizeLabel => '分量';

  @override
  String get addFoodTitle => '食事を追加';

  @override
  String get pickIngredientTitle => '材料を選択';

  @override
  String get tabSearch => '検索';

  @override
  String get tabRecentFav => '最近・お気に入り';

  @override
  String get tabRecipes => 'レシピ';

  @override
  String get tabMyFoods => 'マイ食品';

  @override
  String get searchHint => '食品を検索…';

  @override
  String get scanTooltip => 'バーコードをスキャン';

  @override
  String get createCustomFood => 'カスタム食品を作成';

  @override
  String get sectionFavourites => 'お気に入り ⭐';

  @override
  String get sectionRecent => '最近';

  @override
  String get noFoodsYet => 'まだ食品がありません。';

  @override
  String get unlockScannerTitle => 'バーコードスキャナーを解除';

  @override
  String get unlockScannerBody => '短い広告を見ると、その日の残りの時間バーコードスキャナーが使えます。';

  @override
  String get watchAd => '広告を見る';

  @override
  String get adUnavailable => '現在広告を利用できません。少し後でお試しください。';

  @override
  String get productNotFound => 'データベースに製品が見つかりません。';

  @override
  String get createNewRecipe => '新しいレシピを作成';

  @override
  String get noRecipesYet => 'まだレシピがありません。\n「新しいレシピを作成」をタップして始めましょう。';

  @override
  String recipePerServing(int kcal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count食分',
    );
    return '$kcal kcal/1食分  ·  $_temp0';
  }

  @override
  String recipeKcalPerServing(int kcal) {
    return '1食分あたり $kcal kcal';
  }

  @override
  String get servingsToLog => '記録する食数';

  @override
  String get createRecipeTitle => 'レシピを作成';

  @override
  String get editRecipeTitle => 'レシピを編集';

  @override
  String get recipeNameLabel => 'レシピ名';

  @override
  String get recipeNameRequired => 'レシピ名は必須です。';

  @override
  String get recipeDescLabel => '説明（任意）';

  @override
  String get servingsLabel => '食数';

  @override
  String get ingredients => '材料';

  @override
  String get addAtLeastOne => '材料を1つ以上追加してください。';

  @override
  String get noIngredientsYet => 'まだ材料がありません。';

  @override
  String get nutritionSummary => '栄養サマリー';

  @override
  String get total => '合計';

  @override
  String get perServing => '1食分あたり';

  @override
  String perServingCount(int count) {
    return '1食分あたり（$count食分）';
  }

  @override
  String get createCustomFoodTitle => 'カスタム食品を作成';

  @override
  String get foodDetailsSection => '食品の詳細';

  @override
  String get valuesPer100 => '値は100g/100mlあたりです。';

  @override
  String get foodNameLabel => '食品名';

  @override
  String get brandOptional => 'ブランド（任意）';

  @override
  String get nutritionPer100 => '100gあたりの栄養';

  @override
  String get fieldRequired => '必須';

  @override
  String get enterValidNumber => '有効な数値を入力してください';

  @override
  String get saveAndLog => '保存して分量を記録';

  @override
  String get removeFavourite => 'お気に入りから削除';

  @override
  String get addToFavourites => 'お気に入りに追加';

  @override
  String get servingSizeG => '分量（g）';

  @override
  String get unitGram => 'グラム';

  @override
  String get unitTablespoon => '大さじ';

  @override
  String get unitTeaspoon => '小さじ';

  @override
  String get unitCup => 'カップ';

  @override
  String get unitPiece => '個';

  @override
  String approxGrams(int grams) {
    return '≈ $grams g';
  }

  @override
  String get addToLabel => '追加先';

  @override
  String addToMeal(String meal) {
    return '$mealに追加';
  }

  @override
  String get scanBarcodeTitle => 'バーコードをスキャン';

  @override
  String get historyTitle => '履歴';

  @override
  String get noLoggedDays => 'まだ記録した日がありません。';

  @override
  String get noEntriesThatDay => 'この日に記録された食品はありません。';

  @override
  String get today => '今日';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件',
    );
    return '$_temp0';
  }

  @override
  String get weeklyInsights => '週間インサイト';

  @override
  String get premiumFeature => 'プレミアム機能';

  @override
  String get upgradeToPremium => 'プレミアムにアップグレード';

  @override
  String get sevenDayAverage => '7日間の平均';

  @override
  String kcalAvg(int n) {
    return '平均 $n kcal';
  }

  @override
  String get kcalAvgEmpty => '平均 — kcal';

  @override
  String get weightTrend => '体重の推移';

  @override
  String get prevMonth => '前の月';

  @override
  String get nextMonth => '次の月';

  @override
  String get shareDayTitle => '今日をシェア';

  @override
  String dayStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日',
    );
    return '$_temp0';
  }

  @override
  String get goalHit => '目標達成！';

  @override
  String ofGoal(int n) {
    return '目標 $n 中';
  }

  @override
  String get trackedWith => 'PlateSimpleで記録';

  @override
  String get preparing => '準備中…';

  @override
  String get share => 'シェア';

  @override
  String shareText(String url) {
    return '今日の栄養 — PlateSimpleで記録 🥗\n$url';
  }

  @override
  String get premiumTitle => 'PlateSimple プレミアム';

  @override
  String get premiumSubtitle => '週間インサイト・体重の推移・ヘルス同期・広告なし';

  @override
  String get featInsightsTitle => '週間インサイト（7日間）';

  @override
  String get featInsightsSub => 'カロリーの推移グラフと7日間の平均をひと目で確認。';

  @override
  String get featAdFreeTitle => '広告なし';

  @override
  String get featAdFreeSub => 'インタースティシャル広告もリワード広告も一切なし。';

  @override
  String get featSupportTitle => '個人開発者を応援';

  @override
  String get featSupportSub => 'PlateSimpleは一人で開発・運営しています。あなたの登録が継続を支えます。';

  @override
  String get loadPricingError => '価格を読み込めませんでした。\n接続を確認して再試行してください。';

  @override
  String get choosePlan => 'プランを選択';

  @override
  String get alreadyPremium => 'すでにプレミアムです ✓';

  @override
  String get subscribe => '登録する';

  @override
  String get restorePurchases => '購入を復元';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get termsOfUse => '利用規約';

  @override
  String get subsRenew => 'サブスクリプションは自動更新されます。デバイスの設定でいつでもキャンセルできます。';

  @override
  String get premiumRestored => 'プレミアムを復元しました！';

  @override
  String get noSubFound => '有効なサブスクリプションが見つかりません。';

  @override
  String get paymentPending => 'お支払い待ちです。お支払いが完了すると、プレミアムが自動的に有効になります。';

  @override
  String get planYearly => '年額';

  @override
  String get planMonthly => '月額';

  @override
  String get bestValue => 'おトク';

  @override
  String get billedYearly => '年1回の請求';

  @override
  String get billedMonthly => '毎月の請求';

  @override
  String get freeTrial => '無料トライアル';

  @override
  String get legendUnder => '不足';

  @override
  String get legendOnTarget => '目標どおり';

  @override
  String get legendOver => '超過';

  @override
  String get notifTitle => '食事を記録する時間です 🥗';

  @override
  String get notifBody => '連続記録を続けよう — 今日食べたものを記録しましょう！';

  @override
  String get notifChannelName => '毎日のリマインダー';

  @override
  String get notifChannelDesc => '毎日、食事の記録をお知らせします';

  @override
  String get servingOne => '1食分';

  @override
  String servingMany(String count) {
    return '$count食分';
  }

  @override
  String get gramsPerServingLabel => '1食分のグラム数';

  @override
  String get gramsPerServingHint => '任意。分量を「100 g（2食分）」のように表示できます。';

  @override
  String get unlockWithAdToday => '広告を見て今日だけ表示';

  @override
  String get unlockedForToday => '今日だけ利用可能';

  @override
  String get unlockAdUnavailable => '今は動画を表示できません。少し後でもう一度お試しください。';

  @override
  String get retry => '再試行';

  @override
  String get sectionYourFoods => 'あなたの食品';

  @override
  String get sectionOpenFoodFacts => 'Open Food Facts';

  @override
  String get searchCachedLabel => '保存済みの結果';

  @override
  String get searchOfflineCached => 'オフライン・保存済みの結果';

  @override
  String get searchTypeMore => '入力に合わせてOpen Food Factsを検索しています…';

  @override
  String get searchEmptyPrompt =>
      'Open Food Factsを検索するか、バーコードをスキャンしてください。\n記録した食品はここに表示されます。';

  @override
  String noMatchFor(String query) {
    return '「$query」に一致する食品はありません';
  }

  @override
  String get noMatchHint => '自分で追加できます。数秒で済み、あとから再利用できます。';

  @override
  String get addAsCustomFood => 'カスタム食品として追加';

  @override
  String get quickAddCalories => 'カロリーをすばやく追加';

  @override
  String get quickAddTitle => 'クイック追加';

  @override
  String get quickAddNameLabel => '名前（任意）';

  @override
  String get optionalMacros => 'マクロ（任意）';

  @override
  String get weightUnitTitle => '体重の単位';

  @override
  String get weightUnitSub => '記録と推移グラフに使います。';

  @override
  String get goalsWeightSubtitle => 'ここか「今日」画面から体重を記録できます。推移グラフは「履歴」にあります。';

  @override
  String weightTrendDays(int n) {
    return '$n日間';
  }

  @override
  String weightTrendChange(String delta, int days) {
    return '$days日間で $delta';
  }

  @override
  String get weightTrendNoChange => '数日後にもう一度記録すると変化が表示されます。';

  @override
  String get weightTrendNeedMore => '体重をあと数回記録すると、ここに推移が表示されます。';

  @override
  String get weightTrendTeaserSub => '日々のばらつきをならす7日間平均つきの、30日・90日グラフ。';

  @override
  String get weightTrendLoggedLegend => '記録';

  @override
  String get weightTrendAverageLegend => '7日間平均';

  @override
  String get healthSyncSettingApple => 'Apple ヘルスケアと同期';

  @override
  String get healthSyncSettingGoogle => 'ヘルスコネクトと同期';

  @override
  String get healthSyncSettingSubtitle => 'ここで記録した内容をヘルスアプリにも反映します。';

  @override
  String get healthSyncExplainApple =>
      'オンにすると、PlateSimple は記録したカロリー・栄養素・体重を Apple ヘルスケアに書き込み、歩数・アクティブカロリー・体重を読み取ります。何を許可するかはヘルスケアの確認画面で選べます。他の場所には送信されません。';

  @override
  String get healthSyncExplainGoogle =>
      'オンにすると、PlateSimple は記録したカロリー・栄養素・体重をヘルスコネクトに書き込み、アクティブカロリーと体重を読み取ります。何を許可するかはヘルスコネクトの確認画面で選べます。他の場所には送信されません。';

  @override
  String get healthSyncPremiumOnly => 'ヘルス同期はプレミアム機能です。';

  @override
  String get healthSyncTeaserSub => '記録を Apple ヘルスケアやヘルスコネクトに送り、歩数と体重を取り込みます。';

  @override
  String get statWeight => '体重';

  @override
  String get healthWeightImported => 'ヘルスケアの体重を記録に追加しました。';

  @override
  String healthAddWeightToLog(String weight) {
    return '$weight を記録に追加';
  }

  @override
  String get featWeightTrendTitle => '体重の推移';

  @override
  String get featWeightTrendSub => '7日間平均と期間中の変化がわかる、30日・90日グラフ。';

  @override
  String get featHealthSyncTitle => 'ヘルス同期';

  @override
  String get featHealthSyncSub =>
      '記録したカロリーと体重を Apple ヘルスケアやヘルスコネクトへ。歩数と体重を取り込みます。';

  @override
  String get privacyOptions => 'プライバシー設定';

  @override
  String get privacyOptionsSubtitle => 'パーソナライズ広告への同意を変更';

  @override
  String get appearanceTitle => '外観';

  @override
  String get appearanceSubtitle => '端末の設定に合わせるか、表示を選びます。';

  @override
  String get themeSystem => 'システム';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get goalReachedToast => '今日は目標どおり。よくできました！';

  @override
  String get waterGoalToast => '水分目標を達成。乾杯！';

  @override
  String foodLoggedToast(String food, String meal) {
    return '$foodを$mealに追加しました';
  }

  @override
  String get greetingMorning => 'おはようございます';

  @override
  String get greetingAfternoon => 'こんにちは';

  @override
  String get greetingEvening => 'こんばんは';

  @override
  String get searchStartTitle => 'お皿には何がありますか？';

  @override
  String get mealEmptyHint => 'まだありません';

  @override
  String get scanHint => 'バーコードを枠内に合わせてください';

  @override
  String get torchTooltip => 'ライト';

  @override
  String get waterAddGlass => '1杯追加';

  @override
  String get waterRemoveGlass => '1杯減らす';

  @override
  String get premiumTag => 'プレミアム';

  @override
  String get adNotReadyTitle => '今は動画がありません';

  @override
  String get adNotReadyPremiumHint => 'プレミアムなら広告なしでずっと使えます。';

  @override
  String get shareFailed => '共有できませんでした。もう一度お試しください。';

  @override
  String get reminderPermissionDenied =>
      'PlateSimpleの通知がオフになっています。リマインダーを受け取るには、設定で通知をオンにしてください。';

  @override
  String get privacyPolicySubtitle => 'PlateSimpleによるデータの取り扱い';

  @override
  String get foodSearchUnreachable =>
      '食品データベースに接続できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get unitServing => '食分';

  @override
  String get yesterday => '昨日';

  @override
  String get undo => '元に戻す';

  @override
  String get chooseDay => '日付を選ぶ';

  @override
  String get sameAsYesterday => '昨日と同じ';

  @override
  String get copyToToday => '今日にコピー';

  @override
  String copiedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件を今日にコピーしました。',
    );
    return '$_temp0';
  }

  @override
  String get productWithoutCalories => 'この商品はカロリーが登録されていません。パッケージの表示を入力してください。';

  @override
  String get recipeWithoutWeight => 'このレシピの材料にはまだ重さがありません。先にレシピを編集してください。';

  @override
  String get backupCreate => 'すべてバックアップ';

  @override
  String get backupCreateSub => '記録、食品、レシピ、設定を1つのファイルに';

  @override
  String get backupSubject => 'PlateSimpleのバックアップ';

  @override
  String get backupSaveHere => 'この端末に保存';

  @override
  String get backupSend => '他のアプリに送る';

  @override
  String get backupSaved => 'バックアップを保存しました';

  @override
  String get backupNotSaved => 'バックアップを保存できませんでした。もう一度お試しください。';

  @override
  String get backupRestore => 'バックアップから復元';

  @override
  String get backupRestoreSub => '前に保存したファイルを選びます';

  @override
  String get restoreTitle => 'このバックアップを復元しますか？';

  @override
  String restoreMadeOn(String date) {
    return '$dateに作成';
  }

  @override
  String get restoreNote => '新しいものだけを追加します。この端末にあるデータはそのまま残ります。';

  @override
  String get restoreDiary => '食事の記録';

  @override
  String get restoreHere => 'この端末にあります';

  @override
  String get restoreSettings => '目標と設定';

  @override
  String get restoreSettingsSub => '目標、単位、リマインダー、外観を置き換えます';

  @override
  String restoreUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '読み取れない$count件は復元されません。',
    );
    return '$_temp0';
  }

  @override
  String get restoreAllHere => 'このバックアップの内容は、すべてこの端末にあります。';

  @override
  String get restoreButton => '復元する';

  @override
  String get restoreDone => 'バックアップを復元しました';

  @override
  String get restoreNotABackup => 'PlateSimpleのバックアップではないファイルです。';

  @override
  String get restoreTooNew =>
      '新しいバージョンのPlateSimpleで作られたバックアップです。先にアプリを更新してください。';

  @override
  String get restoreFavourites => 'お気に入り';

  @override
  String get targetWeight => '目標体重';

  @override
  String get targetWeightSub => '目指す体重を決めると、いつごろ届くかがわかります。';

  @override
  String get targetWeightNeeds => '無理のない計画を立てるために、年齢・身長・活動レベルを入力してください。';

  @override
  String get targetWeightNow => '今の体重';

  @override
  String get targetWeightPace => '1週間のペース';

  @override
  String targetWeightToGo(String weight) {
    return 'あと$weight';
  }

  @override
  String targetWeightAround(String date) {
    return '$dateごろ';
  }

  @override
  String get targetWeightSteady => '維持';

  @override
  String kcalADay(int kcal) {
    return '1日 $kcal kcal';
  }

  @override
  String get targetWeightUseGoal => '1日の目標にする';

  @override
  String targetWeightGoalNow(int kcal) {
    return '今の1日の目標は$kcal kcalです。';
  }

  @override
  String targetWeightTooLow(String weight) {
    return '身長に対して健康的な体重を下回っています。$weight以上にしてください。';
  }

  @override
  String get targetWeightMinor =>
      '成長期のため、PlateSimpleでは減量の計画は立てられません。体重が気になるときは、医師に相談してください。';

  @override
  String get targetWeightLimited =>
      'これより減らすのは健康的ではないため、選んだペースよりゆっくりになります。体を動かすと近づきやすくなります。';

  @override
  String get targetWeightRemoved => '目標体重を削除しました';

  @override
  String get targetWeightReached => '目標体重を達成しました！';

  @override
  String get targetWeightKeep => 'この体重を維持';

  @override
  String get targetWeightNew => '新しい目標';

  @override
  String get adaptiveGoal => '目標の自動調整';

  @override
  String get adaptiveGoalSub => '食事と体重の記録から実際の消費カロリーを割り出し、毎週1日の目標を見直します。';

  @override
  String adaptiveMeals(int count, int needed) {
    return 'すべての食事を記録した日：$count/$needed日';
  }

  @override
  String adaptiveWeighIns(int count, int needed) {
    return '体重の記録：$count/$needed回';
  }

  @override
  String get adaptiveMeasuring =>
      '食事をすべて記録し、何度か体重を量りましょう。2週間ほどで実際の消費カロリーがわかります。';

  @override
  String adaptiveBurns(int kcal) {
    return '記録した運動を除いて、1日に約$kcal kcalを消費しています。';
  }

  @override
  String adaptiveChange(String change) {
    return '体重の変化：週に$change';
  }

  @override
  String adaptiveNewGoal(int kcal) {
    return '新しい1日の目標：$kcal kcal';
  }

  @override
  String get adaptiveUse => 'この目標にする';

  @override
  String get notNow => '今はしない';

  @override
  String get adaptiveFits => '今の1日の目標のままで大丈夫です。';

  @override
  String adaptiveNextCheck(String date) {
    return '次の見直し：$date';
  }

  @override
  String adaptiveDueSub(int kcal) {
    return 'ここ数週間の記録から、1日$kcal kcalのほうが合っています。';
  }

  @override
  String get nutrientFiber => '食物繊維';

  @override
  String get nutrientSugar => '糖類';

  @override
  String get nutrientSaturatedFat => '飽和脂肪酸';

  @override
  String get nutrientSalt => '食塩';

  @override
  String get nutrientsTitle => '食物繊維・糖類・食塩';

  @override
  String get nutrientsSub => '食物繊維、糖類、飽和脂肪酸、食塩の1日の合計がわかります。';

  @override
  String nutrientAtLeast(String grams) {
    return '$grams g以上';
  }

  @override
  String nutrientAtMost(String grams) {
    return '$grams g以下';
  }

  @override
  String get nutrientUnknown => '不明';

  @override
  String nutrientsKnown(int known, int total) {
    return '$total品中$known品に記載があります。実際の合計はこれより多い場合があります。';
  }

  @override
  String get nutrientsNoneKnown => 'この日の食品には、これらの値の記載がありません。';

  @override
  String get nutrientsReference => '1日の量は、平均的な大人の一般的な目安です。';

  @override
  String get moreFromLabel => 'そのほかの成分表示';

  @override
  String get moreFromLabelHint => '任意です。表示がない項目は空欄のままにしてください。';

  @override
  String get sugarAboveCarbs => '糖類は炭水化物の一部なので、それより多くはなりません。';

  @override
  String get saturatedAboveFat => '飽和脂肪酸は脂質の一部なので、それより多くはなりません。';

  @override
  String get editFoodTitle => '食品を編集';

  @override
  String get deleteFoodTitle => 'この食品を削除しますか？';

  @override
  String get deleteFoodBody => 'これまでの記録はそのまま残ります。';

  @override
  String get foodSaved => '食品を保存しました';

  @override
  String barcodeKept(String code) {
    return '次に $code をスキャンすると、この食品が表示されます。';
  }

  @override
  String get adaptiveMealsMissing =>
      '記録の合計が、体に必要なカロリーより少なくなっています。食事の記録が抜けているようです。食べたものと飲んだものをすべて記録すると、実際の数値がわかります。';

  @override
  String get mealRemindersTitle => '食事のリマインダー';

  @override
  String get mealRemindersSub => 'まだ記録していない食事だけお知らせします';

  @override
  String get mealRemindersNote =>
      'すでに記録した食事のお知らせは届きません。2週間アプリを開かないと、リマインダーは自動で止まります。';

  @override
  String get mealReminderBreakfast => '朝食は何を食べましたか？';

  @override
  String get mealReminderLunch => '昼食は何を食べましたか？';

  @override
  String get mealReminderDinner => '夕食は何を食べましたか？';

  @override
  String get mealReminderBody => 'タップして記録しましょう。';

  @override
  String mealReminderTime(String meal) {
    return '$mealの時刻';
  }

  @override
  String get fastingTitle => '断食';

  @override
  String get fastingSub => '夕食から次の食事までの時間を計るタイマーです。';

  @override
  String get fastingShow => '断食タイマーを表示';

  @override
  String get fastingShowSub => '「今日」の画面にカードで表示します';

  @override
  String get fastingNoteTitle => '断食が合わない人もいます';

  @override
  String get fastingNote =>
      '妊娠中・授乳中の方、摂食障害のある方や経験のある方は断食をしないでください。糖尿病などの持病がある方、薬を飲んでいる方は、先に医師に相談してください。体調が悪くなったら中止しましょう。';

  @override
  String get fastingTurnOn => 'オンにする';

  @override
  String get fastingForAdults => '断食タイマーは18歳以上の方向けです。';

  @override
  String get fastingUnderweight => '体重が身長に対する健康的な範囲を下回っているため、断食タイマーは使えません。';

  @override
  String get fastingNotify => '目標に達したら知らせる';

  @override
  String fastHours(int hours) {
    return '$hours時間';
  }

  @override
  String fastLength(int hours, int minutes) {
    return '$hours時間$minutes分';
  }

  @override
  String get fastStart => '断食を始める';

  @override
  String get fastEnd => '断食を終える';

  @override
  String get fastStartedEarlier => 'もっと前に始めた';

  @override
  String get fastEndedEarlier => 'もっと前に食べた';

  @override
  String get fastStarted => '開始';

  @override
  String fastUntil(String hours, String time) {
    return '目標：$hours（$timeまで）';
  }

  @override
  String fastReached(String hours) {
    return '目標の$hoursに達しました。好きなときに食べましょう。';
  }

  @override
  String fastLast(String length) {
    return '前回：$length';
  }

  @override
  String get fastRecent => '最近の断食';

  @override
  String fastSaved(String length) {
    return '記録しました：$length';
  }

  @override
  String get fastTooShort => '終了しました。1時間未満は記録されません。';

  @override
  String fastForgotten(String day) {
    return '$dayから続いています。次に食べたのはいつですか？';
  }

  @override
  String fastFood(String time) {
    return '$timeに食事を記録しました。';
  }

  @override
  String fastEndAt(String time) {
    return '$timeで終える';
  }

  @override
  String get fastGoOn => 'まだ断食中';

  @override
  String get fastNotYet => 'その時刻はまだ来ていません。';

  @override
  String get fastOverlap => 'その時刻は前回の断食の途中です。';

  @override
  String fastNotifTitle(String hours) {
    return '断食$hoursを達成しました';
  }

  @override
  String get fastNotifBody => '目標達成です。好きなときに食べて、アプリで断食を終えましょう。';

  @override
  String get fastDeleted => '断食を削除しました';

  @override
  String get sectionBasicFoods => '一般的な食品';

  @override
  String get basicFoodsHint => '平均的な数値・オフラインでも使えます';

  @override
  String get reportTitle => 'レポート';

  @override
  String get reportSub => '30日・3か月・1年の平均、食事ごと・曜日ごとのカロリー、よく記録する食品がわかります。';

  @override
  String reportMonths(int n) {
    return '$nか月';
  }

  @override
  String get reportPerDay => '1日の平均';

  @override
  String reportMore(String kcal) {
    return '前の期間より$kcal kcal多めです';
  }

  @override
  String reportLess(String kcal) {
    return '前の期間より$kcal kcal少なめです';
  }

  @override
  String get reportSame => '前の期間とほぼ同じです';

  @override
  String get reportLoggedDays => '記録した日';

  @override
  String reportOnGoal(String goal) {
    return '目標の$goal kcalに近かった日';
  }

  @override
  String get reportByMeal => '食事ごと';

  @override
  String get reportByWeekday => '曜日ごと';

  @override
  String get reportFoods => 'よく記録する食品';

  @override
  String get reportNote => '今日はまだ終わっていないため、含まれません。食品の記録がない日も除いています。';

  @override
  String get reportEmptyTitle => '日数がまだ足りません';

  @override
  String get reportEmptyBody => 'レポートには、今日を除いて3日分以上の食品の記録が必要です。';

  @override
  String get macSettings => '設定';

  @override
  String get macPreviousDay => '前の日';

  @override
  String get macNextDay => '次の日';

  @override
  String get macSearchHint => '食品名またはバーコードを入力';

  @override
  String get macSearchEmpty =>
      'Open Food Factsを検索するか、バーコードの番号を入力してください。\n記録した食品はここに表示されます。';

  @override
  String get macBarcodeTitle => 'バーコードを入力';

  @override
  String get macBarcodeHint => 'バーの下の数字';

  @override
  String get macBarcodeBody =>
      'バーの下の数字を入力して、returnキーを押してください。USBのバーコードリーダーも使えます。';

  @override
  String get macBarcodeInvalid =>
      'バーコードは8、12、13、14桁のいずれかです。番号を確認して、もう一度お試しください。';

  @override
  String macBarcodeKept(String code) {
    return '次に $code を入力すると、この食品が表示されます。';
  }

  @override
  String get macChoose => '選択';

  @override
  String get macAddAgain => '前回と同じ量で追加';

  @override
  String get macBack => '戻る';

  @override
  String macMoveTo(String meal) {
    return '$mealに移動';
  }

  @override
  String macShowAll(int count) {
    return 'すべて表示（$count）';
  }

  @override
  String get macNoRecipes => 'まだレシピがありません。よく作る料理をまとめておくと、1つの食品として記録できます。';

  @override
  String get macWelcome => '速くてすっきりしたカロリー記録。\n一日のすべてを1つのウインドウに。余計なものなし。';

  @override
  String get macSubsRenew => 'サブスクリプションは自動更新されます。App Storeでいつでもキャンセルできます。';

  @override
  String get macAppearanceSub => 'Macの設定に合わせるか、表示を選びます。';

  @override
  String get macReminderBody => 'クリックして記録しましょう。';

  @override
  String get macRemindersOff =>
      'PlateSimpleの通知がオフになっています。リマインダーを受け取るには、システム設定で通知をオンにしてください。';

  @override
  String get macOpenSystemSettings => 'システム設定を開く';

  @override
  String get macPremiumEverywhere => '1つの登録で、iPhone、iPad、Macのすべてで使えます。';

  @override
  String get macManageSubscription => 'サブスクリプションを管理';

  @override
  String get macExportSaved => '書き出しを保存しました';

  @override
  String get macExportFailed => '書き出しを保存できませんでした。もう一度お試しください。';

  @override
  String get macSaveHere => 'ここに保存';

  @override
  String macTrialDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日間無料',
    );
    return '$_temp0';
  }

  @override
  String get macUnsavedTitle => '保存せずに閉じますか？';

  @override
  String get macUnsavedBody => 'ここに入力した内容は失われます。';

  @override
  String get macDontSave => '保存しない';
}
