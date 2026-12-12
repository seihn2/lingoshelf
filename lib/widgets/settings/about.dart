import 'package:lingoshelf/widgets/common/shelf_design.dart';

import 'dart:async';

import 'package:lingoshelf/config/shared_preference_provider.dart';
import 'package:lingoshelf/l10n/generated/L10n.dart';
import 'package:lingoshelf/main.dart';
import 'package:lingoshelf/page/settings_page/developer/developer_options_page.dart';
import 'package:lingoshelf/utils/env_var.dart';
import 'package:lingoshelf/utils/toast/common.dart';
import 'package:lingoshelf/widgets/settings/link_icon.dart';
import 'package:lingoshelf/utils/check_update.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsx_plus/iconsx_plus.dart';
import 'package:pubspec_parse/pubspec_parse.dart';
import 'package:url_launcher/url_launcher.dart';

class About extends StatefulWidget {
  const About({super.key, this.leadingColor = false});
  final bool leadingColor;

  @override
  State<About> createState() => _AboutState();
}

class _AboutState extends State<About> {
  String version = '';

  @override
  void initState() {
    super.initState();
    initData();
  }

  Future<void> initData() async {}

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(L10n.of(context).appAbout),
      leading: widget.leadingColor
          ? Icon(
              Icons.info_outline,
              color: Theme.of(context).colorScheme.primary,
            )
          : const ShelfGlyph(Icons.info_outline_rounded),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: () => openAboutDialog(),
    );
  }
}

const int _developerUnlockTapThreshold = 7;
int _developerUnlockTapCount = 0;
Timer? _developerUnlockResetTimer;

void _handleDeveloperUnlockTap(BuildContext context) {
  _developerUnlockTapCount++;
  _developerUnlockResetTimer?.cancel();
  _developerUnlockResetTimer = Timer(
    const Duration(seconds: 2),
    () => _developerUnlockTapCount = 0,
  );

  final alreadyEnabled = Prefs().developerOptionsEnabled;
  if (_developerUnlockTapCount < _developerUnlockTapThreshold) {
    return;
  }

  _developerUnlockTapCount = 0;
  if (!alreadyEnabled) {
    Prefs().developerOptionsEnabled = true;
    AnxToast.show('Developer options enabled');
  }

  final navigator = Navigator.of(context, rootNavigator: true);
  if (navigator.canPop()) {
    navigator.pop();
  }
  Future.microtask(_openDeveloperOptionsPage);
}

void _openDeveloperOptionsPage() {
  final BuildContext? navContext = navigatorKey.currentContext;
  if (navContext == null) return;
  Navigator.of(navContext).push(
    CupertinoPageRoute(
      fullscreenDialog: false,
      builder: (context) => const DeveloperOptionsPage(),
    ),
  );
}

Future<void> openAboutDialog() async {
  final pubspecContent = await rootBundle.loadString('pubspec.yaml');
  final pubspec = Pubspec.parse(pubspecContent);
  final version = pubspec.version.toString();

  showDialog(
    context: navigatorKey.currentContext!,
    builder: (BuildContext context) {
      return AlertDialog(
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500, minWidth: 300),
          child: SingleChildScrollView(
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 0, 0, 5),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        L10n.of(context).appName,
                        style: TextStyle(
                          fontSize: 50,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    title: Text(L10n.of(context).appVersion),
                    subtitle: Text(version + (kDebugMode ? ' (debug)' : '')),
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: version));
                      AnxToast.show(L10n.of(context).notesPageCopied);
                      _handleDeveloperUnlockTap(context);
                    },
                  ),
                  if (EnvVar.enableCheckUpdate)
                    ListTile(
                      title: Text(L10n.of(context).aboutCheckForUpdates),
                      onTap: () => checkUpdate(true),
                    ),
                  ListTile(
                    title: Text(L10n.of(context).appLicense),
                    onTap: () {
                      showLicensePage(
                        context: context,
                        applicationName: L10n.of(context).appName,
                        applicationVersion: version,
                      );
                    },
                  ),
                  ListTile(
                    title: Text(L10n.of(context).appAuthor),
                    onTap: () {
                      launchUrl(
                        Uri.parse(
                          'https://github.com/seihn2/lingoshelf/graphs/contributors',
                        ),
                        mode: LaunchMode.externalApplication,
                      );
                    },
                  ),
                  ListTile(
                    title: Text(L10n.of(context).aboutPrivacyPolicy),
                    onTap: () async {
                      launchUrl(
                        Uri.parse(
                          'https://github.com/seihn2/lingoshelf/blob/main/docs/privacy.md',
                        ),
                        mode: LaunchMode.externalApplication,
                      );
                    },
                  ),
                  ListTile(
                    title: Text(L10n.of(context).aboutTermsOfUse),
                    onTap: () async {
                      launchUrl(
                        Uri.parse(
                          'https://github.com/seihn2/lingoshelf/blob/main/docs/terms.md',
                        ),
                        mode: LaunchMode.externalApplication,
                      );
                    },
                  ),
                  ListTile(
                    title: Text(L10n.of(context).aboutHelp),
                    onTap: () async {
                      launchUrl(
                        Uri.parse(
                          'https://github.com/seihn2/lingoshelf/blob/main/docs/usage.md',
                        ),
                        mode: LaunchMode.externalApplication,
                      );
                    },
                  ),
                  const Divider(),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        linkIcon(
                          icon: Icon(
                            IonIcons.earth,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                          url: 'https://github.com/seihn2/lingoshelf/releases',
                          mode: LaunchMode.externalApplication,
                        ),
                        linkIcon(
                          icon: Icon(
                            IonIcons.logo_github,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                          url: 'https://github.com/seihn2/lingoshelf',
                          mode: LaunchMode.externalApplication,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
