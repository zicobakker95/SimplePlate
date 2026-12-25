import '../models/food_item.dart';
import 'basic_foods.dart';

/// One line of a recipe, as somebody pasted it: "2 el olijfolie".
class IngredientLine {
  const IngredientLine(this.text, {this.food, this.amount});

  /// The line itself, without its bullet.
  final String text;

  /// The food it is about, or null when none fits.
  final FoodItem? food;

  final IngredientAmount? amount;

  /// The grams of [food], or null when the line doesn't say or nobody can
  /// know: "a tin of soup".
  double? get grams => food == null ? null : gramsOf(food!);

  /// The grams this line means when it is about [item].
  double? gramsOf(FoodItem item) {
    final key = BasicFoods.keyIn(item);
    final amount = this.amount;
    if (amount == null) return _toTaste.contains(key) ? 1 : null;
    final grams = amount._gramsOf(item, key);
    if (grams == null || grams <= 0 || grams > 100000) return null;
    return grams < 10 ? (grams * 10).round() / 10 : grams.roundToDouble();
  }
}

/// How much of it: "1½ cups".
class IngredientAmount {
  const IngredientAmount(this.quantity, this.measure, [this.size = 1]);

  final double quantity;
  final IngredientMeasure measure;

  /// Grams or millilitres in one, for the measures that have them. For a
  /// stick, the grams when it is butter.
  final double size;

  double? _gramsOf(FoodItem item, String? key) {
    double? each() => _pieces[key] ?? _portion(item);
    double? times(double? grams) => grams == null ? null : quantity * grams;
    return switch (measure) {
      // A branch of thyme is a sprig, a branch of celery a stalk.
      IngredientMeasure.weight when size == _sprig && key == 'celery' =>
        quantity * _pieces[key]!,
      IngredientMeasure.weight => quantity * size,
      IngredientMeasure.volume => quantity * size * _density(key),
      IngredientMeasure.piece => times(each()),
      IngredientMeasure.leaf => times(_leaves[key] ?? each()),
      IngredientMeasure.head => times(key == 'garlic' ? 40 : each()),
      IngredientMeasure.bunch => times(_bunches[key]),
      IngredientMeasure.stick => times(
        key == 'butter' || key == 'margarine' ? size : each(),
      ),
      IngredientMeasure.tin => times(_tins[key]),
      IngredientMeasure.packet => times(_packets[key]),
      // "250 pasta" is grams, "2 onions" are onions.
      IngredientMeasure.none =>
        quantity >= 25 ? quantity : times(_whole[key] ?? each()),
    };
  }

  static const _sprig = 2.0;

  static double? _portion(FoodItem item) =>
      item.hasServingSize ? item.servingSizeGrams : null;

  /// Grams in a millilitre. A cup of flour is half as heavy as one of water.
  static double _density(String? key) {
    if (key == null) return 1;
    return _densities[key] ?? (_liquids.contains(key) ? 1 : 0.6);
  }
}

enum IngredientMeasure {
  weight,
  volume,
  piece,
  leaf,
  head,
  bunch,
  stick,
  tin,
  packet,
  none,
}

/// Reads the ingredients of a recipe from plain text, one on every line.
///
/// Nobody types "200 g plain flour, sifted" into a search field, so this looks
/// for the longest name it knows on the line. It only knows the foods that
/// come with the app and the ones people made themselves: a guess from Open
/// Food Facts would be a random packet. What it can't place stays on the list
/// without a food, for the user to choose one.
class IngredientList {
  IngredientList._();

  /// More lines than any recipe has.
  static const maxLines = 60;

  /// The ingredients in [text], with the names of the foods in [language].
  /// [own] are the foods somebody made: they win when the name is the same.
  ///
  /// The recipe may be in another language than the app. The one that knows
  /// the most lines is taken.
  static List<IngredientLine> read(
    String text,
    String language, {
    List<FoodItem> own = const [],
  }) {
    final lines = [
      for (final line in text.split(RegExp(r'[\r\n]+')).map(_withoutBullet))
        if (line.isNotEmpty && !_isHeading(line) && !_isServings(line)) line,
    ].take(maxLines).toList();
    final byName = {
      for (final item in own.reversed) BasicFoods.fold(item.name): item,
    };

    var best = <IngredientLine>[];
    var bestCount = -1;
    for (final l in {language, ...BasicFoods.languages}) {
      final read = [
        for (final line in lines) _readLine(line, l, language, byName),
      ];
      final count = read.where((r) => r.food != null).length;
      if (count > bestCount) {
        best = read;
        bestCount = count;
      }
      if (count == lines.length) break;
    }
    return best;
  }

  static String _withoutBullet(String line) =>
      line.replaceFirst(_bullet, '').replaceFirst(_listNumber, '').trim();

  static final _bullet = RegExp(
    r'^(\[[ xX]?\]|[^\p{L}\p{N}(（½⅓⅔¼¾])+',
    unicode: true,
  );
  static final _listNumber = RegExp(r'^\d{1,2}[.)]\s+(?=[\d½⅓⅔¼¾])');

  /// "For the sauce:", "Ingredients".
  static bool _isHeading(String line) =>
      line.endsWith(':') ||
      line.endsWith('：') ||
      _headings.contains(BasicFoods.fold(line));

  /// "Serves 4", "Zutaten für 4 Portionen", "（2人分）".
  static bool _isServings(String line) =>
      line.contains(_digits) && _servings.hasMatch(BasicFoods.fold(line));

  static final _servings = RegExp(
    r'^(serves|makes|yields?)\b|人(分|份)|kisilik|'
    r'\b(for|voor|fur|pour|para|per|dla) (\w+ ){0,2}\d+ '
    r'(people|servings|pers|portion|porcj|porcion|porzion|porco|osob|pessoa)',
  );

  static IngredientLine _readLine(
    String line,
    String language,
    String shownIn,
    Map<String, FoodItem> own,
  ) {
    final text = _plainNumbers(line, language);

    // "1 tin (400 g) tomatoes": what is in brackets only adds a weight.
    final bracketed = [for (final m in _brackets.allMatches(text)) m[0]!];
    final amounts = <_Found>[];
    var words = '';
    for (final part in text.replaceAll(_brackets, ' ').split(_separator)) {
      final (found, rest) = _amountsIn(part, language);
      amounts.addAll(found);
      // "8 boneless, skinless chicken thighs": the food comes later.
      if (words.isEmpty || words.split(' ').every(_describing.contains)) {
        words = rest;
      }
    }
    for (final part in bracketed) {
      amounts.addAll(
        _amountsIn(part, language, inBrackets: true).$1.where(
          (a) =>
              a.measure == IngredientMeasure.weight ||
              a.measure == IngredientMeasure.volume,
        ),
      );
    }
    final phrase = _withoutParticles(
      words.replaceAll(_asYouLike, ' ').replaceFirst(_packedIn, ''),
      language,
    );
    var amount = _best(amounts);

    // A sentence is part of the method, not an ingredient.
    if (phrase.isEmpty ||
        (amount == null && phrase.split(' ').length > _wordsAtMost)) {
      return IngredientLine(line, amount: amount);
    }
    final mine = own[phrase];
    if (mine != null) return IngredientLine(line, food: mine, amount: amount);

    var key = _keyFor(phrase, language);
    if (key != null) {
      final all = ' ${BasicFoods.fold(text)} ';
      // "Ein Glas Kichererbsen" is a jar, "ein Glas Milch" a drink.
      if (_pulses.contains(key) &&
          (amount?.measure == IngredientMeasure.volume ||
              amount?.measure == IngredientMeasure.none) &&
          _jar.hasMatch(all)) {
        amount = IngredientAmount(amount!.quantity, IngredientMeasure.tin);
        amounts.add(const _Found(1, IngredientMeasure.tin, 1));
      }
      final cooked =
          amounts.any((a) => a.measure == IngredientMeasure.tin) ||
          _cooked.any((w) => all.contains(_isSpaced(w) ? ' $w ' : w));
      if (!cooked) {
        // A recipe weighs what goes into the pan.
        for (final state in const ['raw', 'dry']) {
          if (BasicFoods.byKey('$key-$state', language) != null) {
            key = '$key-$state';
            break;
          }
        }
      }
      final counted =
          amount != null &&
          (amount.measure == IngredientMeasure.piece ||
              amount.measure == IngredientMeasure.leaf ||
              amount.measure == IngredientMeasure.none && amount.quantity < 25);
      // "1 pepper" is one to eat.
      if (key == 'black-pepper' && counted && _onePepper.contains(phrase)) {
        key = 'bell-pepper';
      }
      // The leaves of a lime are a spice.
      if (key == 'lemon' && _leafOf.hasMatch(all)) key = null;
      // A packet of vanilla sugar is a small one, one of sugar can be a kilo.
      if (key == 'sugar' &&
          amount?.measure == IngredientMeasure.packet &&
          !_vanilla.hasMatch(all)) {
        amount = null;
      }
      // Lasagne that goes into a recipe is the sheets, not a plate of it.
      if (key == 'lasagne' &&
          (amount?.measure == IngredientMeasure.leaf ||
              amount?.measure == IngredientMeasure.weight)) {
        key = 'pasta-dry';
      }
      final fat = _fat.firstMatch(line);
      if (fat != null) {
        final percent = int.parse(fat[1] ?? fat[2]!);
        if (key == 'whole-milk' && percent < 3) {
          key = percent == 0 ? 'skimmed-milk' : 'semi-skimmed-milk';
        }
        if (key == 'milk-chocolate' && percent >= 50) key = 'dark-chocolate';
        if (key == 'whipping-cream' && percent < 25) key = 'cooking-cream';
        if (key == 'sour-cream' && percent >= 30) key = 'whipping-cream';
      }
      if (_dried.any((w) => all.contains(_isSpaced(w) ? ' $w' : w))) {
        // Dried tomatoes have ten times the energy of fresh ones.
        if (key == 'fresh-herbs') {
          key = 'dried-herbs';
        } else if (key != null &&
            BasicFoods.byKey(key, language)!.caloriesPer100 < 160) {
          key = null;
        }
      }
      // Ten cherry tomatoes aren't a kilo.
      if (counted && key != null) {
        for (final (food, name, grams) in _kinds) {
          if (key == food && name.hasMatch(all)) {
            amount = IngredientAmount(
              amount!.quantity,
              IngredientMeasure.weight,
              grams,
            );
          }
        }
        // Nobody knows how much a whole chicken or a loaf weighs.
        if (amount!.measure == IngredientMeasure.none &&
                _boughtWhole.contains(key) ||
            key.startsWith('chicken-breast') && !_oneBreast.hasMatch(all)) {
          amount = null;
        }
      }
    }
    return IngredientLine(
      line,
      food: key == null ? null : BasicFoods.byKey(key, shownIn),
      amount: amount,
    );
  }

  static const _wordsAtMost = 6;

  /// "Cream, 18%", and "%18" in Turkish.
  static final _fat = RegExp(r'(\d{1,2})(?:[.,]\d+)?\s*[%％]|[%％]\s?(\d{1,2})');

  static final _jar = RegExp(r' (glas|glaser|glazen|pot|potten) ');

  /// "As much as you like".
  static final _asYouLike = RegExp(
    // But "okonomiyaki" is a pancake.
    '${['適量', '適宜', '酌量', 'お好みで', 'お好み'].map(BasicFoods.fold).join('|')}'
    '(?!焼)',
  );

  /// Tuna in olive oil is tuna.
  static final _packedIn = RegExp(
    r'(?<=\S) (in|en|em|op|w|al|a l) (\w+ ){0,2}(oil|brine|water|juice|ol|olivenol|'
    'sonnenblumenol|wasser|saft|olie|olijfolie|zonnebloemolie|sap|aceite|agua|'
    'escabeche|natural|naturel|naturale|huile|eau|jus|oleo|azeite|salmoura|'
    r'oleju|wodzie|zalewie|olio|acqua|salamoia)\b.*$',
  );

  // Numbers

  /// [line] with every number as "1.5": ½, 1 1/2, 1,5, ２００, 半 and "2 to 3".
  static String _plainNumbers(String line, String language) {
    var t = String.fromCharCodes([
      for (final r in line.runes) r >= 0xff01 && r <= 0xff5e ? r - 0xfee0 : r,
    ]);
    t = t.replaceAllMapped(
      _vulgar,
      (m) => _short((double.tryParse(m[1] ?? '') ?? 0) + _vulgars[m[2]]!),
    );
    t = t.replaceAllMapped(_fraction, (m) {
      final below = int.parse(m[3]!);
      if (below == 0) return m[0]!;
      return _short(
        (double.tryParse(m[1] ?? '') ?? 0) + int.parse(m[2]!) / below,
      );
    });
    t = t.replaceAllMapped(_thousands, (m) => '${m[1]}${m[2]}');
    t = t.replaceAllMapped(_spacedThousands, (m) {
      // "2 400 g tins" in English, "1 500 g" where a space is what is usual.
      final (measure, _) =
          _units[_unitAt(BasicFoods.fold(m.input.substring(m.end)))] ??
          (null, 0);
      final isOne =
          m[2] == '000' ||
          _spacedNumbers.contains(language) &&
              measure != IngredientMeasure.tin &&
              measure != IngredientMeasure.packet;
      return isOne ? '${m[1]}${m[2]}${m[3]}' : m[0]!;
    });
    t = t.replaceAllMapped(_decimalComma, (m) => '${m[1]}.${m[2]}');
    t = t.replaceAllMapped(_countedInSigns, (m) => _short(_signs[m[1]]!));
    t = t.replaceAll(_notAnAmount, ' ');
    t = t.replaceAllMapped(_spoonInBrackets, (m) => 'de ${m[1]}');
    t = _wordsAsNumbers(t.trim(), language);
    t = t.replaceAllMapped(_range, (m) {
      final from = double.parse(m[1]!);
      final to = double.parse(m[2]!);
      return from < to ? _short((from + to) / 2) : m[0]!;
    });
    t = t.replaceAllMapped(
      _times,
      (m) => _short(double.parse(m[1]!) * double.parse(m[2]!)),
    );
    t = t.replaceFirstMapped(_plus, (m) {
      final (unit, rest) = _measureIn(BasicFoods.fold(m[2]!)) ?? ('', '-');
      final said = BasicFoods.fold(m[4]!);
      final (more, name) = _measureIn(said) ?? ('', '');
      final (measure, size) = _units[unit] ?? (null, 0.0);
      final (sameMeasure, moreSize) = _units[more] ?? (null, 0.0);
      if (rest.isNotEmpty || measure != sameMeasure) return m[0]!;
      final sum = double.parse(m[1]!) * size + double.parse(m[3]!) * moreSize;
      // Without the second measure.
      final words = name.isEmpty ? 0 : name.split(' ').length;
      final food = m[4]!
          .split(' ')
          .skip(said.split(' ').length - words)
          .join(' ');
      return switch (measure) {
        IngredientMeasure.weight => '${_short(sum)} g $food',
        IngredientMeasure.volume => '${_short(sum)} ml $food',
        _ => m[0]!,
      };
    });
    if (!t.contains(_digit) && _looseMeasure(BasicFoods.fold(t))) t = '1 $t';
    return t;
  }

  /// [text] with the numbers people write in words: "two", "half a", "1 cup
  /// and a half", "a quarter of a", "a dozen".
  static String _wordsAsNumbers(String text, String language) {
    // Nobody knows how much "a little" is.
    var t = text.replaceFirst(_aLittle, '');
    t = t.replaceFirstMapped(
      _knobOf,
      (m) => m[1]!.length < 5 ? 'knob ' : 'tsp ',
    );
    double? word(String name) => _numberWords[language]?[BasicFoods.fold(name)];

    final first = _firstWord.firstMatch(t);
    final value = first == null ? null : word(first[0]!);
    if (value != null) {
      final rest = t.substring(first!.end).trimLeft();
      final second = _orSecond.firstMatch(rest);
      final to = second == null ? null : word(second[2]!);
      t = to != null
          ? '${_short(value)} ${second![1]} ${_short(to)}${rest.substring(second.end)}'
          // "A ½ cup" is half a cup.
          : rest.startsWith('0.')
          ? rest
          : '${_short(value)} $rest';
    }
    t = t.replaceFirst(_half, '0.5 ');
    t = t.replaceFirstMapped(_part, (m) {
      if (m[2]!.toLowerCase().startsWith('quart') &&
          !m[2]!.contains('o') &&
          !m[2]!.toLowerCase().startsWith('quarter') &&
          language != 'fr') {
        return m[0]!;
      }
      final of = _quarter.hasMatch(m[2]!) ? 4 : 3;
      return '${_short((double.tryParse(m[1] ?? '') ?? 1) / of)} ';
    });
    t = t.replaceFirstMapped(_andHalf, (m) {
      final unit = BasicFoods.fold(m[2]!);
      final rest = BasicFoods.fold(m.input.substring(m.end));
      // Not "1 cup and ½ teaspoon".
      if (unit.isNotEmpty &&
          (!_units.containsKey(unit) || _measureIn(rest) != null)) {
        return m[0]!;
      }
      final more = double.tryParse(m[3]!) ?? 0.5;
      return '${_short(double.parse(m[1]!) + more)}${m[2]}';
    });
    t = t.replaceFirstMapped(
      _pair,
      (m) => '${_short((double.tryParse(m[1] ?? '') ?? 1) * 2)} ',
    );
    return t.replaceFirstMapped(
      _dozen,
      (m) => '${_short((double.tryParse(m[1] ?? '') ?? 1) * 12)} ',
    );
  }

  /// "Handful of parsley", without a number.
  static bool _looseMeasure(String text) {
    final unit = _unitAt(text);
    if (unit == null || unit.length == text.length) return false;
    final (measure, size) = _units[unit]!;
    return measure == IngredientMeasure.bunch ||
        // "Splash of milk". Shorter ones are words as well: "el", "cs".
        (measure == IngredientMeasure.volume &&
            size == 15 &&
            unit.length > 3) ||
        (measure == IngredientMeasure.weight &&
            const [0.5, 2.0, 15.0, 30.0].contains(size));
  }

  static String _short(double value) =>
      value.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');

  static final _digit = RegExp(r'\d');
  static final _digits = RegExp(r'[\d０-９]');
  static final _firstWord = RegExp(r"^\p{L}+(?=['’\s])['’]?", unicode: true);

  /// Between the one and the half: "1 and 1/2", "1 e 1/2", "1又1/2".
  static const _and =
      r'(?:\s*(?:と|又|&|\+)\s*|\s+(?:and|und|en|et|y|e|i|ve)\s+)';
  static final _vulgar = RegExp(
    '(?:(\\d+)(?:$_and|\\s*))?([½⅓⅔¼¾⅛⅜⅝⅞⅕⅖⅗⅘⅙⅚])',
    caseSensitive: false,
  );
  static final _fraction = RegExp(
    '(?<![\\d/.,])(?:(\\d+)(?:$_and|\\s+))?'
    r'(\d{1,2})\s*[/⁄]\s*(\d{1,2})(?![\d/])',
    caseSensitive: false,
  );
  static const _grams = r'(?=\s*-?(?:g|gr|ml|克|公克|gram\p{L}*)(?!\p{L}))';
  static final _thousands = RegExp(
    "(?<![\\d.,])([1-9]\\d{0,2})[.,'’](\\d{3})$_grams",
    unicode: true,
    caseSensitive: false,
  );
  static final _spacedThousands = RegExp(
    r'(?<![\d.,])([1-9]\d{0,2})\s(\d{3})(\s*(?:g|gr|ml|gram\p{L}*)(?!\p{L}))',
    unicode: true,
    caseSensitive: false,
  );
  static const _spacedNumbers = {'fr', 'pl', 'es', 'pt'};
  static final _aLittle = RegExp(
    r"^(?:(?:an?|une?|ein|een|una?|uma?)\s+)?(?:little|bit|few|some|wenig|"
    r'bisschen|einige|paar|beetje|enkele|wat|peu|quelques|poco|poquito|algunas|'
    r"algunos|po['’]|alcune|alcuni|trochę|odrobina|kilka|pouco|pouquinho|"
    r"algumas|biraz|birkaç)(?!\p{L})\s*(?:(?:of|van|de|di)\s+|d['’])?(?=\S)",
    unicode: true,
    caseSensitive: false,
  );

  /// A walnut of butter is a knob, a hazelnut of it a teaspoon.
  static final _knobOf = RegExp(
    r'(?<!\p{L})(noix|noce|nuez|noz|noisette|nocciola)\s+(?:de|di)\s+'
    '(?=beurre|burro|mantequilla|manteiga)',
    unicode: true,
    caseSensitive: false,
  );
  static final _orSecond = RegExp(
    r'^(to|or|bis|oder|à|ou|a|o|tot|of|do|lub|até|veya)\s+(\p{L}+)(?!\p{L})',
    unicode: true,
    caseSensitive: false,
  );

  /// "Half an onion", but not half and half.
  static final _half = RegExp(
    r'^(?:1\s+)?(?:half|halve|halb\p{L}{0,2}|demie?|medi[oa]|mezz[oa]|mei[oa]|'
    r"pół|yarım)(?:[\s-]+|['’])(?!(?:and|om|fat|crema|sel)(?!\p{L})|&|écrém)",
    unicode: true,
    caseSensitive: false,
  );

  /// "A quarter of a cup". A quart is one in French only.
  static final _part = RegExp(
    r'^(?:(\d+(?:\.\d+)?)\s+)?(quarters?|quarts?|quart[oi]|quartos|cuartos?|'
    r'viertel|kwart|ćwierć|çeyrek|thirds?|tiers|terci[oa]s?|terz[oi]|terços?|'
    r"drittel|derde)(?:[\s-]+(?:(?:of|van|de|di)\s+(?:an?\s+)?|d['’])?)(?=\p{L})",
    unicode: true,
    caseSensitive: false,
  );
  static final _quarter = RegExp('^(qu|cu|vi|kw|ćw|çe)', caseSensitive: false);

  /// "1 cup and a half", "1 and a half cups", "1 buçuk su bardağı".
  static final _andHalf = RegExp(
    r'^(\d+)((?:\s+\p{L}[\p{L}.]*){0,3}?)(?:\s+(?:and|und|en|et|y|e|i|ve|&)\s+'
    r"(?:(?:an?|une?|eine?n?|een|una|uma?)\s+|un['’]\s*)?|\s+(?=buçuk))"
    r'(half|halve|halb\p{L}{0,2}|demie?|medi[oa]|mezz[oa]|mei[oa]|pół|buçuk|'
    r'0\.\d+)(?![\p{L}\d])',
    unicode: true,
    caseSensitive: false,
  );
  static final _dozen = RegExp(
    r'^(?:(\d+(?:\.\d+)?)\s+)?(?:an?\s+)?(?:dozen|dutzend|dozijn|docenas?|douzaines?|'
    r"dozzin[ae]|tuzin\p{L}*|dúzias?|düzine)(?:\s+(?:of|de|di)(?!\p{L})|\s+d['’])?\s+",
    unicode: true,
    caseSensitive: false,
  );
  static final _pair = RegExp(
    r'^(?:(\d+(?:\.\d+)?)\s+)?(?:couple|pairs?|paires?|par|pares|paio|paia)(?!\p{L})'
    r"(?:\s+(?:of|de|di)(?!\p{L})|\s+d['’])?\s*(?=\p{L})",
    unicode: true,
    caseSensitive: false,
  );
  static final _decimalComma = RegExp(r'(\d),(\d)');
  static final _range = RegExp(
    r'(\d+(?:\.\d+)?)\s*(?:[-–—~〜]|\s(?:to|or|bis|oder|à|ou|a|o|tot|of|do|lub|até|ila|veya)\s)\s*(\d+(?:\.\d+)?)',
  );

  /// "1 cup plus 2 tbsp", "1 lb 2 oz".
  static final _plus = RegExp(
    r'^(\d+(?:\.\d+)?)\s*(\p{L}[\p{L}. ]*?)\s*'
    r'(?:\+|(?<= )(?:plus|and|und|en|et|y|e|i|ve|più|mais|más)(?= )|(?<=lbs?) )'
    r'\s*(\d+(?:\.\d+)?)\s*(\p{L}.*)$',
    unicode: true,
    caseSensitive: false,
  );
  static final _times = RegExp(r'(\d+(?:\.\d+)?)\s*[x×*]\s*(\d+(?:\.\d+)?)');

  /// "1 colher (sopa)", which is how Brazil writes a tablespoon.
  static final _spoonInBrackets = RegExp(r'\((sopa|chá|café|sobremesa)\)');

  /// "30% cream", "a 5 cm piece", "at 180 °C": not how much of it there is.
  static final _notAnAmount = RegExp(
    r'\d+(?:\.\d+)?\s*-?\s*(?:%|°|º|cm\b|mm\b|inch|")',
  );
  static final _countedInSigns = RegExp(
    r'(半|[一二兩两三四五六七八九十])(?=\s*[個个顆颗條条根片枚本瓣匙杯大小茶湯塊块斤粒把束包袋盒瓶罐株玉隻支朵尾])',
  );
  static const _signs = {
    '半': 0.5, '一': 1.0, '二': 2.0, '兩': 2.0, '两': 2.0, '三': 3.0, //
    '四': 4.0, '五': 5.0, '六': 6.0, '七': 7.0, '八': 8.0, '九': 9.0, '十': 10.0,
  };
  static const _vulgars = {
    '½': 1 / 2, '⅓': 1 / 3, '⅔': 2 / 3, '¼': 1 / 4, '¾': 3 / 4, //
    '⅛': 1 / 8, '⅜': 3 / 8, '⅝': 5 / 8, '⅞': 7 / 8, '⅙': 1 / 6, '⅚': 5 / 6,
    '⅕': 1 / 5, '⅖': 2 / 5, '⅗': 3 / 5, '⅘': 4 / 5,
  };

  /// "An onion" and "three eggs". Not "un" in Turkish, which is flour.
  static final _numberWords = {
    for (final MapEntry(key: language, value: words) in const {
      'en': 'a,an,one|two|three|four|five|six|seven|eight|nine|ten|twelve',
      'de':
          'ein,eine,einen,einer|zwei|drei|vier|fünf|sechs|sieben|acht|neun|'
          'zehn|zwölf|anderthalb,eineinhalb',
      'es': 'un,una,uno|dos|tres|cuatro|cinco|seis|siete|ocho|nueve|diez|doce',
      'fr': 'un,une|deux|trois|quatre|cinq|six|sept|huit|neuf|dix|douze',
      'it':
          "un,una,un',uno|due|tre|quattro|cinque|sei|sette|otto|nove|dieci|"
          'dodici',
      'nl':
          'een|twee|drie|vier|vijf|zes|zeven|acht|negen|tien|twaalf|'
          'anderhalve,anderhalf',
      'pl':
          'jeden,jedna,jedno|dwa,dwie|trzy|cztery|pięć|sześć|siedem|osiem|'
          'dziewięć|dziesięć|dwanaście|półtorej,półtora',
      'pt': 'um,uma|dois,duas|três|quatro|cinco|seis|sete|oito|nove|dez|doze',
      'tr': 'bir|iki|üç|dört|beş|altı|yedi|sekiz|dokuz|on',
    }.entries)
      language: {
        for (final (i, names) in words.split('|').indexed)
          for (final name in names.split(','))
            BasicFoods.fold(name): _wordValues[i],
      },
  };
  static const _wordValues = [
    1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 12.0, 1.5, //
  ];

  // Amounts

  static final _number = RegExp(r'\d+(?:\.\d+)?');

  /// The amounts in [part] and the words that are left.
  static (List<_Found>, String) _amountsIn(
    String part,
    String language, {
    bool inBrackets = false,
  }) {
    final numbers = [
      for (final m in _number.allMatches(part))
        // Not the 12 in "B12".
        if (m.start == 0 || !_partOfName.hasMatch(part.substring(0, m.start)))
          m,
    ];
    final between = <String>[];
    var at = 0;
    for (final m in numbers) {
      between.add(BasicFoods.fold(part.substring(at, m.start)));
      at = m.end;
    }
    between.add(BasicFoods.fold(part.substring(at)));

    final found = <_Found>[];
    for (var i = 0; i < numbers.length; i++) {
      final value = double.parse(numbers[i][0]!);
      final before = between[i];
      final after = between[i + 1];
      // 大さじ1, and 大さじ1杯.
      final spoon = _spoonsBefore.keys
          .where((s) => before.endsWith(s))
          .firstOrNull;
      if (spoon != null) {
        found.add(
          _Found(value, IngredientMeasure.volume, _spoonsBefore[spoon]!),
        );
        between[i] = before.substring(0, before.length - spoon.length).trim();
        if (after.startsWith('杯')) between[i + 1] = after.substring(1).trim();
        continue;
      }
      final measured = _measureIn(after);
      if (measured != null) {
        final (unit, rest) = measured;
        final (measure, size) = _units[unit]!;
        final previous = found.lastOrNull;
        final isEach =
            _eachBefore.hasMatch(before) ||
            _eachAfter.hasMatch(rest) ||
            unit == 'gramlik' ||
            // "2 400 g tins", and "2枚（1枚250g）".
            previous != null &&
                (before.isEmpty || before == '約') &&
                (previous.measure == IngredientMeasure.none ||
                    inBrackets && previous.value == 1);
        // A coffee spoon in French, and the pot of yoghurt a cake is measured
        // with.
        final one = switch (unit) {
          'cc' when language == 'fr' => 5.0,
          'pot' || 'pots' when language == 'fr' => 125.0,
          _ => size,
        };
        found.add(_Found(value, measure, one, isEach: isEach));
        between[i + 1] = rest;
        // "Po" is each in Polish, and powder in Portuguese.
        if (language == 'pl') between[i] = before.replaceFirst(_po, '');
      } else if (i == 0 && before.isEmpty) {
        found.add(_Found(value, IngredientMeasure.none, 1));
      } else if (value < 25) {
        // "Eggs x2", "juice of 1 lemon".
        found.add(_Found(value, IngredientMeasure.none, 1));
        between[i] = before.replaceFirst(RegExp(r' x$'), '');
      }
    }
    return (found, between.where((b) => b.isNotEmpty).join(' '));
  }

  /// "4 fillets of 150 g each".
  static final _eachBefore = RegExp(
    '^[每各]|${BasicFoods.fold('あたり')}\$|'
    r'(^| )(a|je|jeweils|each|of|po|da|van|de|di|biri|elk|elke|chaque|chacun|'
    r'chacune|kazdy|kazda|kazde|tanesi|cada|cada un[oa])'
    r'( (about|approx|ca|circa|etwa|ungefahr|ongeveer|environ|unos|unas|ok))?$',
  );
  static final _po = RegExp(r'(^| )po( ok)?$');
  static final _eachAfter = RegExp(
    r'^(each|apiece|je|jeweils|pro stuck|per stuk|elk|chacun|chacune|chaque|'
    r'cada|c u|cad|cadaun[oa]|ciascun[oa]|l un[oa]|kazdy|kazda)\b',
  );

  /// The measure [text] begins with and what comes after it. There may be a
  /// word in between: "heaped tbsp", "a cup", "de kilo".
  static (String unit, String rest)? _measureIn(String text) {
    final words = text.split(' ');
    var skipped = 0;
    while (skipped < 3 &&
        skipped < words.length &&
        _beforeUnit.contains(words[skipped])) {
      skipped++;
    }
    for (final skip in {0, skipped}) {
      final from = skip == 0 ? text : words.skip(skip).join(' ');
      final unit = _unitAt(from);
      if (unit == null) continue;
      // "½ de l'oignon" isn't half a litre.
      if (skip > 0 && unit.length < 2) continue;
      // Nor is "de el" a spoon in Spanish.
      if (skip > 0 && unit == 'el' && words[skip - 1].length < 3) continue;
      return (unit, from.substring(unit.length).trim());
    }
    return null;
  }

  static final _partOfName = RegExp(r'[A-Za-z]$(?<!\b[xX])');

  /// The longest unit [text] begins with.
  static String? _unitAt(String text) {
    for (var end = text.length.clamp(0, _longestUnit); end > 0; end--) {
      final unit = text.substring(0, end);
      if (!_units.containsKey(unit)) continue;
      if (_noPacket.hasMatch(text)) continue;
      final closed =
          end == text.length ||
          text[end] == ' ' ||
          !_isSpaced(unit) ||
          !_isSpaced(text[end]);
      if (closed) return unit;
    }
    return null;
  }

  /// Pak choi, and doughnuts in Polish.
  static final _noPacket = RegExp(r'^(pak (choi|choy|soi)|paczk[ai]($| z ))');

  /// A weight says more than a cup, and a cup more than "2".
  static IngredientAmount? _best(List<_Found> found) {
    if (found.isEmpty) return null;
    final tins = found
        .where(
          (f) =>
              f.measure == IngredientMeasure.tin ||
              f.measure == IngredientMeasure.packet,
        )
        .firstOrNull;
    final counted = found
        .where(
          (f) =>
              f.measure.index > IngredientMeasure.volume.index && f.value < 25,
        )
        .firstOrNull;
    for (final measure in IngredientMeasure.values) {
      for (final f in found) {
        if (f.measure != measure) continue;
        final each = switch (measure) {
          IngredientMeasure.weight || IngredientMeasure.volume =>
            f.isEach
                ? counted?.value ?? 1
                // "2 tins (400 g)" are 800 g.
                : tins != null && f.size < 100
                ? tins.value
                : 1.0,
          _ => 1.0,
        };
        return IngredientAmount(f.value * each, measure, f.size);
      }
    }
    return null;
  }

  // Names

  static bool _isSpaced(String text) => text.runes.every((r) => r < 0x3040);

  static String _withoutParticles(String text, String language) {
    // Tea in French, and flour in Turkish.
    final name = switch (language) {
      'fr' => 'the',
      'tr' => 'un',
      _ => null,
    };
    bool isParticle(String word) => word != name && _particles.contains(word);

    final words = text.split(' ')
      ..removeWhere((w) => w.isEmpty || RegExp(r'^\d+$').hasMatch(w));
    while (words.length > 1 && isParticle(words.first)) {
      words.removeAt(0);
    }
    while (words.length > 1 && isParticle(words.last)) {
      words.removeLast();
    }
    return words.join(' ');
  }

  /// Chilli paste isn't pasta, whatever it is called.
  static final _paste = RegExp(
    r'^(?!.*(miso|tomato|tahini|sesame) paste).*(^| )paste( |$)|'
    r'(^| )dried .*paste|'
    r'\w(?<!spelt|dinkel|korn|eier|frisch|linsen|erbsen|linzen|erwten|oven|soep|'
    r'tarwe|granen)pasta$|'
    r'^(pasta|pate) (de|di|d) (?!trigo|semola|grano|huevo|farro|espelta|arroz|'
    r'riso|mais|maiz|legumi|legumbres|lenticchie|lentejas)|'
    r'^past[ay] (chil|curry|harissa|z )',
  );

  /// The food [phrase] is about.
  static String? _keyFor(String phrase, String language) {
    final alias = _aliases[phrase];
    if (alias != null) return alias;
    // But a tuna steak is tuna.
    if (_justSteak.contains(phrase)) return 'beef-steak';
    if (_other.contains(phrase)) return null;
    if (!_isSpaced(phrase)) return _keyInSigns(phrase, language);

    final headFirst = _headFirst.contains(language);
    final whole = BasicFoods.keyOf(phrase, language);
    if (whole != null) return whole;
    bool says(String name) => ' $phrase '.contains(' $name ');
    // Celeriac is "seler", but "seler naciowy" is celery.
    if (_other.any(
      (name) =>
          says(name) &&
          !_aliases.keys.any((a) => a != name && a.contains(name) && says(a)),
    )) {
      return null;
    }

    // "Lait" is the first milk on the list.
    if (_paste.hasMatch(phrase)) return null;
    if (headFirst && !_changes.contains(phrase)) {
      for (final (title, key) in BasicFoods.titles(language)) {
        if (title.startsWith('$phrase ')) return key;
      }
    }

    // "Yaourt sans sucre" is about the yoghurt.
    final words = phrase.split(' ');
    final without = words.indexWhere(_without.contains);
    if (without > 0) words.removeRange(without, words.length);

    // The food itself comes last in "red onion" and first in "cebolla roja".
    for (var n = words.length; n > 0; n--) {
      final last = words.length - n;
      for (final from in {
        if (headFirst) 0,
        last,
        for (var i = 0; i < last; i++) i,
      }) {
        final name = words.sublist(from, from + n).join(' ');
        final rest = [...words.take(from), ...words.skip(from + n)];
        // Vanilla extract isn't vanilla, and fish sauce isn't fish.
        if (rest.any(_changes.contains)) continue;
        // And "saft" is orange juice only when nothing else is said.
        if (rest.isNotEmpty && _juice.contains(name)) continue;
        final key =
            _aliases[name] ??
            BasicFoods.keyOf(name, language) ??
            // "Volkoren pasta" for "volkorenpasta".
            (_compounds.contains(language) && n > 1
                ? BasicFoods.keyOf(name.replaceAll(' ', ''), language)
                : null) ??
            (headFirst && n == 1 ? _byFirstWord(name, language) : null);
        if (key == 'gouda') {
          // Any cheese is Gouda, until its own name is there as well.
          for (final word in rest) {
            final own = _aliases[word] ?? BasicFoods.keyOf(word, language);
            if (own != null) return own;
          }
        }
        if (key != null) return _unlessOther(key, rest, language);
      }
    }

    // "Dinkelmehl" for "Mehl".
    if (!_compounds.contains(language) || words.any(_changes.contains)) {
      return null;
    }
    for (final word in words.reversed) {
      (String, String)? longest;
      for (final entry in BasicFoods.titles(language)) {
        final title = entry.$1;
        if (title.length >= 4 &&
            !title.contains(' ') &&
            word.endsWith(title) &&
            title.length > (longest?.$1.length ?? 0)) {
          longest = entry;
        }
      }
      if (longest != null) {
        final (title, key) = longest;
        final before = word.substring(0, word.length - title.length);
        // "Fetakaas" is feta.
        final own = key == 'gouda' ? BasicFoods.keyOf(before, language) : null;
        if (own != null) return own;
        return _changes.contains(before)
            ? null
            : _unlessOther(_aliases[title] ?? key, [before], language);
      }
    }
    return null;
  }

  /// "Filetes de salmón" for "Salmón a la plancha".
  static String? _byFirstWord(String word, String language) {
    for (final (title, key) in BasicFoods.titles(language)) {
      if (title.startsWith('$word ') &&
          const {
            'aubergine', 'beetroot', 'celery', 'cod', 'couscous', 'dates', //
            'gnocchi', 'mackerel', 'peanuts', 'quinoa', 'salmon',
            'sardines', 'sweetcorn', 'tuna',
          }.contains(key)) {
        return key;
      }
    }
    return null;
  }

  /// Flour is wheat flour and milk is cow's milk, unless the line names
  /// another food as well: almond flour, "Reismehl", garlic bread.
  static String? _unlessOther(String key, List<String> rest, String language) =>
      const {
            'flour', 'whole-milk', 'butter', 'rice', 'white-bread', //
            'wholemeal-bread',
          }.contains(key) &&
          rest.any((w) => _isFood(w, language))
      ? null
      : key;

  static bool _isFood(String word, String language) =>
      BasicFoods.keyOf(word, language) != null ||
      (word.length > 3 &&
          BasicFoods.languages.any((l) => BasicFoods.keyOf(word, l) != null));

  /// Japanese and Chinese have no spaces: the longest name in the phrase, the
  /// last one when there are more.
  static String? _keyInSigns(String phrase, String language) {
    if (_other.any((name) => !_isSpaced(name) && phrase.contains(name))) {
      return null;
    }
    (String, String)? longest;
    var longestAt = -1;
    for (final entry in [
      for (final MapEntry(key: name, value: key) in _aliases.entries)
        if (name.length > 1 && !_isSpaced(name)) (name, key),
      ...BasicFoods.titles(language),
    ]) {
      // Squid, octopus and eel are written with "fish" as well.
      if (entry.$1 == '魚' && phrase != '魚') continue;
      final at = phrase.lastIndexOf(entry.$1);
      if (at < 0) continue;
      final length = longest?.$1.length ?? 0;
      if (entry.$1.length > length ||
          (entry.$1.length == length && at > longestAt)) {
        longest = entry;
        longestAt = at;
      }
    }
    return longest?.$2;
  }

  static const _headFirst = {'es', 'fr', 'it', 'pt', 'pl'};
  static const _compounds = {'de', 'nl'};

  static final _brackets = RegExp(r'\([^)]*\)|（[^）]*）|\[[^\]]*\]');
  static final _separator = RegExp(r'[,;:、，；：…]|\s[-–—+]\s|\s/\s');
}

class _Found {
  const _Found(this.value, this.measure, this.size, {this.isEach = false});

  final double value;
  final IngredientMeasure measure;
  final double size;

  /// Whether every one weighs this: "4 fillets of 150 g".
  final bool isEach;
}

Set<String> _set(String words) => {
  for (final w in words.split(',')) BasicFoods.fold(w),
};

final _headings = _set(
  'ingredients,zutaten,ingredientes,ingrédients,ingredienti,材料,食材,'
  'ingrediënten,składniki,malzemeler',
);

/// The little words around a name.
final _particles = _set(
  'of,a,an,the,some,about,approx,ca,circa,von,vom,der,die,das,ein,eine,einen,'
  'etwas,de,du,des,d,la,le,les,l,el,los,las,un,una,unos,unas,del,di,dell,'
  'della,delle,dei,degli,il,lo,gli,do,da,dos,das,um,uma,o,os,as,een,het,'
  'wat,z,ze,ok,yaklaşık,x',
);

/// What says how a food is, and not which one.
final _describing = _set(
  'boneless,skinless,skin on,bone in,large,medium,small,ripe,raw,peeled,'
  'fresh,firm,frozen,cooked,lean,organic,'
  'große,großer,großes,kleine,kleiner,kleines,mittelgroße,reife,reifer,'
  'frische,frischer,frisches,'
  'grote,kleine,rijpe,verse,grands,grandes,gros,grosses,petits,petites,'
  'grandes,pequeños,pequeñas,maduros,maduras,frescos,frescas,'
  'grandi,piccoli,piccole,maturi,mature,freschi,fresche,'
  'duże,małe,dojrzałe,świeże,maduros,büyük,küçük,olgun,taze',
);

/// What may stand between a number and its measure: "2 heaped tbsp".
final _beforeUnit = _set(
  'heaped,heaping,level,rounded,scant,generous,good,big,small,large,medium,'
  'full,of,a,an,'
  'gehäuft,gehäufte,gehäufter,geh,gestrichen,gestrichene,gestrichener,gestr,'
  'große,großer,großes,kleine,kleiner,kleines,guter,voller,volle,volles,'
  'afgestreken,opgehoopte,flinke,grote,ruime,een,van,'
  'bonne,bonnes,belle,belles,gros,grosse,grosses,petit,petits,petite,'
  'petites,grand,grands,grande,grandes,rase,rases,bombée,bombées,'
  'buen,buena,gran,generosa,colmada,colmadas,rasa,rasas,pequeño,pequeños,'
  'pequeña,pequeñas,'
  'abbondante,abbondanti,colmo,colmi,raso,rasi,piccolo,piccola,piccoli,'
  'piccole,'
  'czubata,czubate,czubatych,płaska,płaskie,płaskich,kopiasta,kopiaste,'
  'duża,duże,dużych,duży,mała,małe,małych,mały,pełna,'
  'boa,cheia,cheias,pequeno,pequena,pequenas,'
  'silme,tepeleme,dolu,büyük,küçük,d,de,di',
);

/// Words that make another food of the one next to them.
final _changes = _set(
  'extract,essence,zest,tartar,seasoning,sauce,syrup,soup,vinegar,juice,'
  'powder,starch,beans,seeds,paper,paste,ale,cake,pie,cocoa,chestnuts,wings,'
  'evaporated,eyed,curry,fecola,fécule,fécula,almidón,amido,amidon,skrobia,'
  'skrobi,polvilho,nişastası,'
  'extrakt,aroma,abrieb,schale,soße,sirup,suppe,essig,saft,pulver,stärke,'
  'extracto,esencia,ralladura,cáscara,salsa,sirope,sopa,vinagre,zumo,jugo,'
  'polvo,semillas,'
  'extrait,arôme,zeste,zestes,sirop,soupe,vinaigre,jus,poudre,graines,'
  'estratto,essenza,scorza,sciroppo,zuppa,aceto,succo,polvere,semi,'
  'aroom,rasp,saus,siroop,soep,azijn,sap,poeder,zaad,zaadjes,'
  'ekstrakt,ekstraktu,skórka,skórki,sos,sosu,syrop,syropu,zupa,zupy,ocet,'
  'octu,sok,soku,proszek,proszku,nasiona,nasion,'
  'extrato,essência,raspas,molho,xarope,suco,pó,sementes,'
  'özütü,özü,kabuğu,sosu,şurubu,çorbası,sirkesi,suyu,tozu,tohumu',
);

/// Foods the list doesn't have, with a name that looks like one it has.
final _other = _set(
  'whole chicken,ganzes hähnchen,hele kip,poulet entier,pollo entero,'
  'pollo intero,frango inteiro,cały kurczak,bütün tavuk,'
  'vanilla,vanille,vainilla,vaniglia,wanilia,wanilii,baunilha,vanilya,'
  'cocoa butter,kakaobutter,manteca de cacao,beurre de cacao,'
  'burro di cacao,cacaoboter,manteiga de cacau,'
  'masala paste,tikka paste,korma paste,kassler,kasseler,haricots blancs,'
  'almond butter,cashew butter,nut butter,mandelmus,amandelpasta,'
  'banana bread,bananenbrot,bananenbrood,pan di spagna,'
  'lamb mince,minced lamb,ground lamb,lammhackfleisch,lamsgehakt,'
  'leche evaporada,latte evaporato,lait concentré,lait évaporé,'
  'kondensmilch,koffiemelk,leite evaporado,'
  'tomates secos,tomate seco,tomate secos,'
  'pâte brisée,pâte sablée,pâte à pizza,pâte à tarte,'
  'pasta brisa,pasta brisée,pasta frolla,pasta per pizza,'
  'pasta filo,pasta fillo,'
  'currypasta,pasta de curry,pasta di curry,'
  'pâte de curry,crème de cassis,'
  'kwaśna śmietana,'
  'queijo minas,queijo branco,queijo fresco,queso fresco,queso blanco,'
  // Parsley root, which Polish calls parsley.
  'pietruszka,korzeń pietruszki,'
  'cornmeal,maismehl,maïsmeel,harina de maíz,farine de maïs,'
  'farina di mais,mąka kukurydziana,mąki kukurydzianej,mısır unu,'
  'farinha de mandioca,kuru domates,kuru fasulye,biber salçası,nar ekşisi,'
  'cream of mushroom soup,cream of chicken soup,creme de cebola,'
  'pasta brisé,'
  // Pickled, with a lot of salt.
  'gherkin,gherkins,gewürzgurke,gewürzgurken,essiggurken,augurk,augurken,'
  'cornichon,cornichons,cetriolini,pepinillos,ogórek kiszony,'
  'ogórki kiszone,ogórków kiszonych,ogórki konserwowe,'
  '沙茶醬,甜麵醬,虱目魚,酸黃瓜,'
  // A sauce without a name, which looks like Turkish "sosis".
  'sos,sosu,'
  'pesce spada,pez espada,tintenfisch,tintenfische,fish cake,fish cakes,'
  'カレールー,カレールウ,スープの素,糯米粉,在來米粉,辣椒醬,'
  '甘酒,酒粕,ごまドレッシング,ごまだれ,油豆腐,豆腐皮,豆腐乳,臭豆腐,凍豆腐,豆乾,豆干',
);

/// How a word for "dried" begins.
final _dried = _set(
  'dried,sun dried,getrocknet,gedroogd,zongedroogd,seche,deshidratad,secch,'
  'essiccat,suszon,desidratad,干し,乾燥',
);

final _juice = _set('juice,saft,zumo,jugo,jus,succo,sap,suco,sok,soku,suyu');

final _without = _set('without,ohne,sin,sans,senza,zonder,bez,sem');

/// Words of food that was cooked before it was weighed.
final _cooked = _set(
  'cooked,precooked,pre cooked,boiled,leftover,tin,tins,tinned,can,cans,'
  'canned,jar,jars,drained,'
  'gekocht,gekochte,gekochter,gekochtes,gekochten,vorgekocht,vorgekochte,'
  'vorgekochter,vorgekochten,gegarte,gegarter,konserve,'
  'hervido,hervida,hervidos,hervidas,en conserva,em conserva,'
  'en conserve,précuit,précuits,précuite,précuites,'
  'lesso,lessa,lesse,lessato,lessata,lessati,lessate,bollito,bolliti,'
  'precotto,precotta,precotti,precotte,voorgekookt,voorgekookte,'
  'gotowanego,gotowanej,gotowanych,ugotowanego,ugotowanej,ugotowanych,'
  'konserwowa,konserwowej,słoik,słoika,pré cozido,pré cozida,'
  'gegart,abgetropft,dose,dosen,cocido,cocida,cocidos,cocidas,bote,escurrido,escurridos,escurridas,'
  'cuit,cuite,cuits,cuites,égoutté,égouttés,égouttées,cotto,cotta,cotti,'
  'cotte,lessi,scolati,scatola,gekookt,gekookte,blik,uitgelekt,gotowany,'
  'gotowana,gotowane,ugotowany,ugotowana,ugotowane,odsączonej,odsączona,'
  'puszki,cozido,cozida,cozidos,cozidas,lata,escorrido,haşlanmış,pişmiş,'
  'süzülmüş,boîte,boîtes,scatole,latas,puszka,blikje,blikken,ゆで,茹で,炊いた,水煮,缶,熟,煮熟,罐頭,'
  'ご飯,ごはん,米飯,白飯',
);

const _toTaste = {
  'salt', 'black-pepper', 'spices', 'dried-herbs', 'fresh-herbs', //
  'vanilla-extract',
};

/// Names that mean something else in a recipe, or that the list of foods only
/// has with another word.
final _aliases = {
  for (final MapEntry(key: key, value: names) in const {
    'flour':
        'flour,mehl,harina,farine,farina,farinha,bloem,meel,mąka,mąki,un,'
        '小麦粉,麵粉,強力粉,中力粉,'
        'bread flour',
    'black-pepper':
        'pepper,ground pepper,black pepper,ground black pepper,'
        'freshly ground pepper,freshly ground black pepper,peppercorns,'
        'black peppercorns,pfefferkörner,peperkorrels',
    'onion':
        'shallot,shallots,schalotte,schalotten,échalote,échalotes,chalota,'
        'chalotas,scalogno,scalogni,sjalot,sjalotten,sjalotje,sjalotjes,'
        'szalotka,szalotki,szalotek,echalota,echalotas,arpacık soğan,'
        'エシャロット,紅蔥頭',
    'lemon':
        'lime,limes,limette,limetten,lima,limas,citron vert,citrons verts,'
        'limoen,limoenen,limonka,limonki,misket limonu,ライム,萊姆',
    'bread-roll': 'pão francês,pães franceses',
    'breadcrumbs': 'bread crumbs,panko',
    'coconut-milk':
        'mleko kokosowe,mleka kokosowego,mleczka kokosowego,kokosnussmilch',
    'vinegar': 'octu',
    'red-wine': 'czerwonego wina,wina czerwonego',
    'white-wine': 'białego wina,wina białego',
    'celery': 'apio,ramas de apio',
    'salt':
        'salt and pepper,salt and black pepper,salt and ground black pepper,'
        'salt and freshly ground pepper,salt and freshly ground black pepper',
    'garlic':
        'knoblauchzehe,knoblauchzehen,knoflookteen,knoflooktenen,'
        'knoflookteentje,knoflookteentjes,蒜頭,蒜,蒜末',
    'tomato':
        'tomatoes,tomaten,tomates,pomodori,pomidory,pomidorów,domates,'
        'cherry tomatoes,tomates cherry,tomates cerises,pomodorini,'
        'cherrytomaten,cherrytomaatjes,kerstomaten,kerstomaatjes,'
        'snoeptomaatjes,kirschtomaten,pomidorki,pomidorków,'
        'cocktailtomaten',
    'sunflower-oil':
        'oil,öl,aceite,huile,olio,olie,olej,óleo,oleju,sıvı yağ,油,サラダ油,'
        'sesame oil,sesamöl,sesamolie,susam yağı,ごま油,芝麻油,香油,麻油',
    'minced-beef':
        'viande hachée,steak haché,macinato,carne macinata,carne picada,'
        'carne molida,carne moída,mięso mielone,mięsa mielonego,kıyma,'
        'hackfleisch,gemischtes hackfleisch,half om half gehakt,ひき肉,'
        '合いびき肉,合挽き肉',
    'olive-oil': 'azeite,oliwa,oliwy,oliwy z oliwek',
    'boiled-egg': 'œufs',
    'yoghurt':
        'yoghurt,yaourt,yogur,yogurt,iogurte,jogurt,jogurtu,'
        'ヨーグルト,優格',
    'potatoes': 'pommes de terre,pomme de terre',
    'bell-pepper':
        'red pepper,red peppers,green pepper,green peppers,yellow pepper,'
        'yellow peppers,orange pepper,orange peppers,'
        'paprikaschote,paprikaschoten,yeşil biber,kırmızı biber,biber,'
        'sivri biber',
    'spices':
        'papryka wędzona,papryki wędzonej,papryki słodkiej,papryki ostrej,'
        'pimentón,garlic powder,onion powder,knoblauchpulver,zwiebelpulver,'
        'knoflookpoeder,uienpoeder,pepper flakes,red pepper flakes,'
        'chilli flakes,chili flakes,chiliflocken,chilivlokken,'
        'słodkiej papryki,ostrej papryki,'
        'noix de muscade,noix muscade,muskat,cumin seeds,coriander seeds,'
        'fennel seeds,mustard seeds,caraway seeds,'
        // A pod, or a spoon of the ground pods.
        'vanilla pod,vanilla bean,vanille,vanilleschote,vanillestokje,'
        'vainilla,vaina de vainilla,vaniglia,bacca di vaniglia,wanilia,'
        'laska wanilii,baunilha,fava de baunilha,バニラビーンズ,香草莢,'
        'vanillina,bustina di vanillina',
    'vanilla-extract': 'vanilla',
    'dried-herbs':
        'laurowe,laurowy,laurowych,bay leaves,lorbeerblätter,laurier,laurierblaadjes,laurierblaadje,'
        'listki laurowe,listków laurowych',
    'fresh-herbs':
        'sage,sage leaves,salbei,salbeiblätter,sauge,salvia,salie,szałwia,'
        'szałwii,basilikumblätter,basilikumblättchen,セージ,鼠尾草',
    'spirits': 'ラム酒',
    'black-beans': 'feijão',
    'tofu': 'tofu',
    'fruit-yoghurt': 'vanilla yoghurt,vanilla yogurt',
    'cocoa-powder': 'kakao,cacao,cacau,cocoa',
    'dark-chocolate':
        'chocolate chips,chocolate chunks,schokotropfen,schokodrops,'
        'pépites de chocolat,pepitas de chocolate,chispas de chocolate,'
        'gocce di cioccolato,gotas de chocolate,chocoladedruppels,'
        'damla çikolata,gorzka czekolada,gorzkiej czekolady,'
        'chocolate meio amargo,chocolate amargo',
    'pumpkin':
        'bal kabağı,balkabağı,squash,butternut,butternut squash,butternut kürbis',
    'rice': 'もち米,糯米',
    'butter':
        'beurre fondu,beurre mou,beurre pommade,beurre demi sel,beurre salé',
    'goats-cheese': 'goat cheese,goats cheese,ziegenfrischkäse,geitenkaas',
    'parmesan':
        'pecorino,pecorino romano,grana padano,pecorino cheese,parmezaan,'
        'parmezaanse kaas',
    'mozzarella': 'mussarela,muçarela',
    'feta': 'schafskäse,schafkäse',
    'cream-cheese': 'fromage frais',
    'salmon':
        'zalmfilet,zalmfilets,lachsfilet,lachsfilets,lomo de salmón,'
        'lomos de salmón',
    'oats': 'aveia',
    'peas': 'groszek,groszku',
    'twarog': 'twaróg,twarogu',
    'lasagne':
        'lasagne,lasagna,lasagnes,lasaña,lasanha,lazania,lazanii,lazanya',
    // Fish without a name is white more often than it is salmon.
    'cod':
        'fish,white fish,fish fillet,fish fillets,fisch,fischfilet,'
        'fischfilets,weißfisch,vis,visfilet,visfilets,witvis,witvisfilet,'
        'poisson,poisson blanc,pescado,pescado blanco,pesce,pesce bianco,'
        'peixe,peixe branco,ryba,ryby,biała ryba,białej ryby,balık,'
        'beyaz balık,魚,魚片,白肉魚,bacalhau',
    'sardines':
        'sardines,sardine,sardinas,sardinha,sardinhas,sardinen,ölsardinen,sardynki,sardynek,sardalya,いわし缶,'
        'オイルサーディン,沙丁魚,沙丁魚罐頭',
    'carrots': 'bospeen,bospenen,winterpeen',
    'beef-steak':
        'beef,stewing beef,braising steak,beef chuck,sirloin steak,'
        'sirloin steaks,ribeye steak,ribeye steaks,rib eye steaks,rump steak,'
        'rump steaks,flank steak,skirt steak,rumpsteak,rumpsteaks,hüftsteak,'
        'hüftsteaks,rindersteaks,biefstukken,entrecôte,entrecôtes,entrecot,'
        'rindfleisch,rindergulasch,'
        'gulaschfleisch,rundvlees,runderlappen,sucadelappen,bœuf,ternera,'
        'manzo,wołowina,wołowiny,carne bovina,dana eti,kuşbaşı et,牛肉,'
        '牛こま切れ肉',
    'stock':
        'stock cube,stock cubes,bouillon cube,bouillonblokje,'
        'bouillonblokjes,brühwürfel,broth,chicken broth,beef broth,'
        'vegetable broth,bone broth,caldo de carne,bouillon de bœuf,'
        'runderbouillon,rinderbrühe,fleischbrühe,brodo di pollo,'
        'bulionu,rosołu,et suyu,tavuk suyu',
    'soy-sauce': 'sojasauce,sos sojowy,sosu sojowego,soya sosu',
    'tomato-sauce':
        'tomatensauce,tomato sauce,sos pomidorowy,sosu pomidorowego,'
        'domates sosu',
    'condensed-milk':
        'lait concentré sucré,latte condensato,sweetened condensed milk',
    'cabbage': 'cabbage,chou,chou blanc,lahana',
    'pork-chop': '豚ロース,豚こま切れ肉',
    'chicken-thigh':
        'chicken leg,chicken legs,chicken drumstick,chicken drumsticks,'
        'hähnchenkeule,hähnchenkeulen,hühnerkeule,hühnerkeulen,'
        'hühnerschenkel,hähnchenunterschenkel,hähnchenunterkeulen,'
        'kipdijfilet,kipdijfilets,kippenbout,kippenbouten,kippenpoot,'
        'kippenpoten,kipdrumstick,kipdrumsticks,drumsticks,'
        'pilon de poulet,pilons de poulet,hauts de cuisse de poulet,'
        'contramuslo de pollo,contramuslos de pollo,jamoncitos de pollo,'
        'fusi di pollo,fuselli di pollo,pałki z kurczaka,pałek z kurczaka,'
        'podudzia z kurczaka,coxas de frango,tavuk baget,tavuk bageti,雞腿',
    'leek': 'poireau,poireaux',
    'cashews': 'cashew nuts',
    'sugar':
        'sucre vanillé,cassonade,panela,vanilla sugar,'
        // A Turkish packet of vanilla is vanilla sugar.
        'vanilya,paket vanilya,バニラシュガー,香草糖',
    'cornflour':
        'cornstarch,corn starch,fécule de maïs,fécula de maíz,almidón de maíz,maïszetmeel,'
        'skrobia kukurydziana,skrobi kukurydzianej,'
        // Potato starch has as much energy.
        'potato starch,kartoffelstärke,aardappelzetmeel,'
        'fécule de pomme de terre,fecola di patate,fécula de patata,'
        'mąka ziemniaczana,mąki ziemniaczanej,片栗粉,玉米粉',
    // Ground almonds, whatever the packet calls them.
    'almonds':
        'almond flour,almond meal,mandelmehl,amandelmeel,harina de almendra,'
        "harina de almendras,farine d'amande,farine d'amandes,"
        "poudre d'amande,poudre d'amandes,farina di mandorle,"
        'mąka migdałowa,mąki migdałowej,farinha de amêndoas,badem unu,'
        'アーモンドプードル,アーモンドパウダー,杏仁粉',
    'tuna': 'tonijn,thunfisch,thon,atún,tonno,tuńczyk,tuńczyka,ton balığı,鮪魚',
    'kidney-beans': 'bruine bonen',
    'chicken-breast':
        'hähnchenbrustfilet,hähnchenbrustfilets,hühnerbrust,hühnerbrustfilet,'
        'hühnerbrüste,hähnchenbrüste,filet z kurczaka,filety z kurczaka,'
        'filetów z kurczaka',
    'lettuce':
        'salatblatt,salatblätter,slablad,slabladeren,slablaadje,slablaadjes,'
        'rocket,arugula,rucola,rúcula,roquette,rukola,roka',
    'tortilla-wrap': 'tortilla,tortillas,tortillawraps,wraps',
    'ice-cream': 'ice cream,vanilla ice cream',
    'yeast':
        'levure fraîche,levure de boulanger,levure boulangère,'
        'levure fraîche de boulanger',
    'smoked-salmon': 'wędzony łosoś,wędzonego łososia,łososia wędzonego',
    'tomato-puree':
        'tomate concentrado,tomate concentrada,pasta de tomate,tomatenpaste,'
        'tomatenpasta',
    'tahini': 'tahini paste,pasta tahini,pasty tahini,tahinpaste,tahinpasta',
    'whole-milk': 'full fat milk',
    'semi-skimmed-milk':
        'low fat milk,lowfat milk,teilentrahmte milch,leite meio gordo,'
        'az yağlı süt',
    'skimmed-milk':
        'skim milk,fat free milk,nonfat milk,non fat milk,entrahmte milch,'
        'latte magro,leite magro,mleko chude,mleka chudego',
    'egg-white': 'yumurta akı,yumurtanın akı,yumurta akları',
    'spring-onions': 'bosuitje,bosuitjes',
    'baking-powder': 'levure,levadura en polvo,lievito in polvere',
    'sour-cream': 'śmietana,śmietany,smetana,schmand',
    'pasta':
        'makaron,makaronu,macarrão,massa para lasanha,massa de lasanha,'
        'lasagne sheets,lasagna sheets,lasagna noodles,'
        'lasagneplatten,lasagneblätter,lasagnebladen,feuilles de lasagne,'
        'per lasagne,placas de lasaña,sfoglie per lasagne,sfoglie di lasagne',
    'bacon': 'pancetta,lardons,speck,spekjes,spekreepjes,boczek,boczku',
    'whipping-cream':
        'cream,sahne,crème,crème liquide,panna,nata,room,krema,'
        'double cream,śmietanka,śmietanki,śmietanka kremówka',
    'lemon-juice':
        'juice of lemon,juice of lemons,saft zitrone,saft von zitrone,'
        'saft einer zitrone,'
        "zumo de limón,jugo de limón,jus d'citron,succo di limone,"
        'sap van citroen,suco de limão,sok z cytryny,soku z cytryny',
  }.entries)
    for (final name in names.split(',')) BasicFoods.fold(name): key,
};

// Measures

/// 大さじ1: the measure comes first in Japanese.
final _spoonsBefore = {
  BasicFoods.fold('大さじ'): 15.0,
  BasicFoods.fold('大匙'): 15.0,
  BasicFoods.fold('小さじ'): 5.0,
  BasicFoods.fold('小匙'): 5.0,
  BasicFoods.fold('カップ'): 200.0,
};

final _longestUnit = _units.keys.fold(0, (n, u) => u.length > n ? u.length : n);

final Map<String, (IngredientMeasure, double)> _units = {
  for (final (measure, size, names) in const [
    (
      IngredientMeasure.weight,
      1.0,
      'g,gr,gm,gms,gram,grams,gramm,gramme,grammes,gramo,gramos,grammo,grammi,grama,gramas,gramy,gramów,克,公克,グラム,gramlık',
    ),
    (
      IngredientMeasure.weight,
      1000.0,
      'kg,kgs,kilo,kilos,kilogram,kilograms,kilogramm,kilogramme,kilogrammes,kilogramo,kilogramos,chilo,chili,chilogrammo,quilo,quilos,公斤,キロ',
    ),
    (IngredientMeasure.weight, 0.001, 'mg'),
    (IngredientMeasure.weight, 28.35, 'oz,ounce,ounces'),
    (IngredientMeasure.weight, 453.6, 'lb,lbs,pound,pounds'),
    (IngredientMeasure.weight, 500.0, 'pfund,pond'),
    (IngredientMeasure.weight, 100.0, 'ons,etto,etti'),
    (IngredientMeasure.weight, 10.0, 'dag,dkg'),
    (IngredientMeasure.weight, 600.0, '斤,台斤'),
    (IngredientMeasure.weight, 150.0, '合,米杯'),
    (
      IngredientMeasure.weight,
      30.0,
      'handful,handfuls,handvoll,hand voll,handje,handjes,handvol,poignée,poignées,puñado,puñados,manciata,manciate,garść,garści,punhado,punhados,avuç',
    ),
    (IngredientMeasure.weight, 15.0, 'knob,knobs,klontje,klont'),
    (
      IngredientMeasure.weight,
      500.0,
      'loaf,loaves,laib,laibe,bochenek,bochenki',
    ),
    (
      IngredientMeasure.weight,
      2.0,
      'sprig,sprigs,zweig,zweige,takje,takjes,brin,brins,branche,branches,ramita,ramitas,rametto,rametti,gałązka,gałązki,gałązek,raminho,raminhos,rama,ramas,dal',
    ),
    (
      IngredientMeasure.weight,
      0.5,
      'pinch,pinches,dash,dashes,msp,prise,prisen,messerspitze,snuf,snufje,snufjes,mespunt,mespuntje,pincée,pincées,pizca,pizcas,pizzico,pizzichi,szczypta,szczypty,pitada,pitadas,tutam,つまみ,撮,小撮,少々,少許',
    ),
    (
      IngredientMeasure.volume,
      1.0,
      'ml,mls,millilitre,millilitres,milliliter,milliliters,mililitro,mililitros,millilitri,毫升,ミリリットル,cc',
    ),
    (
      IngredientMeasure.volume,
      10.0,
      'cl,tatlı kaşığı,colher de sobremesa,colheres de sobremesa',
    ),
    (IngredientMeasure.volume, 100.0, 'dl,çay bardağı'),
    (IngredientMeasure.volume, 70.0, 'kahve fincanı'),
    (
      IngredientMeasure.volume,
      0.05,
      'drop,drops,tropfen,druppel,druppels,goutte,gouttes,gota,gotas,goccia,gocce,kropla,krople,kropli,damla,滴',
    ),
    (IngredientMeasure.volume, 473.0, 'pint,pints'),
    (IngredientMeasure.volume, 946.0, 'quart,quarts,qt'),
    (
      IngredientMeasure.volume,
      1000.0,
      'l,liter,liters,litre,litres,litro,litros,litri,litr,litry,litrów,公升,リットル',
    ),
    (IngredientMeasure.volume, 29.6, 'fl oz,fluid ounce,fluid ounces'),
    (
      IngredientMeasure.volume,
      15.0,
      'tbsp,tbsps,tbs,tablespoon,tablespoons,el,essl,esslöffel,eetlepel,eetlepels,c à soupe,c à s,càs,cas,cs,cuillère à soupe,cuillères à soupe,cuillerée à soupe,cuillerées à soupe,cda,cdas,cucharada,cucharadas,cucchiaio,cucchiai,łyżka,łyżki,łyżek,colher de sopa,colheres de sopa,colher sopa,colheres sopa,yemek kaşığı,çorba kaşığı,yk,大さじ,大匙,湯匙,'
          'cuil à soupe,cuill à soupe,c soupe,cucharada sopera,cucharadas soperas,cucchiaio da tavola,cucchiai da tavola,eetl,col de sopa,cols de sopa,col sopa,cols sopa,c de sopa,c sopa,'
          'splash,splashes,schuss,scheut,scheutje,scheutjes,trait,chorrito,chorro,goccio,chlust',
    ),
    (
      IngredientMeasure.volume,
      5.0,
      'tsp,tsps,teaspoon,teaspoons,tl,teel,teelöffel,theelepel,theelepels,c à café,c à c,càc,cac,cuillère à café,cuillères à café,cuillerée à café,cuillerées à café,cdta,cdtas,cdita,cditas,cucharadita,cucharaditas,cucchiaino,cucchiaini,łyżeczka,łyżeczki,łyżeczek,colher de chá,colheres de chá,colher chá,colheres chá,çay kaşığı,çk,小さじ,小匙,茶匙,'
          'cuil à café,cuill à café,c café,c à thé,cuillère à thé,cuillères à thé,cucharadita de té,cucharaditas de té,cucchiaino da tè,cucchiaini da tè,cucchiaino da caffè,cucchiaini da caffè,theel,col de chá,cols de chá,col chá,cols chá,c de chá,c chá',
    ),
    (
      IngredientMeasure.volume,
      2.0,
      'colher de café,colheres de café,col de café,c de café',
    ),
    (
      IngredientMeasure.volume,
      240.0,
      'cup,cups,kop,koppen,kopje,kopjes,tasse,tassen,tasses,taza,tazas,tazza,tazze,xícara,xícaras,xícara de chá,xícaras de chá,xícaras chá,杯',
    ),
    (
      IngredientMeasure.volume,
      250.0,
      'szklanka,szklanki,szklanek,pot,pots,potten',
    ),
    (
      IngredientMeasure.volume,
      200.0,
      'glass,glasses,glas,gläser,glazen,verre,verres,vaso,vasos,bicchiere,bicchieri,copo,copos,su bardağı,bardak,becher,beker,bekers,bekertje,bekertjes,kubek,kubki,kubka,カップ',
    ),
    // A finger less than a glass.
    (IngredientMeasure.volume, 180.0, 'su bardağından bir parmak eksik'),
    (
      IngredientMeasure.piece,
      1.0,
      'piece,pieces,pc,pcs,clove,cloves,slice,slices,stalk,stalks,stück,stücke,stk,st,zehe,zehen,scheibe,scheiben,stange,stangen,stangel,stuk,stuks,teen,tenen,teentje,teentjes,plak,plakken,plakje,plakjes,snee,sneetje,sneetjes,sneden,stengel,stengels,łodyga,łodygi,łodyg,gousse,gousses,tranche,tranches,unidad,unidades,ud,uds,diente,dientes,rebanada,rebanadas,loncha,lonchas,pezzo,pezzi,pz,spicchio,spicchi,fetta,fette,costa,coste,unidade,dente,dentes,fatia,fatias,szt,sztuka,sztuki,sztuk,ząbek,ząbki,ząbków,plaster,plastry,plastrów,kromka,kromki,adet,tane,diş,dilim,tige,tiges,tallo,tallos,talo,talos,gambo,gambi,個,个,コ,本,かけ,かけら,玉,株,顆,颗,條,条,根,瓣,粒,塊,块,隻,支,朵,尾,匹,切れ',
    ),
    (
      IngredientMeasure.leaf,
      1.0,
      'leaf,leaves,sheet,sheets,blatt,blätter,blad,bladeren,blaadje,blaadjes,vel,vellen,feuille,feuilles,hoja,hojas,lámina,láminas,foglia,foglie,sfoglia,sfoglie,liść,liście,liści,listek,listki,listków,płat,płaty,płatów,folha,folhas,yaprak,枚,片,葉',
    ),
    (
      IngredientMeasure.head,
      1.0,
      'head,heads,bulb,bulbs,krop,kroppen,bol,bollen,kopf,knolle,knollen,tête,têtes,cabeza,cabezas,testa,główka,główki,cabeça,cabeças,baş',
    ),
    (
      IngredientMeasure.bunch,
      1.0,
      'bunch,bunches,bund,bosje,bosjes,bos,bouquet,bouquets,botte,bottes,manojo,manojos,mazzo,mazzetto,pęczek,pęczki,pęczka,maço,maços,demet,束,把',
    ),
    (IngredientMeasure.stick, 113.0, 'stick,sticks'),
    (IngredientMeasure.stick, 200.0, 'kostka,kostki,kostek'),
    (
      IngredientMeasure.tin,
      1.0,
      'tin,tins,can,cans,dose,dosen,blik,blikken,blikje,blikjes,boîte,boîtes,lata,latas,bote,botes,scatola,scatole,lattina,barattolo,barattoli,puszka,puszki,puszek,konserve,kutu,jar,jars,bocal,bocaux,tarro,tarros,frasco,frascos,vasetto,vasetti,potje,potjes,słoik,słoika,słoiki,kavanoz,缶,罐',
    ),
    (
      IngredientMeasure.packet,
      1.0,
      'pack,packs,packet,packets,bar,bars,package,packages,pkg,box,boxes,carton,cartons,bag,bags,sachet,sachets,envelope,envelopes,tub,tubs,bottle,bottles,'
          'packung,packungen,pck,päckchen,paket,pakete,beutel,tüte,tüten,tafel,tafeln,flasche,flaschen,'
          'paquet,paquets,brique,briques,briquette,briquettes,barquette,barquettes,plaquette,plaquettes,tablette,tablettes,bouteille,bouteilles,'
          'paquete,paquetes,sobre,sobres,brik,briks,brick,bricks,pastilla,pastillas,caja,cajas,bolsa,bolsas,tarrina,tarrinas,envase,envases,tableta,tabletas,botella,botellas,'
          'confezione,confezioni,pacco,pacchi,pacchetto,pacchetti,bustina,bustine,busta,buste,tavoletta,tavolette,panetto,panetti,bottiglia,bottiglie,'
          'pak,pakken,pakje,pakjes,zak,zakken,zakje,zakjes,doos,doosje,bakje,bakjes,kuipje,kuipjes,reep,repen,fles,flessen,'
          'opakowanie,opakowania,opakowań,op,paczka,paczki,torebka,torebki,saszetka,saszetki,karton,kartony,tabliczka,tabliczki,butelka,butelki,'
          'pacote,pacotes,caixa,caixas,caixinha,caixinhas,tablete,tabletes,envelope,saquinho,sachê,garrafa,garrafas,'
          'poşet,袋,パック,箱,包,盒,瓶',
    ),
  ])
    for (final name in names.split(',')) BasicFoods.fold(name): (measure, size),
};

/// The grams of one, where that isn't the usual portion.
const _pieces = {
  'potatoes': 120.0, 'sweet-potato': 200.0, 'onion': 100.0, 'carrots': 75.0, //
  'bell-pepper': 150.0, 'cucumber': 350.0, 'courgette': 250.0,
  'aubergine': 300.0, 'mushrooms': 15.0, 'broccoli': 400.0,
  'cauliflower': 600.0, 'cabbage': 900.0, 'red-cabbage': 900.0,
  'leek': 180.0, 'celery': 40.0, 'lettuce': 300.0, 'pumpkin': 1000.0,
  'bok-choy': 200.0, 'beetroot': 120.0, 'asparagus': 20.0, 'pineapple': 900.0,
  'melon': 1000.0, 'coconut': 400.0, 'strawberries': 12.0, 'grapes': 5.0,
  'cherries': 8.0, 'dates': 8.0, 'prunes': 8.0, 'dried-apricots': 8.0,
  'olives': 4.0, 'prawns': 10.0, 'almonds': 1.2, 'walnuts': 5.0,
  'lemon-juice': 45.0,
  'fresh-herbs': 1.0,
  'dried-herbs': 0.2,
  'mozzarella': 125.0,
  // One block, one root, one box.
  'tofu': 300.0,
  'celeriac': 500.0,
  'cooking-cream': 200.0,
  // A cube makes half a litre.
  'stock': 500.0,
};

/// Foods with a slice for a portion, when the line doesn't say slice.
const _whole = {'baguette': 250.0, 'brie': 250.0, 'desiccated-coconut': 100.0};

/// The small ones of a kind: ten cherry tomatoes aren't a kilo. And what is
/// smaller in Asia than in Europe.
final _kinds = [
  for (final (key, names, grams) in [
    (
      'tomato',
      'cherry|cerise|kirsch|kiraz|kers|snoep|cocktail|koktajl|pomodorin|cilieg|'
          'datterin|pomidork|ceri|cereja|cereza|ミニ|プチ|小番茄|聖女',
      15.0,
    ),
    (
      'onion',
      'shallot|schalotte|échalote|chalota|scalogn|sjalot|szalot|arpacık|'
          'エシャロット|紅蔥頭',
      25.0,
    ),
    (
      'potatoes',
      'baby|new potato|grenaille|drilling|krieltje|novelle|bolinha',
      40.0,
    ),
    (
      'chicken-thigh-raw',
      'drumstick|unterschenkel|unterkeule|pilon|fusi |fuselli|pałk|pałek|'
          'podudzi|jamoncito|baget',
      70.0,
    ),
    ('spring-onions', '長ねぎ|白ねぎ| ねぎ', 100.0),
    ('bell-pepper', 'ピーマン', 35.0),
    ('aubergine', 'なす', 80.0),
    ('cucumber', 'きゅうり|小黃瓜', 100.0),
    ('pasta-dry', 'lasagn|lasañ|lasanh|lazan', 20.0),
    ('lettuce', ' leaf| leaves|blatt|blätter|blaadje|bladeren', 30.0),
    ('cabbage', ' leaf| leaves|blatt|blätter|blaadje|bladeren', 50.0),
    ('milk-chocolate', '板チョコ', 50.0),
  ])
    (key, RegExp(names.split('|').map(_foldedName).join('|')), grams),
];

/// [name] as [BasicFoods.fold] writes it, with the space in front.
String _foldedName(String name) =>
    '${name.startsWith(' ') ? ' ' : ''}${BasicFoods.fold(name)}';

/// Peppers without a colour, which the list would take for ground pepper.
const _onePepper = {'pepper', 'peppers'};

const _justSteak = {'steak', 'steaks'};

final _leafOf = RegExp(
  ' leaf| leaves|blatt|blätter|blaadje|bladeren|feuille|hoja|foglia|foglie|'
          'liść|liści|folha|yaprak|葉'
      .split('|')
      .map(_foldedName)
      .join('|'),
);

final _vanilla = RegExp(
  'vanil|vaini|vanig|wanil|baunil|バニラ|香草'.split('|').map(_foldedName).join('|'),
);

/// Foods with a slice for a portion, of which "1" is a whole one.
const _boughtWhole = {'wholemeal-bread', 'rye-bread', 'ham', 'watermelon'};

/// Chicken is the breast, but "1 chicken" is a whole one.
final _oneBreast = RegExp(
  'breast|filet|fillet|brust|brüste|schnitzel|borst|pechuga|blanc|escalope|'
          'petto|petti|pierś|piersi|peito|göğs|göğüs|bonfile|むね|胸|ささみ'
      .split('|')
      .map(_foldedName)
      .join('|'),
);

/// Cooked in a jar, and dry in a bag.
const _pulses = {
  'chickpeas', 'lentils', 'kidney-beans', 'black-beans', 'baked-beans', //
};

const _leaves = {
  'lettuce': 30.0, 'cabbage': 50.0, 'red-cabbage': 50.0, 'pasta': 20.0, //
};

const _bunches = {
  'fresh-herbs': 30.0, 'spring-onions': 100.0, 'asparagus': 500.0, //
  'carrots': 500.0, 'spinach': 200.0, 'bok-choy': 250.0,
};

/// Packets that are the same size everywhere. Nobody knows how much pasta or
/// bacon is in one.
const _packets = {
  'yeast': 7.0, 'baking-powder': 15.0, 'sugar': 8.0, 'spices': 2.0, //
  'tea': 200.0, 'stock': 500.0, 'desiccated-coconut': 100.0, 'butter': 250.0,
  'margarine': 250.0,
  'cooking-cream': 200.0, 'whipping-cream': 200.0, 'condensed-milk': 395.0,
  'mozzarella': 125.0, 'tofu': 300.0, 'bean-sprouts': 200.0,
  'dark-chocolate': 100.0, 'milk-chocolate': 100.0,
  'red-wine': 750.0, 'white-wine': 750.0,
};

/// What is left of one tin after draining.
const _tins = {
  'chopped-tomatoes': 400.0, 'tomato': 400.0, 'coconut-milk': 400.0, //
  'chickpeas': 240.0, 'lentils': 240.0, 'kidney-beans': 240.0,
  'black-beans': 240.0, 'baked-beans': 400.0, 'sweetcorn': 285.0,
  'tuna': 110.0, 'tomato-puree': 70.0, 'condensed-milk': 397.0,
  'pineapple': 340.0, 'peach': 480.0, 'sardines': 85.0,
  'cooking-cream': 300.0,
};

/// Grams in a millilitre of what isn't poured, and of what is heavier than
/// water.
const _densities = {
  'flour': 0.53, 'cornflour': 0.55, 'breadcrumbs': 0.45, 'sugar': 0.85, //
  'cocoa-powder': 0.45, 'oats': 0.4, 'salt': 1.2, 'rice-dry': 0.8,
  'brown-rice-dry': 0.8, 'couscous-dry': 0.75, 'bulgur-dry': 0.75,
  'quinoa-dry': 0.75, 'buckwheat-dry': 0.75, 'lentils-dry': 0.8,
  'chickpeas-dry': 0.8, 'pasta-dry': 0.45, 'butter': 0.95, 'margarine': 0.95,
  'honey': 1.4, 'jam': 1.3, 'condensed-milk': 1.3, 'olive-oil': 0.92,
  'sunflower-oil': 0.92, 'peanut-butter': 1.05, 'tahini': 1.05,
  'chocolate-spread': 1.1, 'parmesan': 0.4, 'gouda': 0.45, 'cheddar': 0.45,
  'mozzarella': 0.45, 'emmental': 0.45, 'almonds': 0.55, 'walnuts': 0.45,
  'fresh-herbs': 0.1, 'dried-herbs': 0.15, 'spices': 0.45,
  'black-pepper': 0.45, 'baking-powder': 0.8, 'yeast': 0.6, 'spinach': 0.15,
  'cornflakes': 0.13, 'granola': 0.5, 'muesli': 0.4, 'raisins': 0.65,
  'chia-seeds': 0.7, 'sunflower-seeds': 0.6, 'linseed': 0.65, 'whey': 0.4,
  'miso': 1.2, 'mirin': 1.2, 'maple-syrup': 1.33, 'desiccated-coconut': 0.35,
  'pine-nuts': 0.57, 'sesame-seeds': 0.6, 'blue-cheese': 0.55,
  'black-beans-dry': 0.8,
};

/// Poured, or soft enough to fill the spoon.
const _liquids = {
  'water', 'stock', 'vinegar', 'lemon-juice', 'whole-milk', //
  'semi-skimmed-milk', 'skimmed-milk', 'soy-drink', 'oat-drink',
  'almond-drink', 'buttermilk', 'yoghurt', 'low-fat-yoghurt',
  'greek-yoghurt', 'fruit-yoghurt', 'skyr', 'quark', 'kefir', 'ayran',
  'whipping-cream', 'creme-fraiche', 'sour-cream', 'custard',
  'cottage-cheese', 'cream-cheese', 'mayonnaise', 'ketchup', 'mustard',
  'soy-sauce', 'tomato-sauce', 'chopped-tomatoes', 'tomato-puree', 'pesto',
  'coconut-milk', 'hummus', 'apple-sauce', 'mashed-potato', 'coffee', 'tea',
  'orange-juice', 'apple-juice', 'cola', 'coconut-water', 'beer',
  'red-wine', 'white-wine', 'spirits', 'egg-white', 'egg-yolk',
  'ricotta', 'mascarpone', 'cooking-cream', 'rice-wine', 'vanilla-extract',
};
