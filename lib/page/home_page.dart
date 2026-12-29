import 'package:lingoshelf/widgets/common/reader_layout.dart';
import 'package:lingoshelf/dao/database.dart';
import 'package:lingoshelf/enums/sync_direction.dart';
import 'package:lingoshelf/enums/sync_trigger.dart';
import 'package:lingoshelf/l10n/generated/L10n.dart';
import 'package:lingoshelf/page/home_page/ai_page.dart';
import 'package:lingoshelf/service/initialization_check.dart';
import 'package:lingoshelf/page/home_page/bookshelf_page.dart';
import 'package:lingoshelf/page/vocabulary_page.dart';
import 'package:lingoshelf/page/home_page/settings_page.dart';
import 'package:lingoshelf/page/home_page/statistics_page.dart';
import 'package:lingoshelf/service/receive_file/receive_share.dart';
import 'package:lingoshelf/service/vibration_service.dart';
import 'package:lingoshelf/utils/check_update.dart';
import 'package:lingoshelf/utils/env_var.dart';
import 'package:lingoshelf/utils/get_path/get_temp_dir.dart';
import 'package:lingoshelf/utils/load_default_font.dart';
import 'package:lingoshelf/utils/log/common.dart';
import 'package:lingoshelf/utils/platform_utils.dart';
import 'package:lingoshelf/providers/sync.dart';
import 'package:lingoshelf/providers/iap.dart';
import 'package:lingoshelf/config/shared_preference_provider.dart';
import 'package:lingoshelf/utils/toast/common.dart';
import 'package:lingoshelf/widgets/ai/ai_chat_stream.dart';
import 'package:lingoshelf/widgets/common/container/filled_container.dart';
import 'package:lingoshelf/widgets/settings/about.dart';
import 'package:lingoshelf/widgets/common/shelf_backdrop.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:url_launcher/url_launcher.dart';

WebViewEnvironment? webViewEnvironment;

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  String _currentTab = 'bookshelf';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => initAnx());
  }

  Future<void> _checkWindowsWebview() async {
    final availableVersion = await WebViewEnvironment.getAvailableVersion();
    AnxLog.info('WebView2 version: $availableVersion');

    if (availableVersion == null) {
      SmartDialog.show(
        builder: (context) => AlertDialog(
          title: const Icon(Icons.error),
          content: Text(L10n.of(context).webview2NotInstalled),
          actions: [
            TextButton(
              onPressed: () => {
                launchUrl(
                  Uri.parse(
                    'https://developer.microsoft.com/en-us/microsoft-edge/webview2',
                  ),
                  mode: LaunchMode.externalApplication,
                ),
              },
              child: Text(L10n.of(context).webview2Install),
            ),
          ],
        ),
      );
    } else {
      webViewEnvironment = await WebViewEnvironment.create(
        settings: WebViewEnvironmentSettings(
          userDataFolder: (await getAnxTempDir()).path,
        ),
      );
    }
  }

  void _showDbUpdatedDialog() {
    SmartDialog.show(
      clickMaskDismiss: false,
      builder: (context) => AlertDialog(
        title: Text(L10n.of(context).commonAttention),
        content: Text(L10n.of(context).dbUpdatedTip),
        actions: [
          TextButton(
            onPressed: () {
              SmartDialog.dismiss();
            },
            child: Text(L10n.of(context).commonOk),
          ),
        ],
      ),
    );
  }

  Future<void> initAnx() async {
    if (EnvVar.enableInAppPurchase) {
      ref.read(iapProvider.future);
    }
    AnxToast.init(context);
    checkUpdate(false);
    InitializationCheck.check();
    if (Prefs().webdavStatus) {
      await Sync().init();
      await Sync().syncData(SyncDirection.both, ref, trigger: SyncTrigger.auto);
    }
    loadDefaultFont();

    if (AnxPlatform.isWindows) {
      await _checkWindowsWebview();
    }

    if (AnxPlatform.isAndroid || AnxPlatform.isIOS || AnxPlatform.isOhos) {
      receiveShareIntent(ref);
    }

    if (DBHelper.updatedDB) {
      _showDbUpdatedDialog();
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> navBarItems = [
      {
        'icon': Icons.auto_stories_outlined,
        'label': L10n.of(context).navBarBookshelf,
        'identifier': 'bookshelf',
      },
      if (Prefs().bottomNavigatorShowStatistics)
        {
          'icon': Icons.bar_chart_rounded,
          'label': L10n.of(context).navBarStatistics,
          'identifier': 'statistics',
        },
      if (Prefs().bottomNavigatorShowAI && EnvVar.enableAIFeature)
        {
          'icon': Icons.auto_awesome_outlined,
          'label': L10n.of(context).navBarAI,
          'identifier': 'ai',
        },
      if (Prefs().bottomNavigatorShowNote)
        {
          'icon': Icons.bookmarks_outlined,
          'label': Localizations.localeOf(context).languageCode == 'en'
              ? 'Words'
              : L10n.of(context).vocabularyBook,
          'identifier': 'vocabulary',
        },
      {
        'icon': Icons.settings_outlined,
        'label': L10n.of(context).navBarSettings,
        'identifier': 'settings',
      },
    ];

    int currentIndex = navBarItems.indexWhere(
      (element) => element['identifier'] == _currentTab,
    );
    if (currentIndex == -1) {
      currentIndex = 0;
      _currentTab = 'bookshelf';
    }

    Widget pages(
      int index,
      BoxConstraints constraints,
      ScrollController? controller,
    ) {
      final page = [
        BookshelfPage(controller: controller),
        if (Prefs().bottomNavigatorShowStatistics)
          StatisticPage(controller: controller),
        if (Prefs().bottomNavigatorShowAI && EnvVar.enableAIFeature)
          AiChatStream(),
        if (Prefs().bottomNavigatorShowNote)
          VocabularyPage(home: true, controller: controller),
        SettingsPage(controller: controller),
      ];
      return page[index];
    }

    void onBottomTap(int index, bool fromRail) {
      VibrationService.heavy();
      if (navBarItems[index]['identifier'] == 'ai' && !fromRail) {
        showCupertinoSheet(
          context: context,
          scrollableBuilder: (context, _) => const AiPage(),
        );
        return;
      }
      setState(() {
        _currentTab = navBarItems[index]['identifier'];
      });
    }

    List<NavigationRailDestination> railBarItems = navBarItems.map((item) {
      return NavigationRailDestination(
        icon: Icon(item['icon'] as IconData),
        label: Text(item['label'] as String),
      );
    }).toList();

    Widget navigation(int index) {
      final colors = Theme.of(context).colorScheme;
      final ink = Prefs().eInkMode;
      final compact = MediaQuery.sizeOf(context).height < 510;
      final elevated = !ink && !compact;
      return SafeArea(
        top: false,
        child: Padding(
          padding: elevated
              ? const EdgeInsets.fromLTRB(12, 5, 12, 9)
              : EdgeInsets.zero,
          child: Material(
            color: colors.surfaceContainer,
            elevation: elevated ? 8 : 0,
            shadowColor: const Color(0x38423576),
            surfaceTintColor: Colors.transparent,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(elevated ? 24 : 0),
              side: BorderSide(
                color: ink
                    ? Colors.black
                    : colors.outlineVariant.withValues(alpha: .78),
                width: .75,
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 5,
                vertical: compact ? 2 : 6,
              ),
              child: Row(
                children: [
                  for (int i = 0; i < navBarItems.length; i++)
                    Expanded(
                      child: _Destination(
                        label: navBarItems[i]['label'] as String,
                        icon: navBarItems[i]['icon'] as IconData,
                        selected: i == index,
                        assistant: navBarItems[i]['identifier'] == 'ai',
                        onTap: () => onBottomTap(i, false),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return ShelfBackdrop(child: LayoutBuilder(
      builder: (context, constraints) {
        final layout = ReaderLayout(
            Size(constraints.maxWidth, constraints.maxHeight),
            MediaQuery.textScalerOf(context).scale(16) / 16);
        if (layout.rail) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            extendBody: true,
            body: Row(
              children: [
                SafeArea(
                  bottom: false,
                  child: FilledContainer(
                    margin: EdgeInsets.all(Prefs().eInkMode ? 8 : 12),
                    color: ElevationOverlay.applySurfaceTint(
                      Theme.of(context).colorScheme.surface,
                      Theme.of(context).colorScheme.primary,
                      3,
                    ),
                    radius: 20,
                    child: SafeArea(
                      child: NavigationRail(
                        leading: InkWell(
                          onTap: () => openAboutDialog(),
                          child: Padding(
                            padding: const EdgeInsets.only(right: 2.0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.asset(
                                'assets/icon/lingoshelf.png',
                                width: 32,
                                height: 32,
                              ),
                            ),
                          ),
                        ),
                        groupAlignment: -0.8,
                        scrollable: true,
                        extended: false,
                        selectedIndex: currentIndex,
                        onDestinationSelected: (int index) =>
                            onBottomTap(index, true),
                        destinations: railBarItems,
                        labelType: NavigationRailLabelType.all,
                        backgroundColor: Colors.transparent,
                        // elevation: 0,
                      ),
                    ),
                  ),
                ),
                Expanded(child: pages(currentIndex, constraints, null)),
              ],
            ),
          );
        } else {
          // Keep an active AI conversation visible when the window becomes narrow.
          if (!Prefs().autoHideBottomBar || Prefs().eInkMode) {
            return Scaffold(
              backgroundColor: Colors.transparent,
              body: pages(currentIndex, constraints, null),
              bottomNavigationBar: navigation(currentIndex),
            );
          }
          return Scaffold(
            backgroundColor: Colors.transparent,
            body: BottomBar(
              width: constraints.maxWidth,
              body: (_, controller) =>
                  pages(currentIndex, constraints, controller),
              hideOnScroll: true,
              scrollOpposite: false,
              curve: Curves.easeInOut,
              barColor: Colors.transparent,
              child: navigation(currentIndex),
            ),
          );
        }
      },
    ));
  }
}

class _Destination extends StatelessWidget {
  const _Destination({
    required this.label,
    required this.icon,
    required this.selected,
    required this.assistant,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final bool selected, assistant;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final ink = Prefs().eInkMode;
    final color = selected || assistant ? c.primary : c.onSurfaceVariant;
    final accent = !ink && assistant;
    final glyph = selected && ink ? Colors.white : color;
    final symbol = switch (icon) {
      Icons.auto_stories_outlined when selected => Icons.auto_stories_rounded,
      Icons.settings_outlined when selected => Icons.settings_rounded,
      Icons.bookmarks_outlined when selected => Icons.bookmarks_rounded,
      _ => icon,
    };
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: AnimatedContainer(
          duration: Duration(
            milliseconds:
                ink || MediaQuery.disableAnimationsOf(context) ? 0 : 180,
          ),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            color: selected
                ? c.primary.withValues(alpha: ink ? 1 : .105)
                : Colors.transparent,
          ),
          padding: const EdgeInsets.fromLTRB(3, 6, 3, 5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                  height: 26,
                  child: Center(
                      child: accent
                          ? DecoratedBox(
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color.lerp(
                                            c.primary, c.onPrimary, .20)!,
                                        c.primary
                                      ])),
                              child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 9, vertical: 3),
                                  child: Icon(Icons.auto_awesome_rounded,
                                      size: 20, color: c.onPrimary)))
                          : Icon(symbol, color: glyph, size: 23))),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.25,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: glyph,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
