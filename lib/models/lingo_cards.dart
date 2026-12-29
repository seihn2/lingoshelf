import 'dart:convert';
import 'dart:typed_data';
import 'package:lingoshelf/models/vocabulary_entry.dart';

/// Portable, deliberately limited to learning material. No file paths, media,
/// book ids, project metadata, prompts, account identifiers or service keys.
class LingoCards {
  static const limit = 2000;
  static const byteLimit = 4 * 1024 * 1024;
  static String _text(Object? value, int cap, {bool required = false}) {
    if (value == null && !required) return '';
    if (value is! String ||
        value.contains('\u0000') ||
        value.length > cap ||
        (required && value.trim().isEmpty)) {
      throw const FormatException('Invalid card');
    }
    return value.trim();
  }

  static Uint8List encode(Iterable<VocabularyEntry> cards) {
    final items = cards.toList();
    if (items.isEmpty || items.length > limit) {
      throw const FormatException('Invalid card count');
    }
    final data = utf8.encode(jsonEncode({
      'format': 'lingo-cards',
      'version': 1,
      'entries': items
          .map((e) => {
                'language': VocabularyEntry.languageCode(e.language),
                'term': _text(e.term, 256, required: true),
                'reading': _text(e.reading, 512),
                'definition': _text(e.definition, 4000, required: true),
                'example': _text(e.example, 3000),
              })
          .toList(),
    }));
    if (data.length > byteLimit) {
      throw const FormatException('File exceeds 4 MB');
    }
    return data;
  }

  static List<VocabularyEntry> decode(Uint8List bytes) {
    if (bytes.length > byteLimit) {
      throw const FormatException('File exceeds 4 MB');
    }
    final data = jsonDecode(utf8.decode(bytes));
    if (data is! Map ||
        data['format'] != 'lingo-cards' ||
        data['version'] != 1) {
      throw const FormatException('Unknown format');
    }
    final list = data['entries'];
    if (list is! List || list.isEmpty || list.length > limit) {
      throw const FormatException('Invalid card count');
    }
    final dedup = <String>{};
    final cards = <VocabularyEntry>[];
    for (final e in list) {
      if (e is! Map) throw const FormatException('Invalid card');
      final card = VocabularyEntry(
        term: _text(e['term'], 256, required: true),
        reading: _text(e['reading'], 512),
        definition: _text(e['definition'], 4000, required: true),
        example: _text(e['example'], 3000),
        language: VocabularyEntry.languageCode(_text(e['language'], 16)),
      );
      if (dedup
          .add(jsonEncode([card.language, card.termKey, card.definition]))) {
        cards.add(card);
      }
    }
    return cards;
  }

  static String front(VocabularyEntry entry) {
    if (entry.term.isNotEmpty &&
        entry.example.contains(entry.term) &&
        entry.example.trim() != entry.term) {
      return entry.example.replaceAll(entry.term, '＿＿＿');
    }
    return entry.term;
  }
}
