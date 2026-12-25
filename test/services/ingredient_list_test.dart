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

void _expectLines(String language, Map<String, String> lines) {
  expect(
    IngredientList.read(lines.keys.join('\n'), language).map(_short),
    lines.values,
    reason: language,
  );
}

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
        // The sheets, in a recipe.
        if (key == 'lasagne') continue;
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
    _expectLines('en', {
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
    _expectLines('pt', {
      '500 g de feijão preto': 'black-beans-dry 500',
      '1 lata de feijão preto': 'black-beans 240',
      '1 pacote de coco ralado': 'desiccated-coconut 100',
    });
    // A branch of thyme is a sprig, a branch of celery a stalk.
    _expectLines('fr', {
      '2 branches de céleri': 'celery 80',
      '2 branches de thym': 'fresh-herbs 4',
      '1/2 céleri-rave': 'celeriac 250',
      '1 gousse de vanille': 'spices 2',
    });
    _expectLines('pl', {
      '200 g ciasta francuskiego': 'puff-pastry 200',
      '100 g sera pleśniowego': 'blue-cheese 100',
    });
    _expectLines('ja', {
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
    _expectLines('zh', {
      '板豆腐 1塊': 'tofu 300',
      '油豆腐 5塊': '-',
      '白芝麻 1小匙': 'sesame-seeds 3',
      '芝麻油 1小匙': 'sunflower-oil 5',
    });
  });

  test('a point, a comma or a space can part the thousands', () {
    _expectLines('de', {'1.000 Gramm Mehl': 'flour 1000'});
    _expectLines('en', {'1,000 grams flour': 'flour 1000'});
    _expectLines('es', {'1.000 gramos de harina': 'flour 1000'});
    _expectLines('fr', {'1 000 g de farine': 'flour 1000'});
    _expectLines('pl', {'1 000 g mąki': 'flour 1000'});
  });

  test('a weight for each counts for all of them', () {
    _expectLines('en', {
      '4 chicken breasts, 150 g each': 'chicken-breast-raw 600',
      '3 large (about 600 g) potatoes': 'potatoes 600',
    });
    _expectLines('de', {
      '4 Hähnchenbrustfilets (à 150 g)': 'chicken-breast-raw 600',
    });
    _expectLines('nl', {'4 kipfilets van 150 gram': 'chicken-breast-raw 600'});
    _expectLines('fr', {
      '4 blancs de poulet de 150 g chacun': 'chicken-breast-raw 600',
    });
    _expectLines('es', {
      '4 pechugas de pollo de 150 g cada una': 'chicken-breast-raw 600',
    });
    _expectLines('it', {'4 petti di pollo da 150 g': 'chicken-breast-raw 600'});
    _expectLines('pt', {
      '4 filés de frango de 150 g cada': 'chicken-breast-raw 600',
    });
    _expectLines('pl', {
      '4 filety z kurczaka po 150 g': 'chicken-breast-raw 600',
    });
  });

  test('halves, quarters and numbers in words', () {
    _expectLines('en', {
      '1 and 1/2 cups flour': 'flour 191',
      'half a cup of sugar': 'sugar 102',
      'three eggs': 'boiled-egg 165',
      '1 cup plus 2 tbsp flour': 'flour 143',
      '1 lb 4 oz potatoes': 'potatoes 567',
    });
    _expectLines('de', {
      'ein halber Liter Milch': 'whole-milk 500',
      'drei Eier': 'boiled-egg 165',
    });
    _expectLines('nl', {
      'een halve ui': 'onion 50',
      'anderhalve liter melk': 'whole-milk 1500',
      'drie eieren': 'boiled-egg 165',
    });
    _expectLines('fr', {
      '1 et 1/2 cuillère à soupe de sucre': 'sugar 19',
      'un demi-litre de lait': 'whole-milk 500',
      'trois œufs': 'boiled-egg 165',
    });
    _expectLines('es', {
      '1 taza y media de harina': 'flour 191',
      '1/4 de kilo de harina': 'flour 250',
      'tres huevos': 'boiled-egg 165',
    });
    _expectLines('it', {
      '1 cucchiaio e mezzo di zucchero': 'sugar 19',
      'tre uova': 'boiled-egg 165',
    });
    _expectLines('pt', {
      '1 xícara e meia de farinha de trigo': 'flour 191',
      'três ovos': 'boiled-egg 165',
    });
    _expectLines('pl', {
      'półtorej szklanki mleka': 'whole-milk 375',
      'trzy jajka': 'boiled-egg 165',
    });
    _expectLines('tr', {
      '1 buçuk su bardağı süt': 'whole-milk 300',
      'üç yumurta': 'boiled-egg 165',
    });
    _expectLines('ja', {'砂糖 1と1/2大さじ': 'sugar 19'});
    _expectLines('zh', {'糖 1又1/2大匙': 'sugar 19'});
  });

  test('spoons with an adjective, splashes and knobs', () {
    _expectLines('en', {'a splash of milk': 'whole-milk 15'});
    _expectLines('de', {
      '2 gehäufte EL Zucker': 'sugar 26',
      '1 gestr. TL Salz': 'salt 6',
      'einen Schuss Milch': 'whole-milk 15',
    });
    _expectLines('nl', {'een scheutje melk': 'whole-milk 15'});
    _expectLines('fr', {
      // The spoon, not the soup.
      '1 cuil. à soupe de miel': 'honey 21',
      'une noix de beurre': 'butter 15',
      '2 pots de sucre': 'sugar 213',
    });
    _expectLines('es', {
      'un chorrito de leche': 'whole-milk 15',
      '1 rama de apio': 'celery 40',
    });
    _expectLines('it', {'una noce di burro': 'butter 15'});
    _expectLines('pt', {
      '1 col. (sopa) de óleo': 'sunflower-oil 14',
      '2 colheres (chá) de açúcar': 'sugar 9',
    });
    _expectLines('pl', {'1 płaska łyżeczka soli': 'salt 6'});
  });

  test('a packet weighs what the shop sells, or asks', () {
    _expectLines('en', {
      '1 box pasta': 'pasta-dry ?',
      '1 stick butter': 'butter 113',
    });
    _expectLines('de', {
      '1 Packung Nudeln': 'pasta-dry ?',
      '1 Päckchen Backpulver': 'baking-powder 15',
      '1 Päckchen Trockenhefe': 'yeast 7',
    });
    _expectLines('nl', {
      '1 pakje boter': 'butter 250',
      '1 pakje bakpoeder': 'baking-powder 15',
    });
    _expectLines('pl', {
      '1 kostka masła': 'butter 200',
      '1 paczka makaronu': 'pasta-dry ?',
      '2 pączki': 'doughnut 120',
    });
    _expectLines('tr', {'1 paket kabartma tozu': 'baking-powder 15'});
  });

  test('a leaf, a sheet and a stalk are not a whole one', () {
    _expectLines('en', {
      '12 lasagne sheets': 'pasta-dry 240',
      '4 lettuce leaves': 'lettuce 120',
      '2 pak choi': 'bok-choy 400',
    });
    _expectLines('nl', {'4 slablaadjes': 'lettuce 120'});
    _expectLines('pt', {'12 folhas de massa para lasanha': 'pasta-dry 240'});
    _expectLines('pl', {'2 liście laurowe': 'dried-herbs 0'});
    _expectLines('ja', {
      'キャベツ 3枚': 'cabbage 150',
      'レタス 2枚': 'lettuce 60',
      '長ねぎ 1本': 'spring-onions 100',
    });
  });

  test('cooked and tinned is not dry', () {
    _expectLines('en', {'400 g jar of chickpeas': 'chickpeas 400'});
    _expectLines('de', {
      '250 g gekochter Reis': 'rice 250',
      '200 g vorgekochte Linsen': 'lentils 200',
      '1 Glas Kichererbsen': 'chickpeas 240',
    });
    _expectLines('it', {'240 g ceci lessati': 'chickpeas 240'});
    _expectLines('fr', {'240 g de pois chiches en conserve': 'chickpeas 240'});
    _expectLines('pl', {'200 g ugotowanego ryżu': 'rice 200'});
  });

  test('a word inside another food does not win', () {
    _expectLines('en', {
      '500 ml chicken broth': 'stock 500',
      '500 ml beef broth': 'stock 500',
      '1 red pepper, sliced': 'bell-pepper 150',
      '1 pepper, chopped': 'bell-pepper 150',
      '1 tsp pepper': 'black-pepper 2',
      '50 g bread crumbs': 'breadcrumbs 50',
      '1 tin tuna in olive oil': 'tuna 110',
    });
    _expectLines('de', {'200 g Fetakäse': 'feta 200'});
    _expectLines('nl', {'200 g fetakaas': 'feta 200'});
    _expectLines('es', {'500 ml de caldo de carne': 'stock 500'});
    _expectLines('pt', {'1 pão francês': 'bread-roll 50'});
    _expectLines('pl', {
      '400 ml mleka kokosowego': 'coconut-milk 400',
      '200 ml śmietanki 18%': 'cooking-cream 200',
      '200 ml śmietanki 30%': 'whipping-cream 200',
      '200 ml śmietany 18%': 'sour-cream 200',
    });
    _expectLines('tr', {'500 g bal kabağı': 'pumpkin 500'});
    _expectLines('zh', {
      // Sauces and a soybean the list does not have.
      '沙茶醬 1大匙': '-',
      '甜麵醬 1大匙': '-',
      '黑豆 100克': '-',
    });
  });

  test('a food by the first word of its name', () {
    _expectLines('es', {
      '2 filetes de salmón fresco (150 g cada uno)': 'salmon 300',
      '1 berenjena mediana': 'aubergine 300',
      '50 g de cacahuetes tostados': 'peanuts 50',
    });
    _expectLines('fr', {'2 filets de maquereau': 'mackerel 150'});
    _expectLines('pt', {'100 g de aveia em flocos': 'oats 100'});
    _expectLines('pl', {'200 g mrożonego groszku': 'peas 200'});
  });

  test('lasagne in a recipe is the sheets', () {
    _expectLines('en', {'9 lasagne sheets': 'pasta-dry 180'});
    _expectLines('it', {
      '8 sfoglie di lasagna': 'pasta-dry 160',
      '250 g di lasagne': 'pasta-dry 250',
    });
    _expectLines('fr', {'8 feuilles de lasagne': 'pasta-dry 160'});
  });

  test('a whole chicken, a loaf and a melon ask how much they weigh', () {
    _expectLines('en', {
      '1 rotisserie chicken, shredded': 'chicken-breast-raw ?',
      '2 chicken breasts': 'chicken-breast-raw 300',
      '2 chicken legs': 'chicken-thigh-raw 240',
      '4 chicken drumsticks': 'chicken-thigh-raw 280',
      '500 g chicken': 'chicken-breast-raw 500',
      '1 watermelon': 'watermelon ?',
      '2 slices of bread': 'wholemeal-bread 70',
      '2 slices of ham': 'ham 50',
    });
    _expectLines('de', {
      '1 Hähnchen': 'chicken-breast-raw ?',
      '1 Hähnchen (ca. 1,2 kg)': 'chicken-breast-raw 1200',
      '2 Hähnchenbrustfilets': 'chicken-breast-raw 300',
      '4 Hähnchenkeulen': 'chicken-thigh-raw 480',
      '1 Brot': 'wholemeal-bread ?',
      '2 Scheiben Brot': 'wholemeal-bread 70',
    });
    _expectLines('fr', {
      '1 poulet fermier': 'chicken-breast-raw ?',
      '2 escalopes de poulet': 'chicken-breast-raw 300',
      '1 pain': 'wholemeal-bread ?',
    });
    _expectLines('es', {
      '1 pollo troceado': 'chicken-breast-raw ?',
      '2 pechugas de pollo': 'chicken-breast-raw 300',
    });
    _expectLines('it', {
      '1 pollo': 'chicken-breast-raw ?',
      '2 petti di pollo': 'chicken-breast-raw 300',
    });
    _expectLines('nl', {
      '1 kip': 'chicken-breast-raw ?',
      '2 kipfilets': 'chicken-breast-raw 300',
      '4 kippenbouten': 'chicken-thigh-raw 480',
    });
    _expectLines('pl', {
      '1 kurczak': 'chicken-breast-raw ?',
      '2 piersi z kurczaka': 'chicken-breast-raw 300',
      '4 pałki z kurczaka': 'chicken-thigh-raw 280',
    });
    _expectLines('pt', {
      '1 frango': 'chicken-breast-raw ?',
      '2 peitos de frango': 'chicken-breast-raw 300',
      '4 coxas de frango': 'chicken-thigh-raw 480',
    });
    _expectLines('tr', {
      '1 adet tavuk': 'chicken-breast-raw ?',
      '2 adet tavuk göğsü': 'chicken-breast-raw 300',
      '4 tavuk baget': 'chicken-thigh-raw 280',
    });
    _expectLines('ja', {
      '鶏むね肉 1枚': 'chicken-breast-raw 150',
      'ハム 4枚': 'ham 100',
    });
    _expectLines('zh', {'雞胸肉 1片': 'chicken-breast-raw 150'});
  });

  test('a steak is beef, until it says something else', () {
    _expectLines('en', {
      '1 steak': 'beef-steak-raw 180',
      '2 sirloin steaks': 'beef-steak-raw 360',
      '2 tuna steaks': 'tuna 200',
      '2 salmon steaks': 'salmon 250',
    });
    _expectLines('de', {'2 Rumpsteaks': 'beef-steak-raw 360'});
    _expectLines('fr', {
      '2 steaks': 'beef-steak-raw 360',
      '2 steaks hachés': 'minced-beef-raw 250',
    });
    _expectLines('nl', {'2 biefstukken': 'beef-steak-raw 360'});
  });

  test('new potatoes are small', () {
    _expectLines('en', {
      '12 new potatoes': 'potatoes 480',
      '3 potatoes': 'potatoes 360',
      '500 g baby potatoes': 'potatoes 500',
    });
    _expectLines('fr', {'12 pommes de terre grenaille': 'potatoes 480'});
  });

  test('the leaves of a lime are no lemon', () {
    _expectLines('en', {
      '4 kaffir lime leaves': '-',
      '3 dried lime leaves': '-',
      '2 limes': 'lemon 120',
    });
    _expectLines('es', {'2 hojas de lima': '-'});
    _expectLines('fr', {'4 feuilles de citron vert': '-'});
    _expectLines('pl', {'4 liście limonki': '-'});
    _expectLines('ja', {'ライムの葉 4枚': '-'});
  });

  test('a packet of sugar can be a kilo, one of vanilla sugar is small', () {
    _expectLines('en', {
      '1 bag of sugar': 'sugar ?',
      '2 sachets vanilla sugar': 'sugar 16',
    });
    _expectLines('de', {
      '1 Packung Zucker': 'sugar ?',
      '1 Päckchen Vanillezucker': 'sugar 8',
    });
    _expectLines('nl', {
      '1 pak suiker': 'sugar ?',
      '1 zakje vanillesuiker': 'sugar 8',
    });
    _expectLines('pl', {'1 opakowanie cukru waniliowego': 'sugar 8'});
    _expectLines('tr', {
      '1 paket şeker': 'sugar ?',
      '1 paket vanilya': 'sugar 8',
    });
  });

  test('125 g each is for every one of them', () {
    _expectLines('nl', {
      '4 zalmfilets (elk 125 g)': 'salmon 500',
      '4 zalmfilets van elk 125 g': 'salmon 500',
    });
    _expectLines('it', {'4 filetti di salmone, 125 g cad.': 'salmon 500'});
    _expectLines('pl', {'4 filety z łososia, każdy ok. 125 g': 'salmon 500'});
    _expectLines('tr', {'4 somon fileto, tanesi 125 g': 'salmon 500'});
    _expectLines('fr', {'2 pavés de saumon, 125 g chaque': 'salmon 250'});
    _expectLines('es', {'4 filetes de salmón, 125 g c/u': 'salmon 500'});
  });

  test('a paste is not pasta', () {
    _expectLines('en', {
      '1 tbsp chilli paste': '-',
      '2 tbsp harissa paste': '-',
      '2 tbsp tahini paste': 'tahini 32',
      '2 tbsp white miso paste': 'miso 36',
      '1 tbsp tomato paste': 'tomato-puree 15',
    });
    _expectLines('it', {
      '1 cucchiaio di pasta di acciughe': '-',
      '350 g di pasta di semola': 'pasta-dry 350',
      '320 g di pasta di riso': 'pasta-dry 320',
    });
    _expectLines('de', {
      '1 EL Currypaste': '-',
      '300 g Vollkornpasta': 'pasta-dry 300',
      '300 g Dinkelpasta': 'pasta-dry 300',
    });
    _expectLines('nl', {
      '1 el knoflookpasta': '-',
      '300 g speltpasta': 'pasta-dry 300',
      '250 g eierpasta': 'pasta-dry 250',
      '300 g pasta': 'pasta-dry 300',
    });
    _expectLines('fr', {
      '1 c. à soupe de pâte de piment': '-',
      '200 g de pâtes': 'pasta-dry 200',
    });
  });

  test('a dozen, half of one, and a pair', () {
    _expectLines('en', {
      'half a dozen eggs': 'boiled-egg 330',
      'a dozen eggs': 'boiled-egg 660',
      'a couple of eggs': 'boiled-egg 110',
      '2 pears': 'pear 320',
    });
    _expectLines('es', {'un par de huevos': 'boiled-egg 110'});
    _expectLines('it', {'un paio di uova': 'boiled-egg 110'});
    _expectLines('fr', {"une paire d'œufs": 'boiled-egg 110'});
    _expectLines('pt', {'um par de ovos': 'boiled-egg 110'});
    // "A few".
    _expectLines('de', {'ein paar Eier': 'boiled-egg ?'});
    _expectLines('nl', {'een paar eieren': 'boiled-egg ?'});
    _expectLines('pl', {
      'parę jajek': 'boiled-egg ?',
      'pół tuzina jajek': 'boiled-egg 330',
    });
  });

  test('milk with little fat, and egg white in Turkish', () {
    _expectLines('en', {
      '200 ml 2% milk': 'semi-skimmed-milk 200',
      '250 ml low-fat milk': 'semi-skimmed-milk 250',
      '250 ml skim milk': 'skimmed-milk 250',
      '200 ml milk (3.5% fat)': 'whole-milk 200',
      '100 g chocolate (70%)': 'dark-chocolate 100',
    });
    _expectLines('de', {
      '200 ml Milch (1,5 % Fett)': 'semi-skimmed-milk 200',
      '200 ml Milch (0,3 %)': 'skimmed-milk 200',
    });
    _expectLines('pl', {
      '200 ml mleka 1,5%': 'semi-skimmed-milk 200',
      '200 ml mleka 0,5%': 'skimmed-milk 200',
      '200 ml mleka 3,2%': 'whole-milk 200',
    });
    _expectLines('pt', {
      '200 ml de leite magro': 'skimmed-milk 200',
      '200 ml de leite meio-gordo': 'semi-skimmed-milk 200',
    });
    _expectLines('tr', {
      '200 ml süt (%1,5 yağlı)': 'semi-skimmed-milk 200',
      '2 yumurta akı': 'egg-white 66',
    });
  });

  test('salted butter, and tuna in water', () {
    _expectLines('fr', {'50 g de beurre demi-sel': 'butter 50'});
    _expectLines('nl', {
      '1 blikje tonijn op water': 'tuna 110',
      '1 blikje tonijn op olijfolie': 'tuna 110',
    });
  });

  test('fish without a name is white, and squid is no fish', () {
    _expectLines('en', {
      '500 g fish': 'cod 500',
      '2 salmon fillets': 'salmon 250',
      '1 tin sardines in oil': 'sardines 85',
      '1 tbsp fish sauce': '-',
    });
    _expectLines('de', {
      '500 g Fischfilet': 'cod 500',
      '100 g Sardinen in Öl, abgetropft': 'sardines 100',
      '300 g Tintenfisch': '-',
    });
    _expectLines('es', {'500 g de pescado blanco': 'cod 500'});
    _expectLines('zh', {
      '魚片 300克': 'cod 300',
      '鮭魚 200克': 'salmon 200',
      '沙丁魚罐頭 1罐': 'sardines 85',
      '魷魚 200克': '-',
      '魚露 1大匙': '-',
    });
  });

  test('a sauce without a name is not a sausage', () {
    _expectLines('pl', {
      '2 łyżki jasnego sosu sojowego': 'soy-sauce 30',
      '2 łyżki sosu ostrygowego': '-',
      '2 parówki': 'frankfurter 100',
    });
    _expectLines('tr', {
      '2 yemek kaşığı az tuzlu soya sosu': 'soy-sauce 30',
      '1 yemek kaşığı acı sos': '-',
      '2 adet sosis': 'frankfurter 100',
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
