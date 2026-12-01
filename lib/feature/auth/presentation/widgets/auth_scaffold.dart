import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/stateful/change_language_widget.dart';

/// Shared layout for every auth screen: a dark ink slab holding the top bar
/// (back button or brand mark + language pill) and the title, and a paper
/// sheet with rounded top corners holding the form.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.onBack,
    this.icon,
    this.header,
    this.footer,
    this.scrollable = true,
  });

  final String title;
  final String? subtitle;

  /// Shows a back button instead of the brand mark when set.
  final VoidCallback? onBack;

  /// Optional icon tile shown above the title.
  final IconData? icon;

  /// Optional widget between the top bar and the title (e.g. step progress).
  final Widget? header;

  /// Pinned to the bottom of the screen (e.g. "no account? register").
  final Widget? footer;

  final bool scrollable;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null) ...[header!, SizedBox(height: 22.h)],
        child,
      ],
    );

    // Ink top slab with the title, and a paper sheet that rises over it.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.ink,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                PositionedDirectional(
                  top: -110.h,
                  end: -80.w,
                  child: Container(
                    width: 280.w,
                    height: 280.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.mainAppColor.withValues(alpha: 0.7),
                          AppColors.mainAppColor.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  bottom: -50.h,
                  start: -40.w,
                  child: Container(
                    width: 120.w,
                    height: 120.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.highlight.withValues(alpha: 0.3),
                        width: 12,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, top + 8.h, 20.w, 30.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (onBack != null)
                            _CircleButton(
                              icon: Icons.arrow_back_ios_new_rounded,
                              onTap: onBack!,
                            )
                          else
                            const _BrandMark(),
                          const Spacer(),
                          const ChangeLanguageWidget(onDark: true),
                        ],
                      ),
                      SizedBox(height: 26.h),
                      if (icon != null) ...[
                        Container(
                          width: 54.w,
                          height: 54.w,
                          decoration: BoxDecoration(
                            color: AppColors.highlight,
                            borderRadius: BorderRadius.circular(18.r),
                          ),
                          child: Icon(
                            icon,
                            color: const Color(0xff17152B),
                            size: 26.sp,
                          ),
                        ),
                        SizedBox(height: 16.h),
                      ],
                      Text(
                        title,
                        style: AppTextTheme.display2.copyWith(
                          color: Colors.white,
                          height: 1.25,
                        ),
                      ),
                      if (subtitle != null) ...[
                        SizedBox(height: 6.h),
                        Text(
                          subtitle!,
                          style: AppTextTheme.body2.copyWith(
                            color: AppColors.onInkMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            Expanded(
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.bgPrimary,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(34.r),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    children: [
                      Expanded(
                        child: scrollable
                            ? SingleChildScrollView(
                                padding: EdgeInsets.fromLTRB(
                                  22.w,
                                  28.h,
                                  22.w,
                                  20.h,
                                ),
                                child: body,
                              )
                            : Padding(
                                padding: EdgeInsets.fromLTRB(
                                  22.w,
                                  28.h,
                                  22.w,
                                  0,
                                ),
                                child: body,
                              ),
                      ),
                      if (footer != null)
                        Padding(
                          padding: EdgeInsets.fromLTRB(22.w, 0, 22.w, 12.h),
                          child: footer,
                        ),
                    ],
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

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38.w,
          height: 38.w,
          decoration: BoxDecoration(
            color: AppColors.highlight,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Icon(
            Icons.account_balance_wallet_rounded,
            color: const Color(0xff17152B),
            size: 20.sp,
          ),
        ),
        SizedBox(width: 10.w),
        Text(
          'app_name'.tr(),
          style: AppTextTheme.h4.copyWith(color: Colors.white),
        ),
      ],
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.1),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42.w,
          height: 42.w,
          child: Icon(icon, size: 18.sp, color: Colors.white),
        ),
      ),
    );
  }
}

/// "Question? Action" line used at the bottom of auth screens.
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.question,
    required this.action,
    required this.onTap,
  });

  final String question;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(question, style: AppTextTheme.caption),
        TextButton(
          onPressed: onTap,
          child: Text(
            action,
            style: AppTextTheme.captionBold.copyWith(
              color: AppColors.mainAppColor,
            ),
          ),
        ),
      ],
    );
  }
}
