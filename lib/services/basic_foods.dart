import 'dart:math' as math;

import '../models/food_item.dart';
import '../models/nutrient_facts.dart';
import 'basic_foods_data.dart';

/// Foods without a label: an apple, boiled rice, a fried egg. Open Food Facts
/// is about packets, so these come with the app, with average values. They are
/// there while somebody types, and without a connection.
class BasicFoods {
  BasicFoods._();

  /// The order of the names in [basicFoodRows].
  static const languages = [
    'en', 'de', 'es', 'fr', 'it', 'ja', 'nl', 'pl', 'pt', 'tr', 'zh', //
  ];

  static const _idPrefix = 'basic-';

  static final _index = <int, List<_Names>>{};

  /// The last search and the rows it found: the list asks again each time it
  /// is drawn.
  static (String, int)? _lastSearch;
  static var _lastRows = const <int>[];

  /// Nobody searches for more than this; a pasted page would take seconds.
  static const _longest = 60;

  /// The foods that match [query], the best first, with their names in
  /// [language].
  ///
  /// The other languages, English first, only answer when [language] has
  /// nothing: "Quark" for somebody with the app in English.
  static List<FoodItem> search(String query, String language, {int limit = 5}) {
    if (query.length > _longest) return const [];
    final text = fold(query);
    if (text.isEmpty) return const [];
    final own = math.max(languages.indexOf(language), 0);
    if (_lastSearch != (text, own)) {
      _lastRows = _rows(_Query(text), own);
      _lastSearch = (text, own);
    }
    return [for (final row in _lastRows.take(limit)) _item(row, own)];
  }

  static List<int> _rows(_Query q, int own) {
    final order = [
      own,
      // One or two letters begin a word in any language.
      if (q.text.length >= _insideFrom || _isIdeographic(q.text))
        for (var l = 0; l < languages.length; l++)
          if (l != own) l,
    ];
    for (final l in order) {
      final found = _find(q, l, inside: l == own || _isIdeographic(q.text));
      if (found.isNotEmpty) return found;
    }
    return const [];
  }

  /// With [inside], [query] may also be in the middle of a word. Not for the
  /// other languages: "Maggi" isn't about formaggio.
  static List<int> _find(_Query query, int language, {required bool inside}) {
    final names = _index[language] ??= [
      for (final (_, _, all) in basicFoodRows) _Names(all.split('|')[language]),
    ];
    final hits = <(int rank, int row)>[];
    for (var row = 0; row < names.length; row++) {
      final rank = names[row].rank(query);
      if (rank == null || (rank == _Names.insideWord && !inside)) continue;
      hits.add((rank, row));
    }
    hits.sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
    return [for (final (_, row) in hits) row];
  }

  static FoodItem _item(int row, int language) {
    final (key, v, names) = basicFoodRows[row];
    return FoodItem(
      id: '$_idPrefix$key',
      name: names.split('|')[language].split(';').first,
      caloriesPer100: v[0],
      proteinPer100: v[1],
      carbsPer100: v[2],
      fatPer100: v[3],
      facts: NutrientFacts(
        fiber: v[4],
        sugar: v[5],
        saturatedFat: v[6],
        salt: v[7],
      ),
      servingSizeGrams: v[8] > 0 ? v[8] : null,
    );
  }

  /// Every food, with its name in [language].
  static List<FoodItem> all(String language) => [
    for (var row = 0; row < basicFoodRows.length; row++)
      _item(row, math.max(languages.indexOf(language), 0)),
  ];

  /// [text] as it is compared: small letters without accents, hiragana for
  /// katakana, and single spaces for everything that isn't a letter or number.
  static String fold(String text) {
    final out = StringBuffer();
    for (final rune in text.toLowerCase().runes) {
      if (rune >= 0x300 && rune <= 0x36f) continue; // a loose accent
      if (rune >= 0x30a1 && rune <= 0x30f6) {
        out.writeCharCode(rune - 0x60);
        continue;
      }
      final char = String.fromCharCode(rune);
      out.write(_plain[char] ?? char);
    }
    return out.toString().replaceAll(_notWord, ' ').trim();
  }

  static final _notWord = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

  static final _plain = {
    for (final MapEntry(key: plain, value: accented) in const {
      'a': 'àáâãäåāăą',
      'ae': 'æ',
      'c': 'çćč',
      'd': 'ďđ',
      'e': 'èéêëēėęě',
      'g': 'ğ',
      'i': 'ìíîïīı',
      'l': 'ł',
      'n': 'ñńň',
      'o': 'òóôõöøō',
      'oe': 'œ',
      'r': 'ř',
      's': 'śşš',
      'ss': 'ß',
      't': 'ť',
      'u': 'ùúûüūů',
      'y': 'ýÿ',
      'z': 'źżž',
    }.entries)
      for (final char in accented.split('')) char: plain,
  };
}

/// From how many letters on a match may also be inside a word: "brot" in
/// Vollkornbrot, but not "ei" in Weizen.
const _insideFrom = 3;

/// Japanese or Chinese, where one sign is a word and nothing separates them.
bool _isIdeographic(String text) => text.runes.any((r) => r >= 0x3040);

/// What somebody typed, taken apart once for all foods.
class _Query {
  _Query(this.text)
    : stem = _stem(text),
      words = [for (final w in text.split(' ')) (w, _stem(w))];

  /// Folded.
  final String text;
  final String stem;
  final List<(String word, String stem)> words;
}

/// What one food is called in one language: the name that is shown, then the
/// words it can also be found with.
class _Names {
  _Names(String names) {
    for (final name in names.split(';')) {
      _titles.add(BasicFoods.fold(name.split(_detail).first));
      _words.addAll(BasicFoods.fold(name).split(' '));
    }
    _shown.addAll(BasicFoods.fold(names.split(';').first).split(' '));
    _titleStems.addAll(_titles.map(_stem));
    _shownStems.addAll(_shown.map(_stem));
    _wordStems.addAll(_words.map(_stem));
  }

  /// What follows is how it was made: "Pasta, cooked".
  static final _detail = RegExp('[,(（]');

  final _titles = <String>[];
  final _shown = <String>{};
  final _words = <String>{};
  final _titleStems = <String>{};
  final _shownStems = <String>{};
  final _wordStems = <String>{};

  /// The [rank] of a food that only has the query in the middle of a word.
  static const insideWord = 7;

  /// How well [query] fits, 0 being the best. Null when it doesn't.
  int? rank(_Query query) {
    final text = query.text;
    if (_titles.first == text) return 0;
    if (_titles.contains(text)) return 1;
    if (_titleStems.contains(query.stem)) return 2;
    if (_titles.first.startsWith('$text ')) return 3;
    if (_titles.first.startsWith(text)) return 4;
    if (query.words.every((w) => _begins(_shown, _shownStems, w))) return 5;
    if (query.words.every((w) => _begins(_words, _wordStems, w))) return 6;
    if (query.words.every(
      (w) =>
          (w.$1.length >= _insideFrom || _isIdeographic(w.$1)) &&
          _words.any((word) => word.contains(w.$1)),
    )) {
      return insideWord;
    }
    return null;
  }

  static bool _begins(
    Set<String> words,
    Set<String> stems,
    (String word, String stem) asked,
  ) => words.any((w) => w.startsWith(asked.$1)) || stems.contains(asked.$2);
}

/// [text] without what a plural changes, so that eggs, Kartoffeln, tomaten,
/// manzanas, mele, banany and elmalar find the one food they are about.
String _stem(String text) => [
  for (final word in text.split(' '))
    if (word.length < 4)
      word
    else
      word
          .replaceAllMapped(_double, (m) => m[1]!)
          .replaceFirst(_turkishPlural, '')
          .replaceFirst(_plural, '')
          .replaceFirst(_lastVowels, ''),
].join(' ');

final _double = RegExp(r'([aeou])\1');
final _turkishPlural = RegExp(r'(?<=...)l[ae]r$');
final _plural = RegExp(r'(?<=..)(ies|es|en|s|x|(?<=[lr])n)$');
final _lastVowels = RegExp(r'(?<=...)[aeiouy]+$');
