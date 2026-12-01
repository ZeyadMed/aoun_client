import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_theme.dart';
import '../../../core/widgets/stateful/change_language_widget.dart';

class _OnboardPage {
  const _OnboardPage({
    required this.title,
    required this.body,
    required this.icon,
    required this.chips,
    required this.color,
    required this.soft,
  });

  final String title;
  final String body;
  final IconData icon;

  /// Small floating icons around the main illustration.
  final List<IconData> chips;
  final Color Function() color;
  final Color Function() soft;
}

final _pages = <_OnboardPage>[
  _OnboardPage(
    title: 'onboarding.p1_title',
    body: 'onboarding.p1_body',
    icon: Icons.shopping_bag_rounded,
    chips: [Icons.chair_rounded, Icons.phone_iphone_rounded, Icons.tv_rounded],
    color: () => AppColors.mainAppColor,
    soft: () => AppColors.mainLight,
  ),
  _OnboardPage(
    title: 'onboarding.p2_title',
    body: 'onboarding.p2_body',
    icon: Icons.description_rounded,
    chips: [
      Icons.pie_chart_rounded,
      Icons.event_rounded,
      Icons.done_all_rounded,
    ],
    color: () => AppColors.accentTeal,
    soft: () => AppColors.tealLight,
  ),
  _OnboardPage(
    title: 'onboarding.p3_title',
    body: 'onboarding.p3_body',
    icon: Icons.account_balance_wallet_rounded,
    chips: [
      Icons.credit_card_rounded,
      Icons.receipt_long_rounded,
      Icons.percent_rounded,
    ],
    color: () => AppColors.accentPurple,
    soft: () => AppColors.purpleLight,
  ),
  _OnboardPage(
    title: 'onboarding.p4_title',
    body: 'onboarding.p4_body',
    icon: Icons.notifications_active_rounded,
    chips: [Icons.chat_rounded, Icons.alarm_rounded, Icons.verified_rounded],
    color: () => AppColors.warning,
    soft: () => AppColors.warningLight,
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _ctrl = PageController();
  int _page = 0;

  bool get _isLast => _page == _pages.length - 1;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_isLast) {
      _finish();
      return;
    }
    _ctrl.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }

  void _finish() {
    if (!mounted) return;
    context.go(AppRouter.login);
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_page];

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 8.w, 0),
              child: Row(
                children: [
                  const ChangeLanguageWidget(),
                  const Spacer(),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _isLast ? 0 : 1,
                    child: TextButton(
                      onPressed: _isLast ? null : _finish,
                      child: Text(
                        'onboarding.skip'.tr(),
                        style: AppTextTheme.captionBold.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _ctrl,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => _PageBody(page: _pages[i]),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 24.h),
              child: Row(
                children: [
                  // Step counter + bars
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '0${_page + 1} / 0${_pages.length}',
                          textDirection: TextDirection.ltr,
                          style: AppTextTheme.captionBold.copyWith(
                            color: page.color(),
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Row(
                          children: List.generate(
                            _pages.length,
                            (i) => AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: i == _page ? 28.w : 10.w,
                              height: 4.h,
                              margin: EdgeInsetsDirectional.only(end: 4.w),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4.r),
                                color: i <= _page
                                    ? page.color()
                                    : AppColors.border,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _NextButton(
                    progress: (_page + 1) / _pages.length,
                    color: page.color(),
                    isLast: _isLast,
                    onTap: _next,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageBody extends StatelessWidget {
  const _PageBody({required this.page});

  final _OnboardPage page;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Center(child: _Illustration(page: page)),
          ),
          Text(page.title.tr(), style: AppTextTheme.h1.copyWith(height: 1.3)),
          SizedBox(height: 12.h),
          Text(
            page.body.tr(),
            style: AppTextTheme.body2.copyWith(
              color: AppColors.textSecondary,
              height: 1.8,
            ),
          ),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }
}

/// Concentric rings with the page icon in the middle and small icon chips
/// orbiting around it.
class _Illustration extends StatelessWidget {
  const _Illustration({required this.page});

  final _OnboardPage page;

  @override
  Widget build(BuildContext context) {
    final size = 280.w;
    final color = page.color();
    final soft = page.soft();

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(shape: BoxShape.circle, color: soft),
          ),
          Container(
            width: size * 0.68,
            height: size * 0.68,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.bgSecondary.withValues(alpha: 0.6),
            ),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.7, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: Container(
              width: size * 0.38,
              height: size * 0.38,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32.r),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [color.withValues(alpha: 0.85), color],
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.35),
                    blurRadius: 30,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Icon(page.icon, color: Colors.white, size: 52.sp),
            ),
          ),
          for (var i = 0; i < page.chips.length; i++)
            _orbitChip(page.chips[i], i, size, color),
        ],
      ),
    );
  }

  Widget _orbitChip(IconData icon, int i, double size, Color color) {
    final angle = -math.pi / 2 + i * (2 * math.pi / 3) + math.pi / 6;
    final r = size * 0.42;
    return Transform.translate(
      offset: Offset(math.cos(angle) * r, math.sin(angle) * r),
      child: Container(
        width: 50.w,
        height: 50.w,
        decoration: BoxDecoration(
          color: AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Icon(icon, color: color, size: 22.sp),
      ),
    );
  }
}

/// Round "next" button with a progress ring that fills up per page.
class _NextButton extends StatelessWidget {
  const _NextButton({
    required this.progress,
    required this.color,
    required this.isLast,
    required this.onTap,
  });

  final double progress;
  final Color color;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = 68.w;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: isLast ? 150.w : size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (!isLast)
              SizedBox(
                width: size,
                height: size,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: progress),
                  duration: const Duration(milliseconds: 400),
                  builder: (_, v, _) => CircularProgressIndicator(
                    value: v,
                    strokeWidth: 3,
                    color: color,
                    backgroundColor: AppColors.border,
                  ),
                ),
              ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: isLast ? 150.w : size - 14.w,
              height: size - 14.w,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(40.r),
              ),
              alignment: Alignment.center,
              child: isLast
                  ? Text(
                      'onboarding.start'.tr(),
                      style: AppTextTheme.button,
                      maxLines: 1,
                    )
                  : Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 24.sp,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
