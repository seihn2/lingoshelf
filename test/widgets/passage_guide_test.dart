import 'package:lingoshelf/models/book_style.dart';
import 'package:lingoshelf/widgets/common/reader_layout.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:langchain_core/chat_models.dart';
import 'package:lingoshelf/config/shared_preference_provider.dart';
import 'package:lingoshelf/l10n/generated/L10n.dart';
import 'package:lingoshelf/service/ai/passage_guide.dart';
import 'package:lingoshelf/widgets/reading_page/passage_guide_sheet.dart';
import 'package:lingoshelf/widgets/reading_page/style_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

const line = '灯が消えた。窓の外には誰もいなかった。';
const result = '从「灯が消えた」可知房间暗了。';
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Android reader keeps the surface until its system scale changes',
      (tester) async {
    const normal = MediaQueryData(size: Size(800, 1100), devicePixelRatio: 2);
    Future<ReaderSurfaceScale> measure(MediaQueryData media) async {
      late ReaderSurfaceScale scale;
      await tester.pumpWidget(MediaQuery(
          data: media,
          child: Builder(
            builder: (context) {
              scale = readerSurfaceScaleOf(context);
              return const SizedBox.shrink();
            },
          )));
      return scale;
    }

    final first = await measure(normal);
    expect(
        await measure(normal.copyWith(
          size: const Size(412, 720),
          viewInsets: const EdgeInsets.only(bottom: 230),
        )),
        first);
    expect(
        await measure(normal.copyWith(
          textScaler: TextScaler.linear(1.6),
        )),
        isNot(first));
    expect(
        await measure(normal.copyWith(devicePixelRatio: 2.25)), isNot(first));
    expect(await measure(normal), first);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues(
        {'pageTurnStyle': 'scroll', 'openBookAnimation': true});
    Prefs().prefs = await SharedPreferences.getInstance();
  });
  test('automatic spread scales with type and preserves manual overrides', () {
    final automatic = BookStyle();
    expect(automatic.effectiveThreshold, greaterThan(865));
    expect(automatic.effectiveThreshold, lessThan(1067));
    expect(automatic.copyWith(fontSize: 2).effectiveThreshold, 1200);
    final custom = automatic.copyWith(columnThreshold: 720);
    expect(BookStyle.fromJson(custom.toJson()).effectiveThreshold, 720);
    expect(BookStyle.fromJson(automatic.toJson()).effectiveThreshold,
        automatic.effectiveThreshold);
    expect(custom.copyWith(fontSize: 1.8).effectiveThreshold, 720);
    expect(custom.copyWith(adaptiveColumns: true).effectiveThreshold,
        automatic.effectiveThreshold);
  });
  test('ink overrides never rewrite the user’s non-ink effects', () {
    Prefs().eInkMode = true;
    expect(Prefs().pageTurnStyle, PageTurn.noAnimation);
    expect(Prefs().openBookAnimation, isFalse);
    Prefs().eInkMode = false;
    expect(Prefs().pageTurnStyle, PageTurn.scroll);
    expect(Prefs().openBookAnimation, isTrue);
  });
  test('only the displayed excerpt and two previous questions leave the reader',
      () {
    final tail =
        GuideExcerpt('private prefix${'樂' * 4200}', beforePosition: true);
    final head = GuideExcerpt('${'🐈' * 4200}private suffix');
    expect(tail.shortened, isTrue);
    expect(tail.text.length, 4200);
    expect(head.text.runes.length, 4200);
    expect(head.text, isNot(contains('suffix')));
    final request = guideMessages(
        excerpt: tail,
        intent: GuideIntent.characters,
        question: '人物是谁？',
        locale: '中文',
        prior: [
          (question: 'old secret', answer: 'private'),
          (question: 'x', answer: 'y'),
          (question: 'a', answer: 'b')
        ]);
    final body = (request.last as HumanChatMessage).contentAsString;
    expect(body, isNot(contains('private')));
    expect(body, isNot(contains('old secret')));
    expect(jsonDecode(body)['excerpt'], tail.text);
    expect(jsonDecode(body)['prior'], hasLength(2));
    expect(jsonDecode(body)['glossary'], isNull);
    expect(
        () => guideMessages(
            excerpt: GuideExcerpt('  '),
            intent: GuideIntent.custom,
            question: 'x',
            locale: '中文'),
        throwsArgumentError);
  });
  test(
      'literal quotations link to the real passage, invented text has no links',
      () {
    expect(
        matchedQuotations(line, '「灯が消えた」“明天”「灯が消えた」"窓の外"'), ['灯が消えた', '窓の外']);
    expect(matchedQuotations(line, '「窓のそと」'), isEmpty);
  });
  test('ink avoids token updates, normal screens still stream', () async {
    Stream<String> mock() => Stream.fromIterable(['逐', '逐步', '逐步', '逐步回答']);
    expect(await guideUpdates(mock(), ink: true).toList(), ['逐步回答']);
    expect(
        await guideUpdates(mock(), ink: false).toList(), ['逐', '逐步', '逐步回答']);
    await expectLater(
        guideUpdates(Stream.value('Error: unavailable'), ink: true),
        emitsError(isA<StateError>()));
    final stall = StreamController<String>();
    await expectLater(
        guideUpdates(stall.stream,
            ink: true, idle: const Duration(milliseconds: 12)),
        emitsError(isA<TimeoutException>()));
    await stall.close();
  });

  Finder selectable(String text) =>
      find.byWidgetPredicate((w) => w is SelectableText && w.data == text,
          description: 'selectable answer');
  Future<void> open(WidgetTester t, Size size, GuideRequest request,
      {bool ink = true, double scale = 1, double keyboard = 0}) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(MaterialApp(
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        locale: const Locale('zh', 'CN'),
        home: Builder(
            builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(scale),
                    viewInsets: EdgeInsets.only(bottom: keyboard)),
                child: Material(
                    child: Align(
                        alignment: Alignment.bottomCenter,
                        child: PassageGuideSheet(
                            excerpt: GuideExcerpt(line),
                            ink: ink,
                            locale: '中文',
                            memory: () => 'secret-notes',
                            save: (_) async {},
                            request: request)))))));
    await t.pumpAndSettle();
  }

  test('book grid and chat panes fit compact windows, e-readers and tablets',
      () {
    for (final width in [
      280,
      320,
      340,
      360,
      375,
      390,
      412,
      480,
      540,
      600,
      640,
      680,
      720,
      744,
      758,
      768,
      800,
      820,
      912,
      960,
      1024,
      1080,
      1180,
      1200,
      1280,
      1366,
      1440,
      1536,
      1600,
      1920
    ]) {
      for (final scale in [1.0, 1.25, 1.5, 1.8, 2.0]) {
        final layout = ReaderLayout(Size(width.toDouble(), 1000), scale);
        for (final wanted in [80.0, 128.0, 148.0, 200.0, 340.0]) {
          final columns = layout.columns(wanted);
          final w = (width - 2 * layout.gutter - (columns - 1) * layout.gap) /
              columns;
          expect(w, greaterThanOrEqualTo(106));
          expect(columns, inInclusiveRange(1, 12));
        }
        if (layout.sideBySide) {
          expect(width - layout.chatWidth, greaterThanOrEqualTo(330));
        }
      }
    }
  });
  for (final item in <(int, int, bool, double, int)>[
    (320, 568, false, 1, 0),
    (360, 740, false, 1.4, 280),
    (600, 800, false, 1.1, 0),
    (412, 915, false, 1, 0),
    (540, 960, false, 1, 0),
    (600, 960, false, 1.4, 0),
    (720, 960, true, 1, 0),
    (744, 1133, true, 1, 0),
    (768, 1024, true, 1, 0),
    (800, 1067, true, 1, 0),
    (1067, 800, true, 1.2, 0),
    (912, 1368, true, 1.25, 0),
    (960, 1280, true, 1.5, 0),
    (1280, 960, true, 1, 0),
    (1440, 1080, true, 1.4, 0),
    (758, 1024, true, 1, 0),
    (820, 1180, true, 1.35, 0),
    (1180, 820, true, 1, 0),
    (1024, 1366, true, 1.7, 0),
    (1366, 1024, true, 1, 0),
    (640, 360, false, 1, 160),
  ]) {
    testWidgets('adaptive reading pane ${item.$1}x${item.$2} scale ${item.$4}',
        (t) async {
      var count = 0;
      await open(t, Size(item.$1.toDouble(), item.$2.toDouble()), (messages) {
        count++;
        expect((messages.last as HumanChatMessage).contentAsString,
            isNot(contains('secret-notes')));
        return Stream.value(result);
      }, scale: item.$4, keyboard: item.$5.toDouble());
      expect(count, 0);
      expect(find.byKey(const ValueKey('guide-source')),
          item.$3 ? findsOneWidget : findsNothing);
      expect(find.byKey(const ValueKey('guide-input')), findsOneWidget);
      await t.enterText(find.byKey(const ValueKey('guide-input')), '这句话说的是什么？');
      await t.pump();
      await t.tap(find.byKey(const ValueKey('guide-send')));
      await t.pumpAndSettle();
      expect(count, 1);
      await t.pump(const Duration(milliseconds: 350));
      expect(selectable(result), findsOneWidget);
      expect(t.takeException(), isNull);
      if (item.$5 == 0) {
        final link = find.text('灯が消えた');
        await t.ensureVisible(link);
        await t.tap(link);
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('guide-source')), findsOneWidget);
        if (!item.$3) {
          await t.tap(find.byKey(const ValueKey('guide-switch')));
          await t.pumpAndSettle();
          expect(selectable(result), findsOneWidget);
        }
      }
    });
  }
  testWidgets('cancel and retry discard partial or late responses', (t) async {
    final source = StreamController<String>();
    var calls = 0;
    await open(t, const Size(840, 1024), (messages) {
      calls++;
      if (calls == 1) return source.stream;
      if (calls == 2) return Stream.value('Error: failed');
      return Stream.value(result);
    });
    await t.tap(find.text('人物关系'));
    await t.pump();
    source.add('还没写完');
    await t.pump();
    expect(selectable('还没写完'), findsNothing);
    await t.tap(find.text('取消'));
    await t.pumpAndSettle();
    source.add('错误的迟到回答');
    unawaited(source.close());
    await t.pump();
    await t.tap(find.text('人物关系'));
    await t.pumpAndSettle();
    final l = L10n.of(t.element(find.byType(PassageGuideSheet)));
    await t.tap(find.text(l.aiRegenerate));
    await t.pumpAndSettle();
    expect(calls, 3);
    expect(selectable('错误的迟到回答'), findsNothing);
    expect(selectable(result), findsOneWidget);
  });
}
