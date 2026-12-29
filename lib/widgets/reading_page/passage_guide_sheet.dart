import 'package:lingoshelf/widgets/common/reader_layout.dart';
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:langchain_core/chat_models.dart';
import 'package:lingoshelf/config/shared_preference_provider.dart';
import 'package:lingoshelf/l10n/generated/L10n.dart';
import 'package:lingoshelf/models/book.dart';
import 'package:lingoshelf/service/ai/index.dart';
import 'package:lingoshelf/service/ai/passage_guide.dart';
import 'package:lingoshelf/service/ai/reading_study.dart';
import 'package:lingoshelf/utils/ai_reasoning_parser.dart';
import 'package:lingoshelf/widgets/reading_page/reading_study_sheet.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

Future<void> showPassageGuide(BuildContext context,
    {required Book book, required String text, bool beforePosition = false}) {
  final ink = Prefs().eInkMode;
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 1180),
    sheetAnimationStyle: ink ? AnimationStyle.noAnimation : null,
    enableDrag: !ink,
    builder: (ctx) => PointerInterceptor(
        child: SafeArea(
            child: PassageGuideSheet(
      excerpt: GuideExcerpt(text, beforePosition: beforePosition),
      ink: ink,
      locale: Prefs().translateTo.nativeName,
      memory: () => bookMemory(book),
      save: (s) => editBookMemory(ctx, book, s),
      request: (messages) =>
          aiGenerateStream(messages, independent: true, selectedOnly: true),
    ))),
  );
}

typedef GuideRequest = Stream<String> Function(List<ChatMessage> messages);

class PassageGuideSheet extends StatefulWidget {
  final GuideExcerpt excerpt;
  final bool ink;
  final String locale;
  final String Function() memory;
  final Future<void> Function(String answer) save;
  final GuideRequest request;
  const PassageGuideSheet(
      {super.key,
      required this.excerpt,
      required this.ink,
      required this.locale,
      required this.memory,
      required this.save,
      required this.request});
  @override
  State<PassageGuideSheet> createState() => _PassageGuideState();
}

class _PassageGuideState extends State<PassageGuideSheet> {
  final _field = TextEditingController();
  final _sourceScroll = ScrollController(), _answerScroll = ScrollController();
  final _turns = <GuideTurn>[];
  StreamSubscription<String>? _pending;
  int _generation = 0;
  bool _includeMemory = false, _showOriginal = false, _busy = false;
  String _question = '', _answer = '', _problem = '', _locate = '';
  GuideIntent _lastIntent = GuideIntent.custom;

  @override
  void dispose() {
    _generation++;
    _pending?.cancel();
    _field.dispose();
    _sourceScroll.dispose();
    _answerScroll.dispose();
    super.dispose();
  }

  void _stop() {
    _generation++;
    _pending?.cancel();
    _pending = null;
    setState(() {
      _busy = false;
      if (_lastIntent == GuideIntent.custom && _field.text.isEmpty) {
        _field.text = _question;
      }
      _question = '';
      _answer = '';
      _problem = '';
    });
  }

  void _ask(GuideIntent intent, String query) {
    if (_busy || query.trim().isEmpty || widget.excerpt.text.isEmpty) return;
    final l = L10n.of(context);
    final serial = ++_generation;
    final messages = guideMessages(
        excerpt: widget.excerpt,
        intent: intent,
        question: query,
        locale: widget.locale,
        memory: _includeMemory ? widget.memory() : '',
        prior: _turns);
    FocusScope.of(context).unfocus();
    if (intent == GuideIntent.custom) _field.clear();
    setState(() {
      _busy = true;
      _lastIntent = intent;
      _showOriginal = false;
      _problem = '';
      _question = query.trim();
      _answer = '';
      _locate = '';
    });
    if (_answerScroll.hasClients) _answerScroll.jumpTo(0);
    bool alive() => mounted && serial == _generation;
    void fail([String? message]) {
      if (!alive()) return;
      _generation++;
      _pending?.cancel();
      setState(() {
        _busy = false;
        _problem = message ?? l.studyError;
        _answer = '';
      });
    }

    try {
      _pending = guideUpdates(widget.request(messages), ink: widget.ink).listen(
          (raw) {
            if (!alive()) return;
            if (raw.trim() == l.aiServiceNotConfigured) {
              fail(l.aiServiceNotConfigured);
              return;
            }
            final answer = splitReasoningEnvelope(raw).answerContent.trim();
            if (answer != _answer) setState(() => _answer = answer);
          },
          onError: (Object _) => fail(),
          cancelOnError: true,
          onDone: () {
            if (!alive()) return;
            if (_answer.isEmpty) {
              fail();
              return;
            }
            setState(() {
              _busy = false;
              _turns.add((question: _question, answer: _answer));
              if (_turns.length > 6) _turns.removeAt(0);
              _question = '';
              _answer = '';
            });
          });
    } catch (_) {
      fail();
    }
  }

  void _find(String quote) {
    setState(() {
      _locate = quote;
      _showOriginal = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _sourceScroll.hasClients) _sourceScroll.jumpTo(0);
    });
  }

  Widget _source(BuildContext context) {
    final l = L10n.of(context),
        theme = Theme.of(context),
        source = widget.excerpt.text;
    final index = _locate.isEmpty ? -1 : source.indexOf(_locate);
    final from = index < 0
        ? 0
        : index -
            String.fromCharCodes(
                    source.substring(0, index).runes.toList().reversed.take(68))
                .length;
    final until = index < 0
        ? 0
        : index +
            _locate.length +
            String.fromCharCodes(
                    source.substring(index + _locate.length).runes.take(68))
                .length;
    // Keep the whole passage selectable. A pinned snippet avoids guessing
    // pixel offsets for wrapped CJK text and arbitrary system font scales.
    final style =
        theme.textTheme.bodyLarge?.copyWith(height: 1.8, fontSize: 18);
    return ListView(
        controller: _sourceScroll,
        key: const ValueKey('guide-source'),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        children: [
          Text(widget.excerpt.beforePosition ? l.askEarlier : l.askOnly,
              style: theme.textTheme.labelLarge),
          if (widget.excerpt.shortened) Text(l.askTruncated),
          if (index >= 0) ...[
            const SizedBox(height: 14),
            Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.colorScheme.onSurface)),
                child: SelectableText.rich(TextSpan(style: style, children: [
                  TextSpan(
                      text: (from > 0 ? '…' : '') +
                          source.substring(from, index)),
                  TextSpan(
                      text: _locate,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline)),
                  TextSpan(
                      text: source.substring(index + _locate.length, until) +
                          (until < source.length ? '…' : '')),
                ]))),
          ],
          if (index < 0 || from > 0 || until < source.length) ...[
            const SizedBox(height: 14),
            SelectableText(source, style: style),
          ],
        ]);
  }

  Widget _answerPanel(BuildContext context) {
    final l = L10n.of(context), theme = Theme.of(context);
    final presets = <GuideIntent, String>{
      GuideIntent.characters: l.askCharacters,
      GuideIntent.implication: l.askMeaning,
      GuideIntent.referents: l.askReference,
      GuideIntent.quiz: l.askQuiz
    };
    final last = _turns.lastOrNull;
    final displayAnswer = _question.isNotEmpty ? _answer : last?.answer ?? '';
    final displayQuestion =
        _question.isNotEmpty ? _question : last?.question ?? '';
    final matches = matchedQuotations(widget.excerpt.text, displayAnswer);
    final history = _turns.reversed.skip(_question.isEmpty ? 1 : 0);
    return ListView(
        key: const ValueKey('guide-reply'),
        controller: _answerScroll,
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        children: [
          if (displayQuestion.isNotEmpty) ...[
            Text(displayQuestion,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10)
          ],
          if (_busy) Text(l.askWaiting, style: theme.textTheme.labelLarge),
          if (_problem.isNotEmpty) ...[
            Text(_problem, style: theme.textTheme.bodyLarge),
            Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                    icon: const Icon(Icons.refresh),
                    onPressed: () => _ask(_lastIntent, _question),
                    label: Text(l.aiRegenerate))),
          ],
          if (displayAnswer.isNotEmpty) ...[
            SelectableText(displayAnswer,
                style: theme.textTheme.bodyLarge
                    ?.copyWith(fontSize: 17, height: 1.65)),
            if (!_busy) ...[
              const SizedBox(height: 16),
              if (matches.isEmpty)
                Text(l.askNoQuote, style: theme.textTheme.bodyMedium)
              else ...[
                Text(l.askEvidence, style: theme.textTheme.labelLarge),
                for (final quote in matches)
                  ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.format_quote_rounded),
                      title: Text(quote,
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _find(quote)),
              ],
              Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                      icon: const Icon(Icons.bookmark_add_outlined),
                      label: Text(l.saveMemory),
                      onPressed: () => widget.save(displayAnswer))),
              const Divider(height: 24),
            ]
          ],
          if (!_busy && widget.excerpt.text.isNotEmpty) ...[
            Text(_turns.isEmpty ? l.askQuick : l.askAgain,
                style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 6, children: [
              for (final item in presets.entries)
                OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size(60, 48)),
                    onPressed: () => _ask(item.key, item.value),
                    child: Text(item.value)),
            ]),
            if (widget.memory().trim().isNotEmpty)
              CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(l.askMemory),
                  value: _includeMemory,
                  onChanged: (v) => setState(() => _includeMemory = v == true)),
            const SizedBox(height: 12),
            Text(l.askNetwork,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
          ] else if (widget.excerpt.text.isEmpty)
            Text(l.recapEmpty),
          if (history.isNotEmpty) ...[
            const Divider(height: 32),
            Text(l.askLast, style: theme.textTheme.labelLarge),
            for (final turn in history)
              ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text(turn.question),
                  children: [
                    SelectableText(turn.answer,
                        style: theme.textTheme.bodyLarge),
                  ]),
          ]
        ]);
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final media = MediaQuery.of(context);
    final inset = media.viewInsets.bottom;
    final screen = media.size;
    final theme = Theme.of(context);
    final ink = widget.ink;
    final colors = theme.colorScheme;
    if (widget.excerpt.text.isEmpty) {
      return SingleChildScrollView(
          child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 16, 28),
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                          child: Text(
                              widget.excerpt.beforePosition
                                  ? l.askHere
                                  : l.askSelection,
                              style: theme.textTheme.titleMedium)),
                      IconButton(
                          onPressed: () => Navigator.pop(context),
                          tooltip: l.close,
                          icon: const Icon(Icons.close))
                    ]),
                    const SizedBox(height: 8),
                    Text(l.recapEmpty),
                    const SizedBox(height: 8),
                    Text(l.askEmptyHint, style: theme.textTheme.bodyMedium)
                  ])));
    }
    final style = ink
        ? theme.copyWith(
            colorScheme: colors.copyWith(
                primary: colors.onSurface,
                onPrimary: colors.surface,
                outline: colors.onSurface),
            splashFactory: NoSplash.splashFactory,
            dividerColor: colors.onSurface)
        : theme;
    return Padding(
        padding: EdgeInsets.only(bottom: inset),
        child: SizedBox(
            height: math.max(
                0, (screen.height - inset) * (screen.width >= 700 ? .94 : .9)),
            child: Theme(
                data: style,
                child: LayoutBuilder(builder: (context, box) {
                  final wide =
                      ReaderLayout(box.biggest, media.textScaler.scale(16) / 16)
                          .sideBySide;
                  final tiny = box.maxHeight < 280;
                  final source = !wide && _showOriginal;
                  final keyboardOnly = !source &&
                      inset > 0 &&
                      box.maxHeight < 106 + media.textScaler.scale(16) * 2;
                  final send = widget.excerpt.text.isNotEmpty;
                  return Column(children: [
                    if (!keyboardOnly)
                      Row(children: [
                        const SizedBox(width: 16),
                        Expanded(
                            child: Text(
                                widget.excerpt.beforePosition
                                    ? l.askHere
                                    : l.askSelection,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold))),
                        if (!wide)
                          TextButton.icon(
                              key: const ValueKey('guide-switch'),
                              onPressed: () => setState(
                                  () => _showOriginal = !_showOriginal),
                              icon: Icon(source
                                  ? Icons.chat_bubble_outline
                                  : Icons.menu_book_outlined),
                              label:
                                  Text(source ? l.askResponse : l.askSource)),
                        IconButton(
                            onPressed: () => Navigator.pop(context),
                            tooltip: l.close,
                            icon: const Icon(Icons.close)),
                      ]),
                    if (!keyboardOnly) const Divider(height: 1),
                    Expanded(
                        child: keyboardOnly
                            ? const SizedBox.shrink()
                            : wide
                                ? Row(children: [
                                    Expanded(child: _source(context)),
                                    const VerticalDivider(width: 1),
                                    Expanded(child: _answerPanel(context)),
                                  ])
                                : source
                                    ? _source(context)
                                    : _answerPanel(context)),
                    if (!source && send) ...[
                      const Divider(height: 1),
                      Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 12, vertical: tiny ? 2 : 10),
                          child: Row(children: [
                            if (keyboardOnly)
                              IconButton(
                                  onPressed: () =>
                                      FocusScope.of(context).unfocus(),
                                  icon:
                                      const Icon(Icons.keyboard_hide_outlined)),
                            Expanded(
                                child: TextField(
                                    key: const ValueKey('guide-input'),
                                    controller: _field,
                                    enabled: !_busy,
                                    style: keyboardOnly
                                        ? theme.textTheme.bodySmall
                                        : null,
                                    maxLength: 400,
                                    maxLines: tiny ? 1 : 2,
                                    minLines: 1,
                                    textInputAction: TextInputAction.send,
                                    onSubmitted: (s) =>
                                        _ask(GuideIntent.custom, s),
                                    decoration: InputDecoration(
                                        contentPadding: keyboardOnly
                                            ? const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 3)
                                            : null,
                                        hintText: l.askPrompt,
                                        counterText: '',
                                        isDense: true,
                                        border: const OutlineInputBorder()))),
                            const SizedBox(width: 10),
                            if (_busy)
                              OutlinedButton(
                                  onPressed: _stop, child: Text(l.commonCancel))
                            else
                              ValueListenableBuilder<TextEditingValue>(
                                  valueListenable: _field,
                                  builder: (context, value, _) =>
                                      IconButton.filled(
                                          key: const ValueKey('guide-send'),
                                          tooltip: l.askSend,
                                          icon: const Icon(Icons.arrow_upward),
                                          onPressed: value.text.trim().isEmpty
                                              ? null
                                              : () => _ask(GuideIntent.custom,
                                                  value.text))),
                          ])),
                    ]
                  ]);
                }))));
  }
}
