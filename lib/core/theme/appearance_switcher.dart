import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_theme.dart';
import 'theme_mode_controller.dart';

/// Theme and language switching with the animated_theme_switcher circular
/// reveal. [context] must be a context below a [ThemeSwitcher] (the reveal
/// starts from that widget's center).
abstract final class AppearanceSwitcher {
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static void toggleTheme(BuildContext context) {
    final toDark = !isDark(context);
    final theme = AppThemeData.build(
      dark: toDark,
      languageCode: context.locale.languageCode,
    );
    ThemeSwitcher.of(context).changeTheme(theme: theme, isReversed: !toDark);
    ThemeModeController.setDark(toDark);
  }

  static void changeLanguage(BuildContext context, Locale locale) {
    final easy = EasyLocalization.of(context)!;
    if (easy.currentLocale == locale) return;

    final model = ThemeModelInheritedNotifier.of(context);
    if (model.controller.isAnimating) return;

    final theme = AppThemeData.build(
      dark: AppColors.isDark,
      languageCode: locale.languageCode,
    );

    // The package screenshots the current screen and notifies before the
    // reveal starts; switch the locale right then so the circle uncovers
    // the new language.
    final oldImage = model.image;
    void onModelChanged() {
      if (identical(model.image, oldImage)) return;
      model.removeListener(onModelChanged);
      easy.setLocale(locale);
    }

    model.addListener(onModelChanged);
    ThemeSwitcher.of(context).changeTheme(theme: theme);
  }
}
