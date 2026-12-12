import 'package:lingoshelf/widgets/common/shelf_design.dart';
import 'package:lingoshelf/config/shared_preference_provider.dart';
import 'package:lingoshelf/l10n/generated/L10n.dart';
import 'package:lingoshelf/providers/sync.dart';
import 'package:lingoshelf/utils/webdav/test_webdav.dart';
import 'package:lingoshelf/widgets/settings/settings_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

AbstractSettingsTile webdavSwitch(
  BuildContext context,
  Function setState,
  WidgetRef ref, {
  bool onHome = false,
}) {
  final title = Text(L10n.of(context).settingsSyncEnableWebdav);
  final enabled = Prefs().webdavStatus;
  Future<void> toggle(bool value) async {
    setState(() {
      Prefs().saveWebdavStatus(value);
    });
    if (value) {
      final result = await testEnableWebdav();
      if (!context.mounted) return;
      if (!result) {
        setState(() {
          Prefs().saveWebdavStatus(!value);
        });
      } else {
        Sync().init();
        chooseDirection(ref);
      }
    }
  }

  if (onHome) {
    return CustomSettingsTile(
      child: SwitchListTile(
        secondary: const ShelfGlyph(
          Icons.cloud_sync_outlined,
          tint: Color(0xff326b9a),
        ),
        title: FittedBox(
          alignment: AlignmentDirectional.centerStart,
          fit: BoxFit.scaleDown,
          child: title,
        ),
        value: enabled,
        onChanged: toggle,
      ),
    );
  }
  return SettingsTile.switchTile(
    leading: const Icon(Icons.cloud_sync_outlined),
    initialValue: enabled,
    onToggle: toggle,
    title: title,
  );
}
