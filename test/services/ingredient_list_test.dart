// A recipe that somebody pasted, in every language of the app: which food each
// line is about, and how many grams it means.
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_plate/models/food_item.dart';
import 'package:simple_plate/services/basic_foods.dart';
import 'package:simple_plate/services/basic_foods_data.dart';
import 'package:simple_plate/services/ingredient_list.dart';

/// '2 eggs' becomes 'boiled-egg 110'.
String _short(IngredientLine line) {
  final food = line.food;
  if (food == null) return '-';
  return '${BasicFoods.keyIn(food) ?? food.id} ${line.grams?.round() ?? '?'}';
}

const _recipes = <String, Map<String, String>>{
  'en': {
    '1 1/2 cups all-purpose flour, sifted': 'flour 191',
    '2 large eggs': 'boiled-egg 110',
    '1½ tbsp extra virgin olive oil': 'olive-oil 21',
    '1 (14 oz) can chickpeas, drained': 'chickpeas 397',
    '2 x 400g tins chopped tomatoes': 'chopped-tomatoes 800',
    '200 g dried chickpeas': 'chickpeas-dry 200',
    '300 g basmati rice': 'rice-dry 300',
    '300 g cooked rice': 'rice 300',
    '2-3 garlic cloves, finely chopped': 'garlic 13',
    '1 stick butter, softened': 'butter 113',
    '50g/2oz butter': 'butter 50',
    'a pinch of salt': 'salt 1',
    'half a lemon': 'lemon 30',
    'Eggs x2': 'boiled-egg 110',
  },
  'de': {
    '500 g Mehl (Type 405)': 'flour 500',
    '3 Eier': 'boiled-egg 165',
    '1 EL Öl': 'sunflower-oil 14',
    '2 Knoblauchzehen': 'garlic 10',
    '200 ml Sahne': 'whipping-cream 200',
    '1.000 ml Gemüsebrühe': 'stock 1000',
    '1/2 TL Zimt': 'spices 1',
    '1 Bund Petersilie': 'fresh-herbs 30',
  },
  'es': {
    '200 g de harina': 'flour 200',
    '4 huevos': 'boiled-egg 220',
    '3 cucharadas de aceite de oliva': 'olive-oil 41',
    '2 dientes de ajo': 'garlic 10',
    '1 taza de leche': 'whole-milk 240',
    '2 pechugas de pollo': 'chicken-breast-raw 300',
  },
  'fr': {
    '200 g de farine': 'flour 200',
    '3 œufs': 'boiled-egg 165',
    "2 c. à soupe d'huile d'olive": 'olive-oil 28',
    '50 cl de lait': 'whole-milk 500',
    "2 gousses d'ail": 'garlic 10',
    '500 g de pommes de terre': 'potatoes 500',
    '1 boîte de pois chiches': 'chickpeas 240',
  },
  'it': {
    '400 g di farina 00': 'flour 400',
    '2 uova': 'boiled-egg 110',
    "1 cucchiaio di olio extravergine d'oliva": 'olive-oil 14',
    '320 g di spaghetti': 'pasta-dry 320',
    "1 spicchio d'aglio": 'garlic 5',
    'sale q.b.': 'salt 1',
  },
  'ja': {
    '薄力粉 200g': 'flour 200',
    '卵 2個': 'boiled-egg 110',
    'オリーブオイル 大さじ1': 'olive-oil 14',
  },
  'nl': {
    '250 g bloem': 'flour 250',
    '2 eieren': 'boiled-egg 110',
    '1 el olijfolie': 'olive-oil 14',
    '1,5 dl melk': 'whole-milk 150',
    '300 gram rundergehakt': 'minced-beef-raw 300',
    '1 ui, gesnipperd': 'onion 100',
    '2 teentjes knoflook': 'garlic 10',
    '1 blik kikkererwten (uitgelekt)': 'chickpeas 240',
  },
  'pl': {
    '200 g mąki pszennej': 'flour 200',
    '2 jajka': 'boiled-egg 110',
    '3 łyżki oliwy z oliwek': 'olive-oil 41',
    'szczypta soli': 'salt 1',
  },
  'pt': {
    '2 xícaras de farinha de trigo': 'flour 254',
    '3 ovos': 'boiled-egg 165',
    '1 colher (sopa) de azeite': 'olive-oil 14',
    '1 lata de leite condensado': 'condensed-milk 397',
    'sal a gosto': 'salt 1',
  },
  'tr': {
    '200 g un': 'flour 200',
    '2 yumurta': 'boiled-egg 110',
    '1 yemek kaşığı zeytinyağı': 'olive-oil 14',
  },
  'zh': {
    '麵粉 200 克': 'flour 200',
    '雞蛋 2 顆': 'boiled-egg 110',
    '橄欖油 1 大匙': 'olive-oil 14',
  },
};

void main() {
  for (final MapEntry(key: language, value: recipe) in _recipes.entries) {
    test('reads a recipe in $language', () {
      final lines = IngredientList.read(recipe.keys.join('\n'), language);
      expect({for (final l in lines) l.text: _short(l)}, recipe);
    });
  }

  test('there is a recipe for every language', () {
    expect(_recipes.keys, unorderedEquals(BasicFoods.languages));
  });

  test('every food is found by its own name', () {
    for (final language in BasicFoods.languages) {
      final others = <String>[];
      for (final (key, _, _) in basicFoodRows) {
        final name = BasicFoods.byKey(key, language)!.name;
        final line = IngredientList.read('100 g $name', language).single;
        expect(line.grams, 100, reason: '$name ($language)');
        final found = BasicFoods.keyIn(line.food!)!;
        // Rice or dry rice: both are fine here.
        final kind = RegExp(r'-(raw|dry)$');
        if (found.replaceFirst(kind, '') != key.replaceFirst(kind, '')) {
          others.add('$name: $found');
        }
      }
      expect(others.length, lessThan(4), reason: '$language: $others');
    }
  });

  test('rice that is weighed cooked is cooked rice', () {
    String read(String text, String language) =>
        _short(IngredientList.read(text, language).single);
    expect(read('ご飯 200g', 'ja'), 'rice 200');
    expect(read('米 200g', 'ja'), 'rice-dry 200');
    expect(read('白飯 1碗', 'zh'), 'rice 180');
    expect(read('150 g ryżu', 'pl'), 'rice-dry 150');
  });

  test('knows the word forms a Polish recipe uses', () {
    const recipe = {
      '1 łyżka oliwy': 'olive-oil 14',
      '2 łyżki śmietany': 'sour-cream 30',
      '300 g twarogu': 'twarog 300',
      '200 g makaronu': 'pasta-dry 200',
      '100 g masła': 'butter 100',
      '2 marchewki': 'carrots 150',
    };
    expect(
      IngredientList.read(recipe.keys.join('\n'), 'pl').map(_short),
      recipe.values,
    );
  });

  test('a cheese with a name is that cheese, any other one is Gouda', () {
    void expectFood(String line, String language, String? key) {
      final food = IngredientList.read(line, language).single.food;
      expect(
        food == null ? null : BasicFoods.keyIn(food),
        key,
        reason: '$line ($language)',
      );
    }

    expectFood('100 g grated cheese', 'en', 'gouda');
    expectFood('100 g mozzarella cheese', 'en', 'mozzarella');
    expectFood('100 g queijo mussarela', 'pt', 'mozzarella');
    expectFood('100 g sera feta', 'pl', 'feta');
    expectFood('100 g Schafskäse', 'de', 'feta');
    expectFood('50 g geraspte parmezaan', 'nl', 'parmesan');
    // Fresh cheese has half the energy, and the list doesn't have it.
    expectFood('100 g queijo minas', 'pt', null);
    // Celeriac and parsley root, against celery and parsley.
    expectFood('1 seler', 'pl', 'celeriac');
    expectFood('2 łodygi selera naciowego', 'pl', 'celery');
    expectFood('1 pietruszka', 'pl', null);
    expectFood('natka pietruszki', 'pl', 'fresh-herbs');
  });

  test('names that look alike stay apart', () {
    void expectLines(String language, Map<String, String> lines) {
      expect(
        IngredientList.read(lines.keys.join('\n'), language).map(_short),
        lines.values,
        reason: language,
      );
    }

    expectLines('en', {
      '1 tbsp sesame seeds': 'sesame-seeds 9',
      '1 tsp toasted sesame oil': 'sunflower-oil 5',
      '1 tbsp maple syrup': 'maple-syrup 20',
      '1 tsp vanilla': 'vanilla-extract 5',
      '1 vanilla pod, split': 'spices 2',
      '200 g vanilla yoghurt': 'fruit-yoghurt 200',
      '100 g vanilla sugar': 'sugar 100',
      '1 tbsp sherry vinegar': 'vinegar 15',
      '1 (15 oz) can black beans, rinsed': 'black-beans 425',
      '200 g dried black beans': 'black-beans-dry 200',
      '1 lb ground turkey': 'minced-turkey-raw 454',
      '10 cherry tomatoes': 'tomato 150',
      '200 g cherry tomatoes': 'tomato 200',
      '2 tomatoes': 'tomato 200',
      '1 baguette': 'baguette 250',
      '4 slices of baguette': 'baguette 240',
      '1 loaf of bread': 'wholemeal-bread 500',
      '5 bay leaves': 'dried-herbs 1',
      // How much a packet or a leg weighs, nobody can tell.
      '1 sheet puff pastry': 'puff-pastry ?',
      '1 leg of lamb': 'lamb-raw ?',
    });
    expectLines('pt', {
      '500 g de feijão preto': 'black-beans-dry 500',
      '1 lata de feijão preto': 'black-beans 240',
      '1 pacote de coco ralado': 'desiccated-coconut 100',
    });
    // A branch of thyme is a sprig, a branch of celery a stalk.
    expectLines('fr', {
      '2 branches de céleri': 'celery 80',
      '2 branches de thym': 'fresh-herbs 4',
      '1/2 céleri-rave': 'celeriac 250',
      '1 gousse de vanille': 'spices 2',
    });
    expectLines('pl', {
      '200 g ciasta francuskiego': 'puff-pastry 200',
      '100 g sera pleśniowego': 'blue-cheese 100',
    });
    expectLines('ja', {
      '木綿豆腐 1丁': 'tofu 300',
      '白ごま 大さじ1': 'sesame-seeds 9',
      'ごま油 大さじ1': 'sunflower-oil 14',
      '味噌 大さじ2': 'miso 36',
      'ミニトマト 10個': 'tomato 150',
      'みりん 大さじ1': 'mirin 18',
      'バニラエッセンス 少々': 'vanilla-extract 1',
      // Black soybeans, and a dressing: not in the list.
      '黒豆 200g': '-',
      'ごまドレッシング 大さじ1': '-',
    });
    expectLines('zh', {
      '板豆腐 1塊': 'tofu 300',
      '油豆腐 5塊': '-',
      '白芝麻 1小匙': 'sesame-seeds 3',
      '芝麻油 1小匙': 'sunflower-oil 5',
    });
  });

  test('skips bullets, numbers and headings', () {
    final lines = IngredientList.read('''
Ingredients
For the dough:

• 200 g flour
- [ ] 2 eggs
1. 100 ml milk
''', 'en');
    expect(lines.map((l) => l.text), ['200 g flour', '2 eggs', '100 ml milk']);
  });

  test(
    'a recipe in another language than the app gets the names of the app',
    () {
      final lines = IngredientList.read('250 g bloem\n2 eieren\n1 ui', 'en');
      expect(lines.map((l) => l.food?.name), [
        'Wheat flour',
        'Boiled egg',
        'Onion',
      ]);
    },
  );

  test('keeps a line it does not know, without a food', () {
    final lines = IngredientList.read(
      '200 g flour\n1 tsp fish sauce\n1 tsp fish sauce\n'
          '250 g burrata\nMix everything well.',
      'en',
    );
    expect(lines.map(_short), ['flour 200', '-', '-', '-', '-']);
    expect(lines[1].text, '1 tsp fish sauce');
  });

  test('a food chosen later gets the amount of the line', () {
    const burrata = FoodItem(
      id: 'own-1',
      name: 'Burrata',
      caloriesPer100: 260,
      proteinPer100: 11,
      carbsPer100: 1,
      fatPer100: 24,
    );
    final [weighed, spoons, tub] = IngredientList.read(
      '250 g burrata\n2 tbsp burrata\nburrata',
      'en',
    );
    expect(weighed.gramsOf(burrata), 250);
    expect(spoons.gramsOf(burrata), 30);
    expect(tub.gramsOf(burrata), isNull);
  });

  test('the foods somebody made go first', () {
    const own = FoodItem(
      id: 'own-2',
      name: 'Wheat flour',
      caloriesPer100: 340,
      proteinPer100: 12,
      carbsPer100: 68,
      fatPer100: 1,
    );
    final line = IngredientList.read(
      '200 g wheat flour',
      'en',
      own: const [own],
    ).single;
    expect(line.food!.id, 'own-2');
    expect(line.grams, 200);
  });

  test('nothing useful gives nothing, and nothing crashes', () {
    expect(IngredientList.read('', 'en'), isEmpty);
    expect(IngredientList.read(' \n\r\n \t', 'nl'), isEmpty);
    for (final text in ['12', 'g', '()', '½', '😀', '1/0', '%', '.*[(']) {
      for (final line in IngredientList.read(text, 'en')) {
        expect(line.food, isNull, reason: text);
      }
    }
    final huge = IngredientList.read('1/0 cup flour\n99999999 kg flour', 'en');
    expect(huge.map((l) => l.grams), [null, null]);
    expect(
      IngredientList.read('1 egg\n' * 500, 'en'),
      hasLength(IngredientList.maxLines),
    );
  });
}
