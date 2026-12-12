import 'package:lingoshelf/l10n/generated/L10n.dart';
import 'package:lingoshelf/l10n/generated/L10n_en.dart';
import 'package:lingoshelf/service/reading_fonts.dart';
import 'package:lingoshelf/widgets/common/anx_dropdown_button.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

class _English extends LocalizationsDelegate<L10n> {
  const _English();
  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<L10n> load(Locale locale) => SynchronousFuture<L10n>(L10nEn());
  @override
  bool shouldReload(_English old) => false;
}

void main() {
  final choices = List.generate(
      18,
      (i) => DropdownItem(
          value: i,
          label: 'Option $i',
          keywords: 'lang-$i',
          icon: const Icon(Icons.language),
          badge: i == 1 ? 'Default' : null));
  Future<void> show(WidgetTester tester, WidgetBuilder builder,
      {Size size = const Size(320, 568), double scale = 1.0}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
      tester.view.resetViewInsets();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark(),
        localizationsDelegates: const [_English()],
        home: Scaffold(body: Center(child: Builder(builder: builder)))));
    await tester.pumpAndSettle();
  }

  testWidgets(
      'single choice with large type and keyboard searches aliases and commits once',
      (tester) async {
    final results = <int?>[];
    await show(
        tester,
        (context) => AnxDropdownButton<int>(
            value: 1,
            title: 'Select language',
            items: choices,
            onChanged: results.add),
        scale: 1.8);
    await tester.tap(find.text('Option 1'));
    await tester.pumpAndSettle();
    expect(results, isEmpty);
    expect(find.byType(BottomSheet), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'NO MATCH');
    await tester.pumpAndSettle();
    expect(find.text(L10nEn().pickerNoMatches), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'LANG-15');
    tester.view.viewInsets = const FakeViewPadding(bottom: 245);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Option 15'));
    await tester.tap(find.text('Option 15'));
    await tester.pumpAndSettle();
    expect(results, [15]);
    expect(tester.takeException(), isNull);
  });
  testWidgets('desktop multiple choice keeps order and changes only when saved',
      (tester) async {
    List<int>? result;
    const initial = [1];
    await show(
        tester,
        (context) => TextButton(
            onPressed: () async {
              result = await showShelfMultiPicker(context,
                  title: 'Languages',
                  items: choices.take(3).toList(),
                  values: initial);
            },
            child: const Text('open')),
        size: const Size(800, 480));
    Future<void> tap(String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await tap('open');
    expect(find.byType(Dialog), findsOneWidget);
    await tap('Option 2');
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(result, isNull);
    await tap('open');
    await tap('Option 1');
    expect(
        tester
            .widget<TextButton>(
                find.widgetWithText(TextButton, L10nEn().commonSave))
            .onPressed,
        isNull);
    await tap('Option 2');
    await tap('Option 0');
    await tap(L10nEn().commonSave);
    expect(result, [2, 0]);
    expect(initial, [1]);
  });
  testWidgets('each language has serif and sans with working offline samples',
      (tester) async {
    expect(readingFonts.map((f) => f.fileName).toSet(), hasLength(10));
    for (final script in FontScript.values) {
      expect(
          readingFonts
              .where((f) => f.script == script)
              .map((f) => f.serif)
              .toSet(),
          {true, false});
    }
    for (final font in readingFonts) {
      expect(font.checksum, matches(RegExp(r'^[a-f0-9]{64}$')));
      expect(Uri.parse(font.url).scheme, 'https');
      expect(font.mirror, endsWith(font.path));
      await tester.pumpWidget(Directionality(
          textDirection: TextDirection.ltr,
          child: SvgPicture.asset(font.preview, height: 30)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
