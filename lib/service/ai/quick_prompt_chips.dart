import 'package:lingoshelf/config/shared_preference_provider.dart';
import 'package:lingoshelf/l10n/generated/L10n.dart';
import 'package:lingoshelf/models/ai_quick_prompt_chip.dart';
import 'package:lingoshelf/models/user_prompt.dart';
import 'package:lingoshelf/service/ai/prompt_generate.dart';
import 'package:flutter/material.dart';
import 'package:iconsx_plus/iconsx_plus.dart';

List<AiQuickPromptChip> buildDefaultAiQuickPromptChips(BuildContext context) {
  final List<UserPrompt> userPrompts = Prefs().userPrompts;

  return [
    AiQuickPromptChip(
      icon: EvaIcons.book,
      label: L10n.of(context).settingsAiPromptSummaryTheChapter,
      prompt: generatePromptSummaryTheChapter().buildString(),
    ),
    AiQuickPromptChip(
      icon: Icons.menu_book_rounded,
      label: L10n.of(context).settingsAiPromptSummaryTheBook,
      prompt: generatePromptSummaryTheBook().buildString(),
    ),
    AiQuickPromptChip(
      icon: Icons.account_tree_outlined,
      label: L10n.of(context).settingsAiPromptMindmap,
      prompt: generatePromptMindmap().buildString(),
    ),
    ...userPrompts.where((prompt) => prompt.enabled && !prompt.vocabularyOutput).map(
          (prompt) => AiQuickPromptChip(
            icon: Icons.person_outline,
            label: prompt.name,
            prompt: prompt.content,
          ),
        ),
  ];
}

