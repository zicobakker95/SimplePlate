import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart' show InAppPurchase;
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:in_app_purchase_storekit/store_kit_2_wrappers.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_plate/services/subscription_service.dart';

/// The App Store on a Mac. A restore pushes one batch per purchase onto the
/// stream, and nothing at all when there is none.
class _FakeAppStore extends InAppPurchasePlatform
    with MockPlatformInterfaceMixin {
  List<PurchaseDetails> owned = const [];
  List<ProductDetails> products = const [];
  bool available = true;
  bool offline = false;
  int restores = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => const Stream.empty();

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> identifiers,
  ) async {
    if (offline) throw PlatformException(code: 'storekit_no_response');
    return ProductDetailsResponse(
      productDetails: products,
      notFoundIDs: const [],
    );
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {}

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    restores++;
    if (offline) throw PlatformException(code: 'storekit2_restore_failed');
    for (final purchase in owned) {
      await SubscriptionService.instance.debugHandlePurchases([purchase]);
    }
  }
}

/// The App Store account: [onSync] is what asking it again brings up.
class _FakeAccount implements InAppPurchaseStoreKitPlatformAddition {
  void Function()? onSync;
  int syncs = 0;

  @override
  Future<void> sync() async {
    syncs++;
    onSync?.call();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

PurchaseDetails _fromTheIPhone(String id) => PurchaseDetails(
  purchaseID: '2000000001',
  productID: id,
  verificationData: PurchaseVerificationData(
    localVerificationData: '{"environment":"Production"}',
    serverVerificationData: '',
    source: 'app_store',
  ),
  transactionDate: '0',
  status: PurchaseStatus.restored,
);

SK2SubscriptionOffer _offer({
  SK2SubscriptionOfferType type = SK2SubscriptionOfferType.introductory,
  SK2SubscriptionOfferPaymentMode mode =
      SK2SubscriptionOfferPaymentMode.freeTrial,
  int value = 1,
  SK2SubscriptionPeriodUnit unit = SK2SubscriptionPeriodUnit.week,
  int count = 1,
}) => SK2SubscriptionOffer(
  price: 0,
  type: type,
  period: SK2SubscriptionPeriod(value: value, unit: unit),
  periodCount: count,
  paymentMode: mode,
);

ProductDetails _plan(String id, double price, [SK2SubscriptionOffer? offer]) =>
    AppStoreProduct2Details.fromSK2Product(
      SK2Product(
        id: id,
        displayName: 'Premium',
        displayPrice: '€$price',
        description: 'Premium',
        price: price,
        type: SK2ProductType.autoRenewable,
        priceLocale: SK2PriceLocale(currencyCode: 'EUR', currencySymbol: '€'),
        subscription: SK2SubscriptionInfo(
          subscriptionGroupID: '1',
          promotionalOffers: [?offer],
          subscriptionPeriod: const SK2SubscriptionPeriod(
            value: 1,
            unit: SK2SubscriptionPeriodUnit.year,
          ),
        ),
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const mayTry =
      'dev.flutter.pigeon.in_app_purchase_storekit.InAppPurchase2API.isIntroductoryOfferEligible';
  final svc = SubscriptionService.instance;
  late _FakeAppStore store;
  late _FakeAccount account;

  // The product ids are decided once, on first use.
  debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
  final yearly = SubscriptionService.kYearlyId;
  final monthly = SubscriptionService.kMonthlyId;
  debugDefaultTargetPlatformOverride = null;

  /// What the App Store says about the trial: true, false or an error.
  void trialAnswer(Object? answer) => messenger.setMockMessageHandler(
    mayTry,
    (_) async => const StandardMessageCodec().encodeMessage(
      answer is bool ? [answer] : ['error', 'no answer', null],
    ),
  );

  setUp(() {
    // InAppPurchase.instance puts the real App Store over any fake the first
    // time it is made on a Mac, so it is made here on another platform.
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    InAppPurchase.instance;
    SharedPreferences.setMockInitialValues({});
    InAppPurchasePlatform.instance = store = _FakeAppStore();
    InAppPurchasePlatformAddition.instance = account = _FakeAccount();
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    svc.debugReset();
  });
  tearDown(() {
    messenger.setMockMessageHandler(mayTry, null);
    InAppPurchasePlatformAddition.instance = null;
    debugDefaultTargetPlatformOverride = null;
  });

  test('the Mac sells the products of the iPhone', () {
    expect(monthly, 'com.zibaentertainment.simple_plate.premium_monthly');
    expect(yearly, 'com.zibaentertainment.simple_plate.premium_yearly');
  });

  group('the first start', () {
    test('finds the purchase of the iPhone without asking for it', () async {
      store.owned = [_fromTheIPhone(yearly)];
      await svc.initialize();
      expect(svc.isPremium, isTrue);
      expect(account.syncs, 0, reason: 'a sync can ask for the password');
    });

    test('is not Premium when nothing was bought', () async {
      await svc.initialize();
      expect(svc.isPremium, isFalse);
      expect(account.syncs, 0);
    });

    test('goes on when the store cannot be reached', () async {
      store.offline = true;
      await svc.initialize();
      expect(svc.isPremium, isFalse);
      expect(svc.loadingProducts, isFalse);
      expect(svc.productsError, isTrue);
    });
  });

  group('Premium stays', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({'sp.premium.active': true});
    });

    test('when the store cannot be reached', () async {
      store.offline = true;
      await svc.initialize();
      expect(svc.isPremium, isTrue);
    });

    test('when purchases are not allowed on this Mac', () async {
      store.available = false;
      await svc.initialize();
      expect(svc.isPremium, isTrue);
    });

    test('when the store answers with nothing', () async {
      await svc.initialize();
      expect(svc.isPremium, isTrue);
    });
  });

  group('opening the Premium screen', () {
    test('finds what was bought on the iPhone in the meantime', () async {
      await svc.initialize();
      store.owned = [_fromTheIPhone(monthly)];
      await svc.lookForPurchase();
      expect(svc.isPremium, isTrue);
      expect(account.syncs, 0);
    });

    test('has nothing to look for with Premium', () async {
      store.owned = [_fromTheIPhone(yearly)];
      await svc.initialize();
      final before = store.restores;
      await svc.lookForPurchase();
      expect(store.restores, before);
    });
  });

  group('Restore', () {
    test('does not ask the account when the purchase is known', () async {
      svc.debugSetStoreAvailable();
      store.owned = [_fromTheIPhone(yearly)];
      await svc.restorePurchases();
      expect(svc.isPremium, isTrue);
      expect(account.syncs, 0);
      expect(svc.purchasing, isFalse);
    });

    test('asks the account once when the Mac knows of nothing', () async {
      svc.debugSetStoreAvailable();
      account.onSync = () => store.owned = [_fromTheIPhone(yearly)];
      await svc.restorePurchases();
      expect(account.syncs, 1);
      expect(svc.isPremium, isTrue);
      expect(svc.purchasing, isFalse);
    });

    test('ends quietly when there is nothing to find', () async {
      svc.debugSetStoreAvailable();
      await svc.restorePurchases();
      expect(account.syncs, 1);
      expect(svc.isPremium, isFalse);
      expect(svc.purchasing, isFalse);
    });

    test('ends quietly when signing in is cancelled', () async {
      svc.debugSetStoreAvailable();
      account.onSync = () => throw PlatformException(code: 'userCancelled');
      await svc.restorePurchases();
      expect(svc.isPremium, isFalse);
      expect(svc.purchasing, isFalse);
    });
  });

  group('the free trial', () {
    test('is promised to those who can still have it', () async {
      trialAnswer(true);
      store.products = [_plan(monthly, 3.99), _plan(yearly, 24.99, _offer())];
      await svc.initialize();
      final [month, year] = svc.planOptions;
      expect((month.hasFreeTrial, month.trialDays), (false, null));
      expect((year.hasFreeTrial, year.trialDays), (true, 7));
      expect(year.price, '€24.99');
    });

    test('is not promised to those who have had it', () async {
      trialAnswer(false);
      store.products = [_plan(yearly, 24.99, _offer())];
      await svc.initialize();
      expect(svc.planOptions.single.hasFreeTrial, isFalse);
    });

    test('is not promised without an answer, and the plan stays', () async {
      trialAnswer(null);
      store.products = [_plan(yearly, 24.99, _offer())];
      await svc.initialize();
      expect(svc.planOptions.single.hasFreeTrial, isFalse);
      expect(svc.productsError, isFalse);
    });

    test('is no other kind of offer', () async {
      trialAnswer(true);
      store.products = [
        _plan(
          monthly,
          3.99,
          _offer(type: SK2SubscriptionOfferType.promotional),
        ),
        _plan(
          yearly,
          24.99,
          _offer(mode: SK2SubscriptionOfferPaymentMode.payUpFront),
        ),
      ];
      await svc.initialize();
      expect(svc.planOptions.map((o) => o.hasFreeTrial), [false, false]);
    });

    test('counts in days where it can', () {
      const day = SK2SubscriptionPeriodUnit.day;
      const month = SK2SubscriptionPeriodUnit.month;
      expect(SubscriptionService.trialDaysOf(_offer()), 7);
      expect(SubscriptionService.trialDaysOf(_offer(value: 3, unit: day)), 3);
      expect(SubscriptionService.trialDaysOf(_offer(count: 2)), 14);
      expect(SubscriptionService.trialDaysOf(_offer(unit: month)), isNull);
    });
  });
}
