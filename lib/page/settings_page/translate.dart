import 'package:lingoshelf/config/shared_preference_provider.dart';
import 'package:lingoshelf/enums/lang_list.dart';
import 'package:lingoshelf/l10n/generated/L10n.dart';
import 'package:lingoshelf/service/translate/index.dart';
import 'package:lingoshelf/utils/toast/common.dart';
import 'package:lingoshelf/widgets/common/anx_dropdown_button.dart';
import 'package:lingoshelf/widgets/settings/service_config_form.dart';
import 'package:lingoshelf/widgets/settings/settings_section.dart';
import 'package:lingoshelf/widgets/settings/settings_tile.dart';
import 'package:lingoshelf/widgets/settings/settings_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';

class TranslateSetting extends StatefulWidget {
  const TranslateSetting({super.key});

  @override
  State<TranslateSetting> createState() => _TranslateSettingState();
}

class _TranslateSettingState extends State<TranslateSetting> {
  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    return settingsSections(sections: [
      for (final full in [false, true])
        SettingsSection(
            title: Text(full ? l.fullTextTranslation : l.underlineTranslation),
            tiles: [
              CustomSettingsTile(
                  child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: _TranslationOptions(
                    full: full, refresh: () => setState(() {})),
              ))
            ]),
      SettingsSection(title: Text(l.translationServiceConfiguration), tiles: [
        for (final service in TranslateService.activeValues)
          CustomSettingsTile(child: TranslateSettingItem(service: service)),
      ])
    ]);
  }
}

class _TranslationOptions extends StatelessWidget {
  const _TranslationOptions({required this.full, required this.refresh});
  final bool full;
  final VoidCallback refresh;

  Future<void> _chooseTargets(BuildContext context) async {
    final l = L10n.of(context);
    final result = await showShelfMultiPicker(context,
        title: l.fullTextTargetLanguages,
        values: Prefs().fullTextTranslateTargets,
        items: [
          for (final lang in LangListEnum.values.skip(1))
            DropdownItem(
                value: lang,
                label: lang.nativeName,
                keywords: '${lang.code} ${lang.name}'),
        ]);
    if (!context.mounted || result == null || result.isEmpty) return;
    Prefs().fullTextTranslateTargets = result;
    refresh();
  }

  Widget _scope(BuildContext context, bool reference) {
    final l = L10n.of(context);
    final prefs = Prefs();
    final title = reference ? l.contextScope : l.prefetchScope;
    final choices = reference
        ? const [0, 480, 1200, 2400, 6000]
        : const [0, 600, 1000, 2400, 6000];
    final current = reference ? prefs.contextChars : prefs.prefetchChars;
    return AnxDropdownButton<int>(
        value: current,
        title: title,
        label: title,
        prefix: _ScopeIcon(level: choices.indexOf(current)),
        helper: reference ? l.contextScopeHint : l.prefetchScopeHint,
        items: [
          for (final (index, n) in choices.indexed)
            DropdownItem(
                value: n,
                icon: _ScopeIcon(level: index),
                badge: index == 2 ? l.settingsAiProviderDefault : null,
                label: n == 0
                    ? (reference ? l.noReference : l.onScreenOnly)
                    : l.characterLimit(n)),
        ],
        onChanged: (n) {
          if (n == null) return;
          if (reference) {
            prefs.contextChars = n;
          } else {
            prefs.prefetchChars = n;
          }
          refresh();
        });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l = L10n.of(context);
    final prefs = Prefs();
    final service =
        full ? prefs.fullTextTranslateService : prefs.translateService;
    final caption = theme.textTheme.bodySmall
        ?.copyWith(height: 1.5, color: colors.onSurfaceVariant);
    final languages = [
      for (final lang in LangListEnum.values)
        DropdownItem(
            value: lang,
            label: lang.getNative(context),
            keywords: '${lang.name} ${lang.code}'),
    ];
    final from = AnxDropdownButton<LangListEnum>(
        dense: true,
        title: l.settingsTranslateFrom,
        value: full ? prefs.fullTextTranslateFrom : prefs.translateFrom,
        items: languages,
        onChanged: (lang) {
          if (lang == null) return;
          if (full) {
            prefs.fullTextTranslateFrom = lang;
          } else {
            prefs.translateFrom = lang;
          }
          refresh();
        });
    final to = full
        ? ShelfChoiceField(
            dense: true,
            multiline: true,
            title: l.fullTextTargetLanguages,
            text: prefs.fullTextTranslateTargets
                .map((lang) => lang.nativeName)
                .join('  ·  '),
            onTap: () => _chooseTargets(context))
        : AnxDropdownButton<LangListEnum>(
            dense: true,
            title: l.settingsTranslateTo,
            items: languages.skip(1).toList(),
            value: prefs.translateTo,
            onChanged: (lang) {
              if (lang == null) return;
              prefs.translateTo = lang;
              refresh();
            });
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () async {
            final next = await showShelfPicker(context,
                title: l.settingsTranslateCurrentService,
                value: service,
                items: [
                  for (final option in TranslateService.activeValues)
                    if (!full || !option.isWebView)
                      DropdownItem(
                          value: option,
                          label: option.getLabel(context),
                          icon: Icon(option == TranslateService.ai
                              ? Icons.auto_awesome_outlined
                              : option.isWebView
                                  ? Icons.language_rounded
                                  : Icons.translate_rounded)),
                ]);
            if (!context.mounted || next == null) return;
            if (full) {
              prefs.fullTextTranslateService = next;
            } else {
              prefs.translateService = next;
            }
            refresh();
          },
          child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(children: [
                Flexible(
                    child: Text(l.settingsTranslateCurrentService,
                        style: theme.textTheme.titleSmall)),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(service.getLabel(context),
                        textAlign: TextAlign.end,
                        style: theme.textTheme.titleSmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w600))),
                const SizedBox(width: 5),
                Icon(Icons.expand_more_rounded,
                    color: colors.primary, size: 20),
              ]))),
      const SizedBox(height: 6),
      if (MediaQuery.textScalerOf(context).scale(14) > 22) ...[
        from,
        const SizedBox(height: 8),
        to,
      ] else
        Row(children: [
          Expanded(flex: 4, child: from),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Icon(Icons.arrow_forward_rounded,
                  size: 17, color: colors.onSurfaceVariant)),
          Expanded(flex: full ? 7 : 6, child: to),
        ]),
      if (!full) ...[
        const Divider(height: 26),
        SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.readingPageAutoTranslateSelection,
                style: theme.textTheme.titleSmall),
            subtitle: Text(l.underlineTranslationTip, style: caption),
            value: prefs.autoTranslateSelection,
            onChanged: (v) {
              prefs.autoTranslateSelection = v;
              refresh();
            }),
      ] else ...[
        const Divider(height: 32),
        _scope(context, false),
        if (service == TranslateService.ai) ...[
          const SizedBox(height: 18),
          _scope(context, true),
          const SizedBox(height: 10),
          Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(l.fullTextTranslationNotes),
                onPressed: () => _editPrompt(context),
              )),
        ],
        const Divider(height: 22),
        Text(l.fullTextTranslationTip, style: caption),
      ]
    ]);
  }

  Future<void> _editPrompt(BuildContext context) async {
    final l10n = L10n.of(context);
    var notes = Prefs().fullTextTranslationNotes;
    final saved = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.fullTextTranslationNotes),
        content: TextFormField(
          initialValue: notes,
          maxLength: 1500,
          maxLines: 6,
          decoration: InputDecoration(
            hintText: l10n.fullTextTranslationNotesHint,
            border: const OutlineInputBorder(),
          ),
          onChanged: (value) => notes = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, notes),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    if (saved != null) Prefs().fullTextTranslationNotes = saved;
  }
}

// Four steps encode the size of the request. The first row sends no extra text.
class _ScopeIcon extends StatelessWidget {
  const _ScopeIcon({required this.level});
  final int level;
  @override
  Widget build(BuildContext context) {
    final tint = IconTheme.of(context).color!;
    if (level <= 0) return const Icon(Icons.article_outlined, size: 21);
    return SizedBox(
        width: 21,
        height: 18,
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (int i = 0; i < 4; i++)
                Container(
                    width: 3.5,
                    height: 6.0 + 4 * i,
                    decoration: BoxDecoration(
                        color: i < level ? tint : tint.withValues(alpha: .19),
                        borderRadius: BorderRadius.circular(2))),
            ]));
  }
}

class TranslateSettingItem extends StatefulWidget {
  const TranslateSettingItem({super.key, required this.service});

  final TranslateService service;

  @override
  State<TranslateSettingItem> createState() => _TranslateSettingItemState();
}

class _TranslateSettingItemState extends State<TranslateSettingItem> {
  bool isExpanded = false;
  static const testText = "Hello, world!";
  static const languageTextStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
  );

  Map<String, dynamic> _currentConfig = {};

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  void _loadConfig() {
    _currentConfig = getTranslateServiceConfig(widget.service);
    setState(() {});
  }

  Widget languageText(String text) {
    return Expanded(
      child: Text(
        text,
        style: languageTextStyle,
        textAlign: TextAlign.center,
      ),
    );
  }

  void _saveConfig() {
    try {
      saveTranslateServiceConfig(widget.service, _currentConfig);
      AnxToast.show(L10n.of(context).commonSaved);
    } catch (e) {
      AnxToast.show(L10n.of(context).commonFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final configItems = getTranslateServiceConfigItems(context, widget.service);

    return Card(
      margin: const EdgeInsets.all(10),
      color: isExpanded
          ? Theme.of(context).colorScheme.secondaryContainer
          : Colors.transparent,
      shadowColor: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.translate_outlined),
            title: Text(widget.service.getLabel(context)),
            onTap: () {
              setState(() {
                isExpanded = !isExpanded;
              });
            },
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.bounceInOut,
            alignment: Alignment.topCenter,
            child: isExpanded
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ServiceConfigForm(
                          configItems: configItems,
                          initialConfig: _currentConfig,
                          onConfigChanged: (newConfig) {
                            _currentConfig = newConfig;
                          },
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                _saveConfig();
                                SmartDialog.show(
                                  useSystem: true,
                                  animationType:
                                      SmartAnimationType.centerFade_otherSlide,
                                  builder: (context) => AlertDialog(
                                    title: const Center(
                                      child: Icon(Icons.check_circle),
                                    ),
                                    content: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            languageText(
                                              Prefs()
                                                  .translateFrom
                                                  .getNative(context),
                                            ),
                                            const Icon(Icons.arrow_forward_ios),
                                            languageText(
                                              Prefs()
                                                  .translateTo
                                                  .getNative(context),
                                            ),
                                          ],
                                        ),
                                        const Divider(),
                                        const Text(testText),
                                        const Icon(Icons.arrow_downward),
                                        translateText(testText,
                                            service: widget.service),
                                      ],
                                    ),
                                  ),
                                );
                              },
                              child: Text(L10n.of(context).commonTest),
                            ),
                            TextButton(
                              onPressed: () {
                                _saveConfig();
                                setState(() {
                                  isExpanded = !isExpanded;
                                });
                              },
                              child: Text(L10n.of(context).commonSave),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
