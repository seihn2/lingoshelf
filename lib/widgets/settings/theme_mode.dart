import 'package:lingoshelf/l10n/generated/L10n.dart';
import 'package:lingoshelf/utils/theme_mode_to_string.dart';
import 'package:lingoshelf/config/shared_preference_provider.dart';
import 'package:flutter/material.dart';

class ChangeThemeMode extends StatefulWidget {
  const ChangeThemeMode({super.key});

  @override
  ChangeThemeModeState createState() => ChangeThemeModeState();
}

class ChangeThemeModeState extends State<ChangeThemeMode> {
  late String _themeMode;

  @override
  void initState() {
    super.initState();
    _themeMode = themeModeToString(Prefs().themeMode);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final colors = Theme.of(context).colorScheme;
    final modes = [
      ('auto', l10n.settingsSystemMode, Icons.brightness_auto_outlined),
      ('dark', l10n.settingsDarkMode, Icons.dark_mode_outlined),
      ('light', l10n.settingsLightMode, Icons.light_mode_outlined),
    ];
    return Material(
      color: Color.alphaBlend(
        colors.primary.withValues(alpha: .075),
        colors.surfaceContainer,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final (mode, label, icon) in modes)
              Expanded(
                child: Semantics(
                  selected: mode == _themeMode,
                  button: true,
                  child: Material(
                    color: mode == _themeMode
                        ? colors.surfaceContainer
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        Prefs().saveThemeModeToPrefs(mode);
                        setState(() => _themeMode = mode);
                      },
                      child: SizedBox(
                        height: 46,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (MediaQuery.textScalerOf(context)
                                        .scale(14) <=
                                    20) ...[
                                  Icon(
                                    icon,
                                    size: 17,
                                    color: mode == _themeMode
                                        ? colors.primary
                                        : colors.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Text(
                                  label,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: mode == _themeMode
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: mode == _themeMode
                                        ? colors.primary
                                        : colors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
