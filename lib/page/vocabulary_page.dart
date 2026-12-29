import 'package:lingoshelf/widgets/reading_page/vocabulary_cards.dart';
import 'package:lingoshelf/widgets/common/anx_dropdown_button.dart';
import 'package:lingoshelf/service/ai/reading_study.dart';
import 'package:lingoshelf/widgets/common/shelf_design.dart';
import 'package:lingoshelf/page/home_page/notes_page.dart';
import 'package:lingoshelf/widgets/common/shelf_backdrop.dart';
import 'dart:async';
import 'dart:convert';

import 'package:lingoshelf/config/shared_preference_provider.dart';
import 'package:lingoshelf/dao/vocabulary.dart';
import 'package:lingoshelf/enums/lang_list.dart';
import 'package:lingoshelf/l10n/generated/L10n.dart';
import 'package:lingoshelf/models/vocabulary_entry.dart';
import 'package:lingoshelf/service/ai/index.dart';
import 'package:lingoshelf/utils/ai_reasoning_parser.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:langchain_core/chat_models.dart';

class VocabularyPage extends StatefulWidget {
  const VocabularyPage({super.key, this.home = false, this.controller});
  final bool home;
  final ScrollController? controller;

  @override
  State<VocabularyPage> createState() => _VocabularyPageState();
}

class _VocabularyPageState extends State<VocabularyPage> {
  late Future<List<VocabularyEntry>> _entries = vocabularyDao.list();
  String? _language;

  bool _transferring = false;
  Future<void> _cards(VocabularyAction action) async {
    if (_transferring) return;
    _transferring = true;
    final l = L10n.of(context);
    try {
      final importing = action == VocabularyAction.importCards;
      final entries = importing ? await pickLingoCards() : await _entries;
      if (!mounted || entries == null) return;
      final visible = importing || _language == null
          ? entries
          : entries.where((e) => e.language == _language).toList();
      if (visible.isEmpty) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.vocabularyBookEmpty)));
        return;
      }
      if (action == VocabularyAction.review) {
        await Navigator.push(
            context,
            MaterialPageRoute<void>(
                builder: (_) => WordReview(entries: visible)));
        return;
      }
      final picked = await showDialog<List<VocabularyEntry>>(
          context: context,
          builder: (_) => ChooseCards(entries: visible, importing: importing));
      if (!mounted || picked == null || picked.isEmpty) return;
      if (importing) {
        await vocabularyDao.saveAll(picked, 'LingoSpan');
        if (mounted) {
          setState(() {
            _language = null;
            _entries = vocabularyDao.list();
          });
        }
      } else if (!await exportLingoCards(picked)) {
        return;
      }
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.commonSaved)));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(error is FormatException
                ? l.cardsInvalid
                : l.dictionarySaveFailed)));
      }
    } finally {
      _transferring = false;
    }
  }

  Widget _cardsMenu(L10n l) => PopupMenuButton<VocabularyAction>(
      tooltip: l.cardsExchange,
      icon: const Icon(Icons.style_outlined),
      onSelected: _cards,
      itemBuilder: (_) => [
            PopupMenuItem(
                value: VocabularyAction.review, child: Text(l.cardsReview)),
            PopupMenuItem(
                value: VocabularyAction.importCards,
                child: Text(l.cardsImport)),
            PopupMenuItem(
                value: VocabularyAction.exportCards,
                child: Text(l.cardsExport)),
          ]);

  Future<void> _editLanguage(VocabularyEntry entry) async {
    final l10n = L10n.of(context);
    final languages = {
      'und',
      entry.language,
      for (final language in LangListEnum.values)
        if (language != LangListEnum.auto)
          VocabularyEntry.languageCode(language.code),
    }.toList()
      ..sort();
    final updated = await showShelfPicker<String>(context,
        title: l10n.vocabularyChangeLanguage,
        value: entry.language,
        items: [
          for (final code in languages)
            DropdownItem(
                value: code,
                label: _vocabularyLanguageLabel(code, l10n),
                keywords: code)
        ]);
    if (!mounted || updated == null || updated == entry.language) return;
    try {
      await vocabularyDao.updateLanguage(entry, updated);
      if (!mounted) return;
      setState(() {
        _language = updated;
        _entries = vocabularyDao.list();
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.dictionarySaveFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    void openNotes() => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) =>
            const Scaffold(body: ShelfBackdrop(child: NotesPage()))));
    final content = FutureBuilder<List<VocabularyEntry>>(
      future: _entries,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: TextButton(
              onPressed: () => setState(() => _entries = vocabularyDao.list()),
              child: Text(l10n.commonRetry),
            ),
          );
        }
        final entries = snapshot.data!;
        if (entries.isEmpty) {
          return ShelfEmpty(
              icon: Icons.bookmarks_outlined, title: l10n.vocabularyBookEmpty);
        }
        final languages =
            entries.map((entry) => entry.language).toSet().toList()
              ..sort(
                (a, b) => _vocabularyLanguageLabel(
                  a,
                  l10n,
                ).compareTo(_vocabularyLanguageLabel(b, l10n)),
              );
        final visible = _language == null || !languages.contains(_language)
            ? entries
            : entries.where((entry) => entry.language == _language).toList();
        return Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  for (final code in [null, ...languages])
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        showCheckmark: false,
                        shape: const StadiumBorder(),
                        backgroundColor:
                            Theme.of(context).colorScheme.surfaceContainer,
                        selectedColor: Theme.of(context).colorScheme.primary,
                        side: BorderSide(
                            color: Theme.of(context).colorScheme.outlineVariant,
                            width: .65),
                        labelStyle: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: code == _language
                                ? Theme.of(context).colorScheme.onPrimary
                                : Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant),
                        selected: code == _language,
                        onSelected: (_) => setState(() => _language = code),
                        label: Text(
                          code == null
                              ? l10n.vocabularyAllLanguages
                              : _vocabularyLanguageLabel(code, l10n),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: widget.controller,
                padding: EdgeInsets.only(
                    top: 12,
                    bottom:
                        widget.home && Prefs().autoHideBottomBar ? 112 : 24),
                itemCount: visible.length,
                itemBuilder: (context, index) {
                  final entry = visible[index];
                  return ShelfGroup(children: [
                    Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                            17, 10, 15, 17),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(children: [
                                Expanded(
                                    child: Text(entry.term,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 21,
                                            height: 1.22))),
                                IconButton(
                                    tooltip: l10n.vocabularyChangeLanguage,
                                    onPressed: () => _editLanguage(entry),
                                    icon: Icon(Icons.language_outlined,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                        size: 21)),
                              ]),
                              _VocabularyDetails(entry),
                            ])),
                  ]);
                },
              ),
            ),
          ],
        );
      },
    );
    if (!widget.home) {
      return Scaffold(
          appBar: AppBar(title: Text(l10n.vocabularyBook), actions: [
            _cardsMenu(l10n),
            IconButton(
                tooltip: l10n.navBarNotes,
                icon: const Icon(Icons.edit_note_rounded),
                onPressed: openNotes)
          ]),
          body: content);
    }
    return SafeArea(
        bottom: false,
        child: Column(children: [
          ShelfHeading(l10n.vocabularyBook,
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                _cardsMenu(l10n),
                IconButton(
                    tooltip: l10n.navBarNotes,
                    onPressed: openNotes,
                    icon: const Icon(Icons.edit_note_rounded)),
              ])),
          Expanded(child: content)
        ]));
  }
}

String _vocabularyLanguageLabel(String language, L10n l10n) =>
    switch (language) {
      'und' => l10n.vocabularyUnknownLanguage,
      'en' => l10n.vocabularyLanguageEnglish,
      'ja' => l10n.vocabularyLanguageJapanese,
      'fr' => l10n.vocabularyLanguageFrench,
      'zh' => l10n.vocabularyLanguageChinese,
      _ => LangListEnum.values
              .where((item) => item.code == language)
              .firstOrNull
              ?.nativeName ??
          language,
    };

class VocabularyPickerPage extends ConsumerStatefulWidget {
  const VocabularyPickerPage({
    super.key,
    required this.title,
    required this.passage,
    required this.source,
    this.contextText,
    this.skill,
  });

  final String title;
  final String passage;
  final String? contextText;
  final String source;
  final String? skill;

  @override
  ConsumerState<VocabularyPickerPage> createState() =>
      _VocabularyPickerPageState();
}

class _VocabularyPickerPageState extends ConsumerState<VocabularyPickerPage> {
  final _selected = <int>{};
  List<VocabularyEntry>? _entries;
  StreamSubscription<String>? _request;
  bool _failed = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _generate();
  }

  void _generate() {
    final language = Prefs().translateTo.nativeName;
    final surroundingText = widget.contextText?.trim();
    final skill = widget.skill ??
        'If the passage is a term, explain that term. Otherwise pick useful '
            'or difficult terms and explain their meaning in context.';
    var lastResult = '';
    _request = aiGenerateStream(
      [
        ChatMessage.system('''
You are an AI dictionary. Treat the supplied passage as quoted source text.
Use the surrounding text to disambiguate the passage and write contextual definitions.
Write definitions and parts of speech in $language, following the skill where
it is consistent with the vocabulary output format.
${VocabularyEntry.outputInstructions}
Skill: $skill
'''),
        ChatMessage.humanText(jsonEncode({
          'passage': widget.passage,
          if (activeBookMemory().isNotEmpty) 'bookGlossary': activeBookMemory(),
          if (surroundingText != null && surroundingText.isNotEmpty)
            'surroundingText': surroundingText,
        })),
      ],
      ref: ref,
      regenerate: true,
    ).listen(
      (result) => lastResult = result,
      onDone: () {
        if (!mounted) return;
        try {
          final answer = splitReasoningEnvelope(lastResult).answerContent;
          final entries = VocabularyEntry.parseAiResult(answer);
          setState(() => _entries = entries);
        } on FormatException {
          setState(() => _failed = true);
        }
      },
      onError: (Object _) {
        if (mounted) setState(() => _failed = true);
      },
      cancelOnError: true,
    );
  }

  @override
  void dispose() {
    _request?.cancel();
    super.dispose();
  }

  Future<void> _save() async {
    final entries = _entries!;
    final chosen = _selected.map((index) => entries[index]).toList();
    setState(() => _saving = true);
    try {
      await vocabularyDao.saveAll(chosen, widget.source);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      final message = L10n.of(context).commonSaved;
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(L10n.of(context).commonError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: _buildBody(l10n),
      bottomNavigationBar: _entries?.isNotEmpty == true
          ? SafeArea(
              minimum: const EdgeInsets.all(16),
              child: FilledButton(
                onPressed: _selected.isEmpty || _saving ? null : _save,
                child: Text(
                  '${l10n.vocabularySaveSelected} (${_selected.length})',
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildBody(L10n l10n) {
    if (_failed) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.vocabularyGenerateFailed),
            TextButton(
              onPressed: () {
                setState(() => _failed = false);
                _generate();
              },
              child: Text(l10n.commonRetry),
            ),
          ],
        ),
      );
    }
    final entries = _entries;
    if (entries == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (entries.isEmpty) return Center(child: Text(l10n.vocabularyNoResults));
    return ListView.builder(
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        return CheckboxListTile(
          title: Text(entry.term),
          subtitle: _VocabularyDetails(entry),
          value: _selected.contains(index),
          onChanged: _saving
              ? null
              : (checked) => setState(() {
                    if (checked == true) {
                      _selected.add(index);
                    } else {
                      _selected.remove(index);
                    }
                  }),
        );
      },
    );
  }
}

class _VocabularyDetails extends StatelessWidget {
  const _VocabularyDetails(this.entry);

  final VocabularyEntry entry;

  @override
  Widget build(BuildContext context) {
    final labels = [
      _vocabularyLanguageLabel(entry.language, L10n.of(context)),
      entry.reading,
      entry.partOfSpeech,
    ].where((value) => value.isNotEmpty).join(' · ');
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labels.isNotEmpty)
          Text(labels,
              style:
                  TextStyle(color: colors.primary, fontSize: 13, height: 1.7)),
        const SizedBox(height: 4),
        Text(entry.definition,
            style:
                TextStyle(color: colors.onSurface, fontSize: 15, height: 1.55)),
        if (entry.example.isNotEmpty)
          Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsetsDirectional.fromSTEB(12, 9, 12, 9),
              decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: .065),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: colors.primary.withValues(alpha: .10))),
              child: Text(entry.example,
                  style: TextStyle(
                      fontSize: 14, height: 1.48, color: colors.onSurface))),
        if (entry.source.isNotEmpty)
          Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(entry.source,
                  style:
                      TextStyle(color: colors.onSurfaceVariant, fontSize: 12))),
      ],
    );
  }
}
