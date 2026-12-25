import 'dart:async';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';

import '../models/food_item.dart';
import '../models/nutrient_facts.dart';
import 'database.dart';
import 'food_cache.dart';
import 'openfoodfacts_service.dart';

/// One answer from [FoodSearchService.search]. A search can produce two: a
/// cached list first, then the live one.
class FoodSearchResult {
  const FoodSearchResult(this.items,
      {this.fromCache = false, this.offline = false});

  final List<FoodItem> items;

  /// Served from the on-device cache rather than Open Food Facts.
  final bool fromCache;

  /// The live request failed and this is all there is. Only ever true
  /// together with [fromCache].
  final bool offline;
}

/// Food search as the screen sees it: cache and Open Food Facts combined.
///
/// The rule is that the user is never left looking at nothing that could have
/// been something. A live search is always started; if it has not answered
/// within [cacheAfter] and the cache has this query, the cached list is shown
/// while it finishes. If it fails, the cached list stands. Only with no cache
/// at all does a failure reach the screen as an error — and the screen then
/// offers a retry, never a blank.
class FoodSearchService {
  FoodSearchService({
    OpenFoodFactsService? api,
    FoodCache? cache,
    this.cacheAfter = const Duration(milliseconds: 1500),
  })  : _api = api ?? OpenFoodFactsService.instance,
        _cacheOverride = cache;

  static final FoodSearchService instance = FoodSearchService();

  final OpenFoodFactsService _api;
  final FoodCache? _cacheOverride;
  FoodCache? _cache;

  /// How long to give the live request before falling back to a cached
  /// answer. Short enough that a slow mirror feels like a fast one; long
  /// enough that a normal answer arrives first and the list never flickers.
  final Duration cacheAfter;

  FoodCache get cache => _cache ??= _cacheOverride ?? FoodCache(AppDatabase());

  /// Searches [query]. Emits at most two results (cached, then live) or one
  /// error when neither exists. The stream closes after the live outcome.
  Stream<FoodSearchResult> search(String query, {Locale? locale}) async* {
    final q = query.trim();
    if (q.isEmpty) {
      yield const FoodSearchResult([]);
      return;
    }

    // The cache read is local and fast; the live request starts alongside it.
    final live = _api.search(q, locale: locale);
    // A failure is handled below, after the cache race, never left unobserved.
    live.ignore();
    final cached = await _safeCached(q);

    var liveDone = false;
    List<FoodItem>? liveItems;
    Object? liveError;
    final settled = live.then((items) {
      liveDone = true;
      liveItems = items;
    }, onError: (Object e) {
      liveDone = true;
      liveError = e;
    });

    if (cached != null) {
      await Future.any([settled, Future<void>.delayed(cacheAfter)]);
      if (!liveDone) yield FoodSearchResult(cached, fromCache: true);
    }

    await settled;
    if (liveError == null) {
      final items = liveItems ?? const <FoodItem>[];
      if (items.isNotEmpty) await _safePut(q, items);
      yield FoodSearchResult(items);
      return;
    }
    if (cached != null) {
      yield FoodSearchResult(cached, fromCache: true, offline: true);
      return;
    }
    // Not `throw`: a listener that cancelled while the request was in flight
    // (a new query typed, the screen closed) would have the error delivered
    // to its cancel() future instead, which nobody awaits, and it would land
    // in Crashlytics as a fatal. After a cancel, `yield*` just ends the
    // stream; a listener still listening gets the error as before.
    yield* Stream<FoodSearchResult>.error(liveError!);
  }

  /// Barcode lookup, cache first: a product scanned in the last month comes
  /// back without a network round-trip. Throws [OpenFoodFactsException] when
  /// the product is unknown locally and Open Food Facts could not be reached.
  ///
  /// A product without a calorie figure is not kept: somebody may add it on
  /// Open Food Facts tomorrow, and a month of "0 kcal" would hide that. One
  /// that was kept before the app read fibre and salt is looked up again.
  Future<FoodItem?> lookupBarcode(String barcode) async {
    final code = barcode.trim();
    if (code.isEmpty) return null;
    FoodItem? hit;
    try {
      hit = await cache.getBarcode(code);
    } catch (e) {
      debugPrint('FoodSearchService: barcode cache read failed ($e)');
    }
    final usable = hit != null && hit.hasKnownCalories;
    if (usable && hit.facts != null) return hit;

    final FoodItem? item;
    try {
      item = await _api.fetchByBarcode(code);
    } on OpenFoodFactsException {
      // Offline: what is known from an earlier scan beats an error.
      if (hit != null) return hit;
      rethrow;
    }
    if (item != null && item.hasKnownCalories) {
      try {
        await cache.putBarcode(code, item);
      } catch (e) {
        debugPrint('FoodSearchService: barcode cache write failed ($e)');
      }
      return item;
    }
    // Taken out of the database, or emptied: the earlier scan still counts.
    return usable ? hit : item;
  }

  /// The facts of [item], for one saved before the app read them. Null when
  /// there is nothing to look up, no answer, or an answer about something
  /// with other calories; this never throws.
  Future<NutrientFacts?> factsFor(FoodItem item) async {
    if (item.facts != null || !_barcode.hasMatch(item.id)) return null;
    try {
      final found = await lookupBarcode(item.id);
      return found != null && found.sameProductAs(item) ? found.facts : null;
    } catch (e) {
      debugPrint('FoodSearchService: no facts for ${item.id} ($e)');
      return null;
    }
  }

  /// Foods from Open Food Facts carry their barcode as id. The app's own
  /// (custom foods, recipes, quick adds) start with a word.
  static final _barcode = RegExp(r'^\d{6,14}$');

  Future<List<FoodItem>?> _safeCached(String q) async {
    try {
      return await cache.getSearch(q);
    } catch (e) {
      // A broken cache must never break search; it is only ever a bonus.
      debugPrint('FoodSearchService: cache read failed ($e)');
      return null;
    }
  }

  Future<void> _safePut(String q, List<FoodItem> items) async {
    try {
      await cache.putSearch(q, items);
    } catch (e) {
      debugPrint('FoodSearchService: cache write failed ($e)');
    }
  }
}
