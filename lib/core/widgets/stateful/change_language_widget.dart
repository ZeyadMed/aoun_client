import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_theme.dart';
import '../../theme/appearance_switcher.dart';

/// Compact pill that flips between Arabic and English with the circular
/// reveal (used on screens without the full settings card, e.g. login).
class ChangeLanguageWidget extends StatelessWidget {
  const ChangeLanguageWidget({super.key, this.onDark = false});

  /// Use light colors when placed on a dark/colored header.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final fg = onDark ? Colors.white : AppColors.textPrimary;

    return ThemeSwitcher(
      builder: (ctx) => Material(
        color: onDark
            ? Colors.white.withValues(alpha: 0.15)
            : AppColors.bgTertiary,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => AppearanceSwitcher.changeLanguage(
            ctx,
            Locale(isArabic ? 'en' : 'ar'),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.translate_rounded, size: 16.sp, color: fg),
                SizedBox(width: 6.w),
                Text(
                  isArabic ? 'English' : 'العربية',
                  style: AppTextTheme.captionBold.copyWith(color: fg),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
