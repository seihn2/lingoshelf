import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingoshelf/models/lingo_cards.dart';
import 'package:lingoshelf/models/vocabulary_entry.dart';

void main() {
  test(
      'Lingo cards round-trip Japanese, omit private book locations and deduplicate',
      () {
    const card = VocabularyEntry(
        term: '人気',
        language: 'ja',
        reading: 'ひとけ',
        definition: '人的气息',
        source: 'personal.epub',
        example: '人気のない通り。');
    final bytes = LingoCards.encode([card, card]);
    expect(utf8.decode(bytes), isNot(contains('personal.epub')));
    final copy = LingoCards.decode(bytes).single;
    expect(copy.reading, 'ひとけ');
    expect(copy.language, 'ja');
    expect(LingoCards.front(copy), '＿＿＿のない通り。');
  });
  test('accept LingoSpan exchange and fail closed on malformed files', () {
    final input = utf8.encode(
        '{"format":"lingo-cards","version":1,"entries":[{"term":"語感","reading":"ごかん","definition":"语感","example":"語感を養う。","language":"ja"}]}');
    expect(LingoCards.decode(input).single.term, '語感');
    for (final bad in [
      '{}',
      '[]',
      '{"format":"lingo-cards","version":1,"entries":[{"term":123}]}'
    ]) {
      expect(() => LingoCards.decode(utf8.encode(bad)), throwsFormatException);
    }
  });
}
