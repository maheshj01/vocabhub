// Unit tests for pure model and extension logic.
//
// The full app (`VocabApp`) needs Firebase and Supabase at startup, so it is
// exercised by `integration_test/app_test.dart` rather than here.

import 'package:flutter_test/flutter_test.dart';
import 'package:vocabhub/models/word.dart';
import 'package:vocabhub/utils/extensions.dart';

void main() {
  group('Word JSON', () {
    test('round-trips through toJson/fromJson', () {
      final word = Word(
        '1',
        'ephemeral',
        'lasting for a very short time',
        synonyms: ['fleeting', 'transient'],
        examples: ['fame is ephemeral'],
        mnemonics: ['E-for-ever? no, ephemeral'],
        created_at: DateTime.utc(2024, 1, 2),
      );

      final decoded = Word.fromJson(word.toJson());

      expect(decoded.equals(word), isTrue);
      expect(decoded.id, '1');
      expect(decoded.created_at, DateTime.utc(2024, 1, 2));
    });

    test('fromEditHistoryJson reads word_id and tolerates missing lists', () {
      final word = Word.fromEditHistoryJson({
        'word_id': 'abc',
        'word': 'laconic',
        'meaning': 'using few words',
      });

      expect(word.id, 'abc');
      expect(word.synonyms, isEmpty);
      expect(word.examples, isEmpty);
      expect(word.created_at, isNull);
    });
  });

  group('StringExtension.initals', () {
    test('takes the first letter of each word, upper-cased', () {
      expect('grace hopper'.initals(), 'GH');
    });

    test('ignores extra spaces and blank input', () {
      expect('  ada   lovelace '.initals(), 'AL');
      expect(''.initals(), '');
      expect('   '.initals(), '');
    });
  });

  test('ListContains.containsWord matches on the word text', () {
    final list = [Word('1', 'apt', 'suitable')];
    expect(list.containsWord(Word('2', 'apt', 'different meaning')), isTrue);
    expect(list.containsWord(Word('3', 'inept', 'unskilled')), isFalse);
  });
}
