import 'dart:io';

import 'package:lingoshelf/l10n/generated/L10n.dart';
import 'package:crypto/crypto.dart';

const _revision = '97b86ff6f36da243cc5de16185f9e82eebec2970';

enum FontScript {
  ja,
  sc,
  latin,
  tc;

  String label(L10n l) => switch (this) {
        ja => l.vocabularyLanguageJapanese,
        sc => l.fontScriptSc,
        tc => l.fontScriptTc,
        latin => l.fontScriptLatin,
      };
  String get sample => switch (this) {
        ja => '窓辺で、本を開く。',
        sc => '月光落在书页上。',
        tc => '月光落在書頁上。',
        latin => 'A quiet café in Paris.',
      };
}

/// Metadata only. The SVGs are short printed specimens set at weight 400.
/// Font binaries are fetched individually, pinned and verified before use.
class ReadingFont {
  const ReadingFont(this.family, this.name, this.script, this.serif, this.path,
      this.bytes, this.checksum);
  final String family, name, path, checksum;
  final FontScript script;
  final bool serif;
  final int bytes;
  String get id => 'ls-font-$family';
  String get fileName => 'LingoShelf-$family.ttf';
  String get url =>
      'https://raw.githubusercontent.com/google/fonts/$_revision/$path';
  String get mirror =>
      'https://cdn.jsdelivr.net/gh/google/fonts@$_revision/$path';
  String get home =>
      'https://fonts.google.com/specimen/${name.replaceAll(" ", "+")}';
  String get license =>
      'https://github.com/google/fonts/blob/$_revision/ofl/$family/OFL.txt';
  String get preview => 'assets/reading_fonts/$family.svg';
  String get size => bytes < 1048576
      ? '${(bytes / 1024).ceil()} KB'
      : '${(bytes / 1048576).toStringAsFixed(1)} MB';
  Future<bool> verify(File file) async =>
      await file.length() == bytes &&
      (await sha256.bind(file.openRead()).first).toString() == checksum;
  String description(L10n l) => switch (family) {
        'shipporimincho' => l.fontForNovels,
        'bizudpgothic' => l.fontForKana,
        'notoserifsc' => l.fontForProse,
        'notosanssc' => l.fontForNotes,
        'literata' => l.fontForEbooks,
        'sourcesans3' => l.fontForArticles,
        'notoseriftc' => l.fontForProse,
        'notosanstc' => l.fontForNotes,
        'sourceserif4' => l.fontForEssays,
        'atkinsonhyperlegible' => l.fontForClarity,
        _ => name,
      };
}

const readingFonts = <ReadingFont>[
  ReadingFont(
      'shipporimincho',
      'Shippori Mincho',
      FontScript.ja,
      true,
      'ofl/shipporimincho/ShipporiMincho-Regular.ttf',
      8677284,
      '769b5269f0f9bc6534b352c0e6bd856a566e03ff788f107191c2d835863570b2'),
  ReadingFont(
      'bizudpgothic',
      'BIZ UDPGothic',
      FontScript.ja,
      false,
      'ofl/bizudpgothic/BIZUDPGothic-Regular.ttf',
      4669688,
      '258d7156c165f2ff774b6efee637c22c3b950de0d8a10e501137061bc8085d01'),
  ReadingFont(
      'notoserifsc',
      'Noto Serif SC',
      FontScript.sc,
      true,
      'ofl/notoserifsc/NotoSerifSC%5Bwght%5D.ttf',
      25125512,
      '050080d9255a86808f2945bffac582b31ef32bc36411ce29563b4961670c66f9'),
  ReadingFont(
      'notosanssc',
      'Noto Sans SC',
      FontScript.sc,
      false,
      'ofl/notosanssc/NotoSansSC%5Bwght%5D.ttf',
      17772300,
      'a3041811a78c361b1de50f953c805e0244951c21c5bd412f7232ef0d899af0da'),
  ReadingFont(
      'literata',
      'Literata',
      FontScript.latin,
      true,
      'ofl/literata/Literata%5Bopsz,wght%5D.ttf',
      955132,
      'b41138c9373112f32abb589cc22e8674b06ed4048b0c513be922bdd26f274440'),
  ReadingFont(
      'sourcesans3',
      'Source Sans 3',
      FontScript.latin,
      false,
      'ofl/sourcesans3/SourceSans3%5Bwght%5D.ttf',
      646340,
      '042fe2cc0b933e328410d7acbd0aa6a1873dca5aef81875f4bc214b08825c7b9'),
  ReadingFont(
      'notoseriftc',
      'Noto Serif TC',
      FontScript.tc,
      true,
      'ofl/notoseriftc/NotoSerifTC%5Bwght%5D.ttf',
      16851596,
      '0077e18f57c6908f4a000969880940bdb0dad057c0e8d98b49dc364c3d1b09c6'),
  ReadingFont(
      'notosanstc',
      'Noto Sans TC',
      FontScript.tc,
      false,
      'ofl/notosanstc/NotoSansTC%5Bwght%5D.ttf',
      11941968,
      '864727d210d54f2537bbe23b3a839436c3992af72de9322af5270897246bd44f'),
  ReadingFont(
      'sourceserif4',
      'Source Serif 4',
      FontScript.latin,
      true,
      'ofl/sourceserif4/SourceSerif4%5Bopsz,wght%5D.ttf',
      1209508,
      '97b2d4da6e3cb494b5a1e66ae176914d852ccabef49e0c02c0df25f3e39aca0b'),
  ReadingFont(
      'atkinsonhyperlegible',
      'Atkinson Hyperlegible',
      FontScript.latin,
      false,
      'ofl/atkinsonhyperlegible/AtkinsonHyperlegible-Regular.ttf',
      54348,
      '7fb917c89019896d0b52ee84b7cbb3304c18cb90b19a62f5e32712bd23e97669'),
];
