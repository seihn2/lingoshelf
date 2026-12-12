import 'package:lingoshelf/config/shared_preference_provider.dart';
import 'package:chinese_font_library/chinese_font_library.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';

ThemeData colorSchema(
  Prefs prefsNotifier,
  BuildContext context,
  Brightness brightness,
) {
  brightness = prefsNotifier.eInkMode
      ? Brightness.light
      : switch (prefsNotifier.themeMode) {
          ThemeMode.light => Brightness.light,
          ThemeMode.dark => Brightness.dark,
          ThemeMode.system => MediaQuery.platformBrightnessOf(context),
        };
  Color seedColor = prefsNotifier.themeColor;
  final isDark = brightness == Brightness.dark;
  final isEinkMode = prefsNotifier.eInkMode;

  final lightGropedBackground = const Color(0xFFF7F7FC);
  final darkGropedBackground =
      prefsNotifier.trueDarkMode ? Color(0xFF000000) : Color(0xFF13131C);
  final gropedBackgroundColor = isEinkMode
      ? Colors.white
      : isDark
          ? darkGropedBackground
          : lightGropedBackground;

  final palette = isEinkMode
      ? const ColorScheme.light(
          primary: Colors.black,
          onPrimary: Colors.white,
          primaryContainer: Colors.grey,
          onPrimaryContainer: Colors.black,
          secondary: Colors.grey,
          onSecondary: Colors.white,
          secondaryContainer: Colors.black12,
          onSecondaryContainer: Colors.black,
          surface: Colors.white,
          onSurface: Colors.black,
        )
      : switch (brightness) {
          Brightness.light => ColorScheme.fromSeed(
              seedColor: seedColor,
              brightness: Brightness.light,
              surfaceContainer: Color(0xFFFFFFFF),
              surface: lightGropedBackground,
            ),
          Brightness.dark => ColorScheme.fromSeed(
              seedColor: seedColor,
              brightness: Brightness.dark,
              surfaceContainer: Color(0xFF20202D),
              surface: darkGropedBackground,
            ),
        };

  final colorScheme = isEinkMode
      ? palette
      : palette.copyWith(
          primary: seedColor.toARGB32() == 0xFF7050CA
              ? (isDark ? const Color(0xFFC4B5FF) : const Color(0xFF6242C7))
              : palette.primary,
          onSurface: isDark ? const Color(0xFFF5F2FB) : const Color(0xFF211F36),
          onSurfaceVariant:
              isDark ? const Color(0xFFC5C3D6) : const Color(0xFF66647A),
          outlineVariant:
              isDark ? const Color(0xFF393747) : const Color(0xFFE4E3F0),
        );
  ThemeData themeData = isEinkMode
      ? FlexThemeData.light(
          useMaterial3: true,
          swapLegacyOnMaterial3: true,
          colorScheme: colorScheme,
        )
      : switch (brightness) {
          Brightness.light => FlexThemeData.light(
              useMaterial3: true,
              swapLegacyOnMaterial3: true,
              colorScheme: colorScheme,
            ),
          Brightness.dark => FlexThemeData.dark(
              useMaterial3: true,
              swapLegacyOnMaterial3: true,
              darkIsTrueBlack: prefsNotifier.trueDarkMode,
              colorScheme: colorScheme,
            ),
        };

  return themeData
      .copyWith(
        colorScheme: colorScheme,
        primaryColor: colorScheme.primary,
        dividerTheme: DividerThemeData(
          color: isEinkMode ? Colors.black : colorScheme.outlineVariant,
          thickness: isEinkMode ? 1 : .7,
        ),
        appBarTheme: themeData.appBarTheme.copyWith(
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          surfaceTintColor: Colors.transparent,
          backgroundColor: gropedBackgroundColor,
          foregroundColor: colorScheme.onSurface,
          titleTextStyle: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            letterSpacing: -.4,
            color: colorScheme.onSurface,
          ),
        ),
        listTileTheme: themeData.listTileTheme.copyWith(
          iconColor: colorScheme.onSurfaceVariant,
          minLeadingWidth: 32,
          horizontalTitleGap: 12,
          titleTextStyle: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          subtitleTextStyle: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 13,
            height: 1.45,
          ),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(
            splashFactory: isEinkMode ? NoSplash.splashFactory : null,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        switchTheme: SwitchThemeData(
          trackOutlineColor: WidgetStatePropertyAll(
            isEinkMode ? Colors.black : Colors.transparent,
          ),
          trackColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? null
                : states.contains(WidgetState.selected)
                    ? colorScheme.primary
                    : isEinkMode
                        ? Colors.white
                        : colorScheme.outlineVariant,
          ),
          thumbColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? null
                : states.contains(WidgetState.selected)
                    ? colorScheme.onPrimary
                    : isEinkMode
                        ? Colors.black
                        : Colors.white,
          ),
        ),
        chipTheme: themeData.chipTheme.copyWith(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: colorScheme.surfaceContainer,
          selectedColor: colorScheme.primaryContainer,
          side: BorderSide(
            color: isEinkMode ? Colors.black : colorScheme.outlineVariant,
          ),
        ),
        popupMenuTheme: PopupMenuThemeData(
          shadowColor: colorScheme.shadow.withValues(alpha: .24),
          surfaceTintColor: Colors.transparent,
          color: colorScheme.surfaceContainer,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        menuTheme: MenuThemeData(
          style: MenuStyle(
            shadowColor: WidgetStatePropertyAll(
              colorScheme.shadow.withValues(alpha: .24),
            ),
            elevation: const WidgetStatePropertyAll(5),
            surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
            backgroundColor: WidgetStatePropertyAll(
              colorScheme.surfaceContainer,
            ),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            minimumSize: const Size(48, 46),
          ),
        ),
        sliderTheme: const SliderThemeData(year2023: false),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          year2023: false,
        ),
        scaffoldBackgroundColor: gropedBackgroundColor,
        bottomSheetTheme: BottomSheetThemeData(
          modalBackgroundColor: colorScheme.surfaceContainer,
          backgroundColor: colorScheme.surfaceContainer,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(27)),
          ),
        ),
        drawerTheme: DrawerThemeData().copyWith(
          backgroundColor: gropedBackgroundColor,
        ),
        dialogTheme: DialogThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          backgroundColor: colorScheme.surfaceContainer,
        ),
        // #986: strip Material motion on e-ink to avoid ghosting / extra refreshes
        splashFactory: isEinkMode ? NoSplash.splashFactory : null,
        highlightColor: isEinkMode ? Colors.transparent : null,
        pageTransitionsTheme: isEinkMode
            ? PageTransitionsTheme(
                builders: {
                  for (final platform in TargetPlatform.values)
                    platform: const _NoAnimationPageTransitionsBuilder(),
                },
              )
            : themeData.pageTransitionsTheme,
      )
      .useSystemChineseFont(brightness);
}

class _NoAnimationPageTransitionsBuilder extends PageTransitionsBuilder {
  const _NoAnimationPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}
