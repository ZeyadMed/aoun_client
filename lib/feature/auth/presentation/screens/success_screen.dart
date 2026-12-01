import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../widgets/auth_primary_button.dart';

class SuccessScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final String buttonLabel;
  final String nextRoute;

  const SuccessScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.nextRoute,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            children: [
              const Spacer(),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.6, end: 1),
                duration: const Duration(milliseconds: 600),
                curve: Curves.elasticOut,
                builder: (_, v, child) =>
                    Transform.scale(scale: v, child: child),
                child: Container(
                  width: 150.w,
                  height: 150.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.highlight.withValues(alpha: 0.14),
                    border: Border.all(
                      color: AppColors.highlight.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: 96.w,
                      height: 96.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.highlight,
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        color: const Color(0xff17152B),
                        size: 52.sp,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 28.h),
              Text(
                title.tr(),
                style: AppTextTheme.display2.copyWith(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              if (subtitle.isNotEmpty) ...[
                SizedBox(height: 10.h),
                Text(
                  subtitle.tr(),
                  textAlign: TextAlign.center,
                  style: AppTextTheme.body2.copyWith(
                    color: AppColors.onInkMuted,
                    height: 1.7,
                  ),
                ),
              ],
              const Spacer(),
              AuthPrimaryButton(
                label: buttonLabel.tr(),
                onPressed: () => context.go(nextRoute),
                trailingIcon: Icons.arrow_forward_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
