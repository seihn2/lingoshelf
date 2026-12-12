import 'package:lingoshelf/l10n/generated/L10n.dart';
import 'package:lingoshelf/main.dart';
import 'package:lingoshelf/models/font_model.dart';
import 'package:lingoshelf/utils/font_parser.dart';
import 'package:lingoshelf/utils/get_path/get_base_path.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'dart:io';

part 'font_list.g.dart';

@Riverpod(keepAlive: true)
class FontList extends _$FontList {
  @override
  Future<List<FontModel>> build() async {
    return await loadFonts();
  }

  Future<List<FontModel>> loadFonts() async {
    Directory fontDir = getFontDir();
    List<FontModel> fontList = [
      FontModel(
        label: L10n.of(navigatorKey.currentContext!).systemFont,
        name: 'system',
        path: '',
      ),
    ];

    final files = fontDir.listSync().whereType<File>();
    for (final (i, element) in files.indexed) {
      fontList.add(FontModel(
        label: getFontNameFromFile(element),
        name: 'customFont$i',
        path: element.path.split(Platform.pathSeparator).last,
      ));
    }
    for (var font in fontList) {
      if (font.path.isEmpty) {
        continue;
      }

      final fontLoader = FontLoader(font.path);
      final fontData =
          await File(getFontDir().path + Platform.pathSeparator + font.path)
              .readAsBytes();

      fontLoader.addFont(Future.value(fontData.buffer.asByteData()));

      await fontLoader.load();
    }
    return fontList;
  }

  Future<void> refresh() async {
    state = AsyncData(await loadFonts());
  }
}
