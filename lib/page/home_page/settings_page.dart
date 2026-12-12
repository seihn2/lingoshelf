import 'package:lingoshelf/page/settings_page/settings_page.dart';
import 'package:lingoshelf/page/settings_page/ai.dart';
import 'package:lingoshelf/page/settings_page/translate.dart';
import 'package:lingoshelf/widgets/common/shelf_design.dart';
import 'package:lingoshelf/l10n/generated/L10n.dart';
import 'package:lingoshelf/page/iap_page.dart';
import 'package:lingoshelf/config/shared_preference_provider.dart';
import 'package:lingoshelf/page/settings_page/appearance.dart';
import 'package:lingoshelf/page/settings_page/advanced.dart';
import 'package:lingoshelf/page/settings_page/developer/developer_options_page.dart';
import 'package:lingoshelf/page/settings_page/narrate.dart';
import 'package:lingoshelf/page/settings_page/reading.dart';
import 'package:lingoshelf/page/settings_page/storege.dart';
import 'package:lingoshelf/page/settings_page/sync.dart';
import 'package:lingoshelf/page/settings_page/offline_dictionaries.dart';
import 'package:lingoshelf/page/vocabulary_page.dart';
import 'package:lingoshelf/providers/iap.dart';
import 'package:lingoshelf/service/iap/iap_service.dart';
import 'package:lingoshelf/utils/env_var.dart';
import 'package:lingoshelf/widgets/settings/about.dart';
import 'package:lingoshelf/widgets/settings/theme_mode.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key, this.controller});

  final ScrollController? controller;

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  Widget? _detail;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final colors = Theme.of(context).colorScheme;
    return ListenableBuilder(
        listenable: Prefs(),
        builder: (context, _) => LayoutBuilder(builder: (context, box) {
              final wide = box.maxWidth >= 820;
              void show(Widget page) => Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => page));
              void open(String title, Widget section) {
                if (wide) {
                  setState(() => _detail = section);
                } else {
                  show(SettingsPageBody(
                      isMobile: true, title: title, sections: section));
                }
              }

              Widget entry(IconData icon, String label, Widget page,
                  {bool separate = false, Widget? status}) {
                return ListTile(
                    leading: ShelfGlyph(icon),
                    title: Text(label),
                    selected: wide && page == _detail,
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (status != null) status,
                      const Icon(Icons.chevron_right_rounded, size: 19)
                    ]),
                    onTap: () => separate ? show(page) : open(label, page));
              }

              final shortcuts = <(String, IconData, Color, VoidCallback)>[
                (
                  l10n.settingsReading,
                  Icons.auto_stories_rounded,
                  const Color(0xff6347be),
                  () => open(l10n.settingsReading, const ReadingSettings())
                ),
                (
                  l10n.settingsTranslate,
                  Icons.translate_rounded,
                  const Color(0xff225fac),
                  () => open(l10n.settingsTranslate, const TranslateSetting())
                ),
                if (EnvVar.enableAIFeature)
                  (
                    l10n.settingsAi,
                    Icons.auto_awesome_rounded,
                    const Color(0xff9e4b76),
                    () => open(l10n.settingsAi, const AISettings())
                  ),
                (
                  l10n.dictionarySettings,
                  Icons.menu_book_rounded,
                  const Color(0xff13745e),
                  () => show(const OfflineDictionariesPage())
                ),
              ];
              final menu = ListView(
                  controller: widget.controller,
                  padding: EdgeInsets.only(
                      bottom: Prefs().autoHideBottomBar ? 114 : 18),
                  children: [
                    ShelfHeading(l10n.navBarSettings,
                        trailing: TextButton.icon(
                            onPressed: openAboutDialog,
                            style: TextButton.styleFrom(
                                padding: const EdgeInsetsDirectional.only(
                                    start: 7, end: 4)),
                            icon: ClipRRect(
                                borderRadius: BorderRadius.circular(7),
                                child: Image.asset('assets/icon/lingoshelf.png',
                                    width: 22, height: 22, cacheWidth: 88)),
                            label: MediaQuery.withClampedTextScaling(
                                maxScaleFactor: 1.3,
                                child: Text(l10n.appName,
                                    maxLines: 1,
                                    style: TextStyle(
                                        color: colors.primary,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700))))),
                    const Padding(
                        padding: EdgeInsets.fromLTRB(18, 0, 18, 18),
                        child: ChangeThemeMode()),
                    Padding(
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                        child: LayoutBuilder(builder: (context, bounds) {
                          final columns = bounds.maxWidth <
                                  MediaQuery.textScalerOf(context).scale(14) *
                                      13
                              ? 1
                              : 2;
                          return Column(children: [
                            for (int i = 0;
                                i < shortcuts.length;
                                i += columns) ...[
                              if (i > 0) const SizedBox(height: 10),
                              IntrinsicHeight(
                                  child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                    for (int j = i;
                                        j < i + columns && j < shortcuts.length;
                                        j++) ...[
                                      if (j > i) const SizedBox(width: 10),
                                      Expanded(child: _Shortcut(shortcuts[j])),
                                    ]
                                  ]))
                            ]
                          ]);
                        })),
                    ShelfGroup(children: [
                      entry(Icons.palette_outlined, l10n.settingsAppearance,
                          const AppearanceSetting()),
                      entry(Icons.headphones_rounded, l10n.settingsNarrate,
                          const NarrateSettings()),
                      if (!Prefs().bottomNavigatorShowNote)
                        entry(Icons.bookmarks_outlined, l10n.vocabularyBook,
                            const VocabularyPage(),
                            separate: true),
                    ]),
                    ShelfGroup(children: [
                      entry(Icons.cloud_sync_outlined, l10n.settingsSync,
                          const SyncSetting(),
                          status: Text('WebDAV  ',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Prefs().webdavStatus
                                      ? colors.primary
                                      : colors.onSurfaceVariant))),
                      entry(Icons.storage_rounded, l10n.storage,
                          const StorageSettings()),
                      entry(Icons.tune_rounded, l10n.settingsAdvanced,
                          const AdvancedSetting()),
                      if (Prefs().developerOptionsEnabled)
                        entry(Icons.developer_mode, 'Developer Options',
                            const DeveloperOptionsPage(),
                            separate: true),
                      if (EnvVar.enableInAppPurchase)
                        ListTile(
                          title: Text(L10n.of(context).iapPageTitle),
                          leading: const Icon(Icons.star_outline),
                          subtitle: Text(
                            ref.watch(iapProvider).maybeWhen(
                                  data: (state) => state.status.title(context),
                                  orElse: () =>
                                      L10n.of(context).iapStatusUnknown,
                                ),
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const IAPPage(),
                              ),
                            );
                          },
                        ),
                    ]),
                  ]);
              return Scaffold(
                  backgroundColor: Colors.transparent,
                  body: SafeArea(
                      bottom: false,
                      child: wide
                          ? Row(children: [
                              SizedBox(width: 380, child: menu),
                              const VerticalDivider(width: 1),
                              Expanded(
                                  child: _detail ?? const ReadingSettings())
                            ])
                          : menu));
            }));
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut(this.action);
  final (String, IconData, Color, VoidCallback) action;

  @override
  Widget build(BuildContext context) {
    final (label, icon, tint, open) = action;
    final c = Theme.of(context).colorScheme;
    final mono = Prefs().eInkMode;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final paint =
        mono ? c.primary : Color.lerp(tint, Colors.white, dark ? .48 : 0)!;
    return Material(
        clipBehavior: Clip.antiAlias,
        color: mono
            ? c.surface
            : Color.alphaBlend(
                paint.withValues(alpha: dark ? .12 : .09), c.surfaceContainer),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
                color: mono ? Colors.black : paint.withValues(alpha: .11))),
        child: InkWell(
            onTap: open,
            child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 62),
                child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 13, vertical: 12),
                    child: Row(children: [
                      Icon(icon, size: 23, color: paint),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(label,
                              style: TextStyle(
                                  fontSize: 15,
                                  height: 1.34,
                                  color: mono ? c.onSurface : paint,
                                  fontWeight: FontWeight.w600))),
                    ])))));
  }
}
