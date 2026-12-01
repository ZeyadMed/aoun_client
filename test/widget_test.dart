import 'dart:convert';
import 'dart:io';

import 'package:aoun_client/core/theme/app_colors.dart';
import 'package:aoun_client/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

Set<String> _keys(Map<String, dynamic> m, [String prefix = '']) => {
  for (final e in m.entries)
    ...(e.value is Map<String, dynamic>
        ? _keys(e.value as Map<String, dynamic>, '$prefix${e.key}.')
        : {'$prefix${e.key}'}),
};

void main() {
  test('Arabic and English translation files have the same keys', () {
    Map<String, dynamic> load(String lang) =>
        jsonDecode(File('assets/translations/$lang.json').readAsStringSync())
            as Map<String, dynamic>;
    expect(_keys(load('en')), _keys(load('ar')));
  });

  test('language marker makes themes differ only by language', () {
    expect(const LocaleThemeMarker('ar'), const LocaleThemeMarker('ar'));
    expect(
      const LocaleThemeMarker('ar') == const LocaleThemeMarker('en'),
      isFalse,
    );
  });

  test('palette switches between light and dark', () {
    AppColors.isDark = false;
    final light = AppColors.bgPrimary;
    AppColors.isDark = true;
    final dark = AppColors.bgPrimary;
    AppColors.isDark = false;
    expect(light == dark, isFalse);
  });
}
