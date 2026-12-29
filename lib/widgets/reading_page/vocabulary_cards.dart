import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:lingoshelf/l10n/generated/L10n.dart';
import 'package:lingoshelf/models/lingo_cards.dart';
import 'package:lingoshelf/models/vocabulary_entry.dart';
import 'package:lingoshelf/utils/save_file_to_download.dart';

enum VocabularyAction { importCards, exportCards, review }

Future<List<VocabularyEntry>?> pickLingoCards() async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['json'],
    withData: false,
  );
  if (result == null) return null;
  final selected = result.files.single;
  if (selected.size > LingoCards.byteLimit || selected.path == null) {
    throw const FormatException('Invalid file');
  }
  final file = File(selected.path!);
  if (await file.length() > LingoCards.byteLimit) {
    throw const FormatException('Invalid file');
  }
  return LingoCards.decode(await file.readAsBytes());
}

Future<bool> exportLingoCards(List<VocabularyEntry> entries) async {
  final bytes = LingoCards.encode(entries);
  final filename = 'LingoShelf-${DateTime.now().millisecondsSinceEpoch}.json';
  return await saveFileToDownload(
          bytes: bytes, fileName: filename, mimeType: 'application/json') !=
      null;
}

class ChooseCards extends StatefulWidget {
  const ChooseCards(
      {super.key, required this.entries, required this.importing});
  final List<VocabularyEntry> entries;
  final bool importing;
  @override
  State<ChooseCards> createState() => _ChooseCardsState();
}

class _ChooseCardsState extends State<ChooseCards> {
  final selected = <int>{};
  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final entries = widget.entries;
    return AlertDialog(
      title: Text(widget.importing ? l.cardsImport : l.cardsExport),
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      content: SizedBox(
          width: 540,
          height: 460,
          child: Column(children: [
            Row(children: [
              TextButton(
                  onPressed: () => setState(() {
                        if (selected.isEmpty) {
                          selected.addAll(Iterable<int>.generate(entries.length)
                              .take(LingoCards.limit));
                        } else {
                          selected.clear();
                        }
                      }),
                  child: Text(selected.isEmpty ? l.cardsAll : l.cardsClear)),
              const Spacer(),
              Text('${selected.length} / ${entries.length}')
            ]),
            Expanded(
                child: ListView.builder(
                    itemCount: entries.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Text(entries.length > LingoCards.limit
                            ? l.cardsLimit
                            : widget.importing
                                ? l.cardsPreview
                                : l.cardsHint);
                      }
                      final i = index - 1, item = entries[i];
                      return CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          value: selected.contains(i),
                          onChanged: !selected.contains(i) &&
                                  selected.length >= LingoCards.limit
                              ? null
                              : (v) => setState(() {
                                    if (v == true) {
                                      selected.add(i);
                                    } else {
                                      selected.remove(i);
                                    }
                                  }),
                          title: Text(item.term,
                              maxLines: 2, overflow: TextOverflow.ellipsis),
                          subtitle: Text(
                              [item.reading, item.definition, item.example]
                                  .where((s) => s.isNotEmpty)
                                  .join(' · '),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis));
                    })),
          ])),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.commonCancel)),
        FilledButton(
            onPressed: selected.isEmpty
                ? null
                : () => Navigator.pop(
                    context, [for (final i in selected) entries[i]]),
            child: Text(l.commonConfirm)),
      ],
    );
  }
}

class WordReview extends StatefulWidget {
  const WordReview({super.key, required this.entries});
  final List<VocabularyEntry> entries;
  @override
  State<WordReview> createState() => _WordReviewState();
}

class _WordReviewState extends State<WordReview> {
  int position = 0;
  bool revealed = false;
  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context), theme = Theme.of(context);
    final end = position >= widget.entries.length;
    final entry = end ? null : widget.entries[position];
    return Scaffold(
        appBar: AppBar(title: Text(l.cardsReview)),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child:
                        ListView(padding: const EdgeInsets.all(24), children: [
                      if (entry != null) ...[
                        Text('${position + 1} / ${widget.entries.length}',
                            style: theme.textTheme.titleMedium),
                        const SizedBox(height: 24),
                        SelectableText(LingoCards.front(entry),
                            style: theme.textTheme.headlineSmall
                                ?.copyWith(height: 1.6)),
                        const SizedBox(height: 32),
                        if (revealed) ...[
                          const Divider(),
                          Text(
                              [entry.term, entry.reading]
                                  .where((s) => s.isNotEmpty)
                                  .join('  '),
                              style: theme.textTheme.titleLarge),
                          const SizedBox(height: 12),
                          SelectableText(entry.definition,
                              style: theme.textTheme.bodyLarge
                                  ?.copyWith(height: 1.6)),
                          if (entry.example.isNotEmpty)
                            Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                child: SelectableText(entry.example,
                                    style: theme.textTheme.bodyLarge)),
                          const SizedBox(height: 16),
                        ],
                        FilledButton(
                            onPressed: () => setState(() {
                                  if (revealed) position++;
                                  revealed = !revealed;
                                }),
                            child: Text(revealed ? l.cardsNext : l.cardsFlip))
                      ] else ...[
                        Text(l.cardsComplete,
                            style: theme.textTheme.headlineSmall),
                        const SizedBox(height: 20),
                        FilledButton(
                            onPressed: () => setState(() {
                                  position = 0;
                                  revealed = false;
                                }),
                            child: Text(l.cardsSkip)),
                        TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(l.close))
                      ]
                    ])))));
  }
}
