import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_theme.dart';
import '../../theme/appearance_switcher.dart';

/// Settings card with the language selector and the dark mode switch.
/// Both play the circular reveal from the control that was tapped.
class AppearanceSettingsCard extends StatelessWidget {
  const AppearanceSettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.border),
      ),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 8.h, bottom: 4.h),
            child: Text('settings.title'.tr(), style: AppTextTheme.h4),
          ),
          _SettingRow(
            icon: Icons.translate_rounded,
            color: AppColors.mainAppColor,
            bg: AppColors.mainLight,
            title: 'settings.language'.tr(),
            trailing: const _LanguageSegment(),
          ),
          Divider(height: 1, color: AppColors.border),
          _SettingRow(
            icon: AppColors.isDark
                ? Icons.dark_mode_rounded
                : Icons.light_mode_rounded,
            color: AppColors.accentPurple,
            bg: AppColors.purpleLight,
            title: 'settings.dark_mode'.tr(),
            subtitle: 'settings.dark_mode_sub'.tr(),
            trailing: ThemeSwitcher(
              builder: (ctx) => Switch(
                value: AppColors.isDark,
                onChanged: (_) => AppearanceSwitcher.toggleTheme(ctx),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.color,
    required this.bg,
    required this.title,
    required this.trailing,
    this.subtitle,
  });

  final IconData icon;
  final Color color;
  final Color bg;
  final String title;
  final String? subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: color, size: 20.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextTheme.body2),
                if (subtitle != null)
                  Text(subtitle!, style: AppTextTheme.caption),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _LanguageSegment extends StatelessWidget {
  const _LanguageSegment();

  @override
  Widget build(BuildContext context) {
    final current = context.locale.languageCode;
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppColors.bgTertiary,
        borderRadius: BorderRadius.circular(30.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (code, label) in [('ar', 'ع'), ('en', 'EN')])
            ThemeSwitcher(
              builder: (ctx) {
                final selected = current == code;
                return GestureDetector(
                  onTap: () =>
                      AppearanceSwitcher.changeLanguage(ctx, Locale(code)),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.mainAppColor
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(30.r),
                    ),
                    child: Text(
                      label,
                      style: AppTextTheme.captionBold.copyWith(
                        color: selected
                            ? Colors.white
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
