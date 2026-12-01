import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/router/app_router.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../../../core/theme/appearance_switcher.dart';
import '../../../../../core/widgets/stateless/settings_kit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: 'settings.title'.tr(),
      subtitle: 'settings.subtitle'.tr(),
      children: [
        SectionLabel('settings.appearance'.tr()),
        const _ThemePicker(),
        SectionLabel('settings.language'.tr()),
        const _LanguagePicker(),
        SectionLabel('settings.more'.tr()),
        TileGroup(
          children: [
            SettingsTile(
              icon: Icons.shield_moon_rounded,
              tint: AppColors.accentTeal,
              title: 'privacy.title'.tr(),
              subtitle: 'privacy.tile_sub'.tr(),
              onTap: () => context.push(AppRouter.privacy),
            ),
            SettingsTile(
              icon: Icons.info_outline_rounded,
              tint: AppColors.highlight,
              title: 'profile.about'.tr(),
              subtitle: 'settings.about_sub'.tr(),
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'app_name'.tr(),
                applicationLegalese: 'settings.about_sub'.tr(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Two miniature screen previews; the selected one gets a violet ring.
class _ThemePicker extends StatelessWidget {
  const _ThemePicker();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ThemeOption(
            dark: false,
            label: 'settings.light'.tr(),
            selected: !AppColors.isDark,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _ThemeOption(
            dark: true,
            label: 'settings.dark'.tr(),
            selected: AppColors.isDark,
          ),
        ),
      ],
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.dark,
    required this.label,
    required this.selected,
  });

  final bool dark;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    // Fixed preview colors so each card always shows its own mode.
    final bg = dark ? const Color(0xff0D0C14) : const Color(0xffF6F4EF);
    final card = dark ? const Color(0xff17161F) : Colors.white;
    final line = dark ? const Color(0xff2E2C3D) : const Color(0xffE7E3DA);
    const accent = Color(0xff5B4BE8);

    return ThemeSwitcher(
      builder: (ctx) => GestureDetector(
        onTap: () {
          if (selected) return;
          HapticFeedback.mediumImpact();
          AppearanceSwitcher.toggleTheme(ctx);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: AppColors.bgSecondary,
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(
              color: selected ? AppColors.mainAppColor : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 96.h,
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 30.h,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xff4B3CD6), Color(0xff221A80)],
                        ),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      height: 18.h,
                      decoration: BoxDecoration(
                        color: card,
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Container(width: 26.w, height: 5.h, color: line),
                        const Spacer(),
                        Container(
                          width: 8.w,
                          height: 8.w,
                          decoration: const BoxDecoration(
                            color: accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
              Row(
                children: [
                  Icon(
                    dark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    size: 16.sp,
                    color: selected
                        ? AppColors.mainAppColor
                        : AppColors.textSecondary,
                  ),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: Text(
                      label,
                      style: AppTextTheme.body2.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  _Radio(selected: selected),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker();

  @override
  Widget build(BuildContext context) {
    final current = context.locale.languageCode;
    final options = [
      ('ar', 'ع', 'settings.arabic'.tr()),
      ('en', 'Aa', 'settings.english'.tr()),
    ];
    return TileGroup(
      children: [
        for (final (code, glyph, name) in options)
          ThemeSwitcher(
            builder: (ctx) {
              final selected = current == code;
              return InkWell(
                onTap: selected
                    ? null
                    : () {
                        HapticFeedback.selectionClick();
                        AppearanceSwitcher.changeLanguage(ctx, Locale(code));
                      },
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 12.h,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36.w,
                        height: 36.w,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.mainAppColor
                              : AppColors.bgTertiary,
                          borderRadius: BorderRadius.circular(11.r),
                        ),
                        child: Text(
                          glyph,
                          style: AppTextTheme.body2.copyWith(
                            fontWeight: FontWeight.bold,
                            color: selected
                                ? Colors.white
                                : AppColors.textSecondary,
                            height: 1.2,
                          ),
                        ),
                      ),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Text(
                          name,
                          style: AppTextTheme.body2.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      _Radio(selected: selected),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AppColors.mainAppColor : Colors.transparent,
        border: Border.all(
          color: selected ? AppColors.mainAppColor : AppColors.borderDark,
          width: 2,
        ),
      ),
      child: selected
          ? Icon(Icons.check_rounded, size: 13.sp, color: Colors.white)
          : null,
    );
  }
}
