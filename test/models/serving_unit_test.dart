import 'package:flutter_test/flutter_test.dart';
import 'package:simple_plate/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:simple_plate/models/serving_unit.dart';
import 'package:simple_plate/utils/serving_format.dart';

void main() {
  test('only a food with a serving size can be logged by the serving', () {
    expect(
      ServingUnitData.forServingSize(null),
      isNot(contains(ServingUnit.serving)),
    );
    expect(
      ServingUnitData.forServingSize(0),
      isNot(contains(ServingUnit.serving)),
    );
    expect(ServingUnitData.forServingSize(35).first, ServingUnit.serving);
    expect(FoodAmount.initial(35).gramsFor(35), 35);
    expect(FoodAmount.initial(null).gramsFor(null), 100);
  });

  group('typing an amount', () {
    FoodAmount? grams(String text) =>
        FoodAmount.tryParse(text, ServingUnit.grams, null);

    test('point and comma both work', () {
      expect(grams('12.5')!.quantity, 12.5);
      expect(grams(' 12,5 ')!.quantity, 12.5);
    });

    test('what makes no sense is refused', () {
      for (final t in ['', ' ', '0', '-5', 'abc', '1.2.3', 'NaN', 'Infinity']) {
        expect(grams(t), isNull, reason: '"$t"');
      }
    });

    test('nobody eats more than ten kilos at once, in any unit', () {
      expect(grams('10000'), isNotNull);
      expect(grams('10001'), isNull);
      expect(FoodAmount.tryParse('300', ServingUnit.serving, 35), isNull);
      expect(FoodAmount.tryParse('3', ServingUnit.serving, 35), isNotNull);
    });
  });

  test('an amount reads the way it was typed', () {
    expect(const FoodAmount(100, ServingUnit.grams).text, '100');
    expect(const FoodAmount(12.5, ServingUnit.grams).text, '12.5');
    expect(const FoodAmount(1.25, ServingUnit.cup).text, '1.25');
    expect(const FoodAmount(2, ServingUnit.serving).text, '2');
  });

  test('the label names the unit', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(
      amountLabel(l10n, const FoodAmount(12.5, ServingUnit.grams)),
      '12.5 g',
    );
    expect(
      amountLabel(l10n, const FoodAmount(2, ServingUnit.serving)),
      '2 servings',
    );
    expect(
      amountLabel(l10n, const FoodAmount(1.5, ServingUnit.cup)),
      contains('1.5'),
    );
  });

  test('the label has the decimal sign of the language', () {
    final l10n = lookupAppLocalizations(const Locale('de'));
    String label(double n, ServingUnit unit) =>
        amountLabel(l10n, FoodAmount(n, unit));
    expect(label(12.5, ServingUnit.grams), '12,5 g');
    expect(label(1.5, ServingUnit.serving), '1,5 Portionen');
    expect(label(1, ServingUnit.serving), '1 Portion');
    expect(label(0.25, ServingUnit.cup), startsWith('0,25 × '));
  });

  test('an unknown unit from a newer version reads as none', () {
    expect(ServingUnitData.parse('serving'), ServingUnit.serving);
    expect(ServingUnitData.parse('bucket'), isNull);
    expect(ServingUnitData.parse(null), isNull);
  });
}
