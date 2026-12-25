// The foods that come with the app: whether their values add up, and whether
// everyday words find them in every language.
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_plate/l10n/app_localizations.dart';
import 'package:simple_plate/services/basic_foods.dart';
import 'package:simple_plate/services/basic_foods_data.dart';

/// Alcohol has calories of its own.
const _alcohol = {
  'beer', 'red-wine', 'white-wine', 'spirits', 'vinegar', 'mirin', //
  'rice-wine', 'vanilla-extract',
};

List<String> _keys(String query, String language, {int limit = 5}) => [
  for (final f in BasicFoods.search(query, language, limit: limit))
    f.id.replaceFirst('basic-', ''),
];

void main() {
  group('the values', () {
    test('every food has a key of its own, nine numbers and a name in every '
        'language', () {
      final keys = <String>{};
      for (final (key, values, names) in basicFoodRows) {
        expect(keys.add(key), isTrue, reason: '$key is there twice');
        expect(key, matches(RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$')));
        expect(values, hasLength(9), reason: key);
        final all = names.split('|');
        expect(all, hasLength(BasicFoods.languages.length), reason: key);
        for (final name in all) {
          expect(name.split(';').first.trim(), isNotEmpty, reason: key);
          expect(name, name.trim(), reason: key);
        }
      }
      expect(basicFoodRows.length, greaterThan(300));
    });

    test('nothing weighs more than the food itself', () {
      for (final (key, v, _) in basicFoodRows) {
        final [_, protein, carbs, fat, fibre, sugar, saturated, salt, _] = v;
        expect(v.every((n) => n >= 0), isTrue, reason: key);
        expect(sugar, lessThanOrEqualTo(carbs), reason: '$key: sugar');
        expect(saturated, lessThanOrEqualTo(fat), reason: '$key: saturated');
        expect(
          protein + carbs + fat + fibre + salt,
          lessThanOrEqualTo(101),
          reason: key,
        );
      }
    });

    test('the calories fit what is in the food', () {
      for (final (key, v, _) in basicFoodRows) {
        if (_alcohol.contains(key)) continue;
        final sum = 4 * v[1] + 4 * v[2] + 9 * v[3] + 2 * v[4];
        expect(
          (v[0] - sum).abs(),
          lessThanOrEqualTo(sum * 0.12 > 8 ? sum * 0.12 : 8),
          reason: '$key states ${v[0]}, its parts make $sum',
        );
      }
    });

    test('a food states everything, so nobody asks the network for more', () {
      for (final food in BasicFoods.all('en')) {
        expect(food.id, startsWith('basic-'));
        expect(food.facts?.salt, isNotNull);
        expect(food.facts?.fiber, isNotNull);
        expect(food.hasKnownCalories, isTrue);
        expect(food.servingSizeGrams, anyOf(isNull, greaterThan(0)));
      }
    });
  });

  group('the search', () {
    test('has the languages of the app', () {
      expect(BasicFoods.languages.toSet(), {
        for (final l in AppLocalizations.supportedLocales) l.languageCode,
      });
    });

    test('finds everyday words in every language', () {
      const words = {
        'en': ['apple', 'eggs', 'cooked rice'],
        'de': ['Apfel', 'eier', 'reis'],
        'es': ['manzana', 'huevos', 'arroz'],
        'fr': ['pomme', 'oeufs', 'riz'],
        'it': ['mela', 'uova', 'riso'],
        'ja': ['りんご', '卵', 'ご飯'],
        'nl': ['appel', 'eieren', 'rijst'],
        'pl': ['jabłko', 'jajka', 'ryż'],
        'pt': ['maçã', 'ovos', 'arroz'],
        'tr': ['elma', 'yumurta', 'pirinç'],
        'zh': ['蘋果', '蛋', '飯'],
      };
      for (final MapEntry(key: language, value: [apple, egg, rice])
          in words.entries) {
        expect(_keys(apple, language).first, 'apple', reason: language);
        expect(_keys(egg, language).first, contains('egg'), reason: language);
        expect(
          _keys(rice, language).where((k) => k.contains('rice')),
          isNotEmpty,
          reason: language,
        );
      }
    });

    test('does not care about capitals, accents or a plural', () {
      expect(_keys('APFEL', 'de').first, 'apple');
      expect(_keys('Äpfel', 'de').first, 'apple');
      expect(_keys('jablko', 'pl').first, 'apple');
      expect(_keys('platano', 'es').first, 'banana');
      expect(_keys('bananen', 'nl').first, 'banana');
      expect(_keys('リンゴ', 'ja').first, 'apple');
      expect(_keys(' banana ', 'en').first, 'banana');
    });

    test('looks inside long words, but not for two letters', () {
      final bread = BasicFoods.search('brot', 'de', limit: 20);
      expect(bread.map((f) => f.name), contains('Vollkornbrot'));
      final egg = BasicFoods.search('ei', 'de', limit: 50).map((f) => f.name);
      expect(egg, contains('Gekochtes Ei'));
      expect(egg, isNot(contains('Reis, gekocht')));
      expect(egg, isNot(contains('Weizenmehl')));
    });

    test('shows rice as it is eaten first, and as it is weighed next', () {
      for (final l in BasicFoods.languages) {
        for (final key in ['rice', 'pasta', 'lentils', 'chickpeas']) {
          final cooked = BasicFoods.all(
            l,
          ).firstWhere((f) => f.id == 'basic-$key');
          final both = _keys(cooked.name, l, limit: 20);
          expect(both.first, key, reason: '${cooked.name} in $l');
        }
      }
      expect(_keys('rice', 'en').take(2), ['rice', 'rice-dry']);
      expect(_keys('reis', 'de').take(2), ['rice', 'rice-dry']);
      expect(_keys('pirinç', 'tr').take(2), ['rice', 'rice-dry']);
      expect(_keys('kipfilet', 'nl').take(2), [
        'chicken-breast',
        'chicken-breast-raw',
      ]);
      expect(_keys('dry rice', 'en').first, 'rice-dry');
      expect(_keys('raw chicken', 'en').first, 'chicken-breast-raw');
    });

    test('puts the food itself before foods that are made of it', () {
      expect(_keys('banana', 'en').first, 'banana');
      expect(_keys('appel', 'nl').first, 'apple');
      expect(_keys('pesce', 'it').first, isNot('peach'));
    });

    test('knows a word of another language, and answers in the own one', () {
      final apple = BasicFoods.search('manzana', 'en').first;
      expect(apple.id, 'basic-apple');
      expect(apple.name, 'Apple');
      // A language the app does not have.
      expect(BasicFoods.search('apple', 'xx').first.name, 'Apple');
    });

    test('leaves a brand alone that is only inside a word elsewhere', () {
      // Italian formaggio, Spanish espinacas.
      expect(_keys('Maggi', 'de'), isEmpty);
      expect(_keys('Pınar', 'tr'), isEmpty);
      expect(_keys('formaggi', 'de'), isNotEmpty);
    });

    test('puts what a word mostly means first', () {
      expect(_keys('cola', 'es').first, 'cola');
      expect(_keys('coca', 'fr').first, 'cola');
      expect(_keys('viande hachée', 'fr').first, 'minced-beef');
      expect(_keys('サラダ', 'ja').first, 'potato-salad');
      expect(_keys('沙拉', 'zh').first, 'potato-salad');
      expect(_keys('ギョーザ', 'ja').first, 'gyoza');
    });

    test('asked again it answers the same, in the language of that moment', () {
      expect(_keys('cola', 'en'), _keys('Cola ', 'en'));
      expect(_keys('cola', 'en', limit: 1), hasLength(1));
      expect(_keys('cola', 'en', limit: 2), hasLength(2));
      expect(BasicFoods.search('apple', 'en').first.name, 'Apple');
      expect(BasicFoods.search('apple', 'de').first.name, 'Apfel');
    });

    test('a pasted page is no search', () {
      final watch = Stopwatch()..start();
      expect(_keys('a' * 20000, 'en'), isEmpty);
      expect(_keys('apple ' * 5000, 'en'), isEmpty);
      expect(watch.elapsed, lessThan(const Duration(seconds: 1)));
    });

    test('has nothing for nothing', () {
      expect(_keys('', 'en'), isEmpty);
      expect(_keys('  ,. ', 'en'), isEmpty);
      expect(_keys('xyzzyq', 'en'), isEmpty);
      expect(_keys('.*[(', 'en'), isEmpty);
      expect(_keys('🍎', 'en'), isEmpty);
    });

    test('gives as many as were asked for, each one once', () {
      expect(_keys('b', 'en'), hasLength(5));
      final many = _keys('a', 'en', limit: 50);
      expect(many.length, lessThanOrEqualTo(50));
      expect(many.toSet(), hasLength(many.length));
    });
  });
}
