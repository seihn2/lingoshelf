import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingoshelf/config/shared_preference_provider.dart';
import 'package:lingoshelf/l10n/generated/L10n.dart';
import 'package:lingoshelf/l10n/generated/L10n_en.dart';
import 'package:lingoshelf/models/book.dart';
import 'package:lingoshelf/widgets/bookshelf/continue_reading_banner.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lingoshelf/widgets/common/shelf_backdrop.dart';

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
  Book item(int day, double percent) => Book.mock()
    ..readingPercentage = percent
    ..updateTime = DateTime(2026, 1, day);
  test('Resume uses reading progress and recency across folders', () {
    final book = item(4, .021);
    final skipped = [
      item(7, .98),
      item(8, .02),
      item(9, double.nan),
      item(10, .6)..isDeleted = true
    ];
    expect(continueReadingBook([skipped]), isNull);
    expect(
        continueReadingBook([
          [item(3, .72)],
          skipped,
          [item(2, .35), book]
        ]),
        same(book));
  });
  testWidgets('Home texture yields to high contrast and monochrome displays',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    Prefs().prefs = await SharedPreferences.getInstance();
    Future<void> show(bool highContrast) async {
      await tester.pumpWidget(MaterialApp(
          home: MediaQuery(
              data: MediaQueryData(highContrast: highContrast),
              child: const ShelfBackdrop(child: SizedBox.expand()))));
    }

    final texture = find.descendant(
        of: find.byType(ShelfBackdrop), matching: find.byType(CustomPaint));
    await show(false);
    expect(texture, findsOneWidget);
    await show(true);
    expect(texture, findsNothing);
    await Prefs().prefs.setBool('eInkMode', true);
    await show(false);
    expect(texture, findsNothing);
  });
  for (final mode in ['light', 'dark', 'ink']) {
    testWidgets('Resume has a single tap target at large type in $mode mode',
        (tester) async {
      SharedPreferences.setMockInitialValues({'eInkMode': mode == 'ink'});
      Prefs().prefs = await SharedPreferences.getInstance();
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      var taps = 0;
      final book = item(1, .417)
        ..title =
            'A long title with numbers 1234567890 and chapters in multiple languages';
      await tester.pumpWidget(MaterialApp(
          theme: mode == 'dark' ? ThemeData.dark() : ThemeData.light(),
          localizationsDelegates: const [_English()],
          home: Scaffold(
              body: CustomScrollView(slivers: [
            SliverToBoxAdapter(
                child: ContinueReadingBanner(book: book, onOpen: () => taps++)),
          ]))));
      await tester.pumpAndSettle();
      expect(find.text('42%'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text(book.title));
      expect(taps, 1);
    });
  }
}
