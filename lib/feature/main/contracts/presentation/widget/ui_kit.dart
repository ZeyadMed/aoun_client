import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';

/// Shared presentation helpers for the contracts, statement and payment
/// screens (formatting, top bar, cards, chips and the installment timeline).

// ─── Formatting ──────────────────────────────────────────────────────────

String formatAmount(num value) => value
    .toStringAsFixed(value.truncateToDouble() == value ? 0 : 2)
    .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');

/// "1,200 ج.م" / "1,200 EGP".
String formatMoney(num value) => '${formatAmount(value)} ${'common.sar'.tr()}';

/// "5 مارس 2025" / "5 Mar 2025". Month names come from translations so
/// they follow the active language.
String formatDay(DateTime? d, {bool withYear = true}) {
  if (d == null) return '—';
  final m = 'contracts.months.m${d.month}'.tr();
  return withYear ? '${d.day} $m ${d.year}' : '${d.day} $m';
}

// ─── Installment status visuals ──────────────────────────────────────────

/// Visuals for an installment status. [name] is the enum value name
/// (paid / partial / late / upcoming), shared by the contract and statement
/// installment enums.
class InstallmentVisual {
  const InstallmentVisual(this.color, this.bg, this.icon, this.label);

  final Color color;
  final Color bg;
  final IconData icon;
  final String label;

  factory InstallmentVisual.of(String name) {
    switch (name) {
      case 'paid':
        return InstallmentVisual(
          AppColors.success,
          AppColors.successLight,
          Icons.check_rounded,
          'statement.paid_status'.tr(),
        );
      case 'partial':
        return InstallmentVisual(
          AppColors.warning,
          AppColors.warningLight,
          Icons.timelapse_rounded,
          'statement.partial_status'.tr(),
        );
      case 'late':
        return InstallmentVisual(
          AppColors.error,
          AppColors.errorLight,
          Icons.priority_high_rounded,
          'statement.late_status'.tr(),
        );
      default:
        return InstallmentVisual(
          AppColors.mainAppColor,
          AppColors.mainLight,
          Icons.schedule_rounded,
          'statement.upcoming_status'.tr(),
        );
    }
  }
}

// ─── Top bar ─────────────────────────────────────────────────────────────

/// Ink header slab with rounded bottom corners: optional back button,
/// large white title, muted subtitle, trailing actions and an optional
/// [bottom] widget (e.g. a search field) inside the slab.
class PageTopBar extends StatelessWidget {
  const PageTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.showBack = false,
    this.onBack,
    this.trailing,
    this.bottom,
  });

  final String title;
  final String? subtitle;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? trailing;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Container(
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.only(bottom: 14.h),
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(32.r)),
        ),
        child: Stack(
          children: [
            PositionedDirectional(
              top: -90.h,
              end: -60.w,
              child: Container(
                width: 220.w,
                height: 220.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.mainAppColor.withValues(alpha: 0.6),
                      AppColors.mainAppColor.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                18.w,
                MediaQuery.of(context).padding.top + 10.h,
                18.w,
                20.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (showBack) ...[
                        RoundIconButton(
                          icon: Icons.arrow_back_ios_new_rounded,
                          onTap:
                              onBack ??
                              () => context.canPop()
                                  ? context.pop()
                                  : context.go('/home'),
                        ),
                        SizedBox(width: 12.w),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: AppTextTheme.h1.copyWith(
                                color: Colors.white,
                                height: 1.3,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (subtitle != null)
                              Text(
                                subtitle!,
                                style: AppTextTheme.caption.copyWith(
                                  color: AppColors.onInkMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      ?trailing,
                    ],
                  ),
                  if (bottom != null) ...[SizedBox(height: 16.h), bottom!],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Translucent circle button meant for the ink header.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({super.key, required this.icon, required this.onTap});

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

// ─── Cards & chips ───────────────────────────────────────────────────────

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({super.key, required this.child, this.padding, this.onTap});

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24.r);
    return Material(
      color: AppColors.bgSecondary,
      shape: RoundedRectangleBorder(borderRadius: radius),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(padding: padding ?? EdgeInsets.all(18.w), child: child),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.color,
    required this.bg,
    this.icon,
  });

  final String label;
  final Color color;
  final Color bg;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(30.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12.sp, color: color),
            SizedBox(width: 4.w),
          ],
          Text(label, style: AppTextTheme.captionBold.copyWith(color: color)),
        ],
      ),
    );
  }
}

/// Horizontal row of selectable pill chips.
class PillFilterBar extends StatelessWidget {
  const PillFilterBar({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelect,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: labels.length,
        separatorBuilder: (_, _) => SizedBox(width: 8.w),
        itemBuilder: (_, i) {
          final active = i == selected;
          return GestureDetector(
            onTap: () => onSelect(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.center,
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              decoration: BoxDecoration(
                color: active ? AppColors.ink : AppColors.bgSecondary,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (active) ...[
                    Container(
                      width: 6.w,
                      height: 6.w,
                      decoration: BoxDecoration(
                        color: AppColors.highlight,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 6.w),
                  ],
                  Text(
                    labels[i],
                    style: AppTextTheme.captionBold.copyWith(
                      color: active ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Thin rounded progress bar.
class SoftProgressBar extends StatelessWidget {
  const SoftProgressBar({
    super.key,
    required this.value,
    required this.color,
    this.track,
    this.height,
  });

  final double value;
  final Color color;
  final Color? track;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20.r),
      child: LinearProgressIndicator(
        value: value.clamp(0, 1).toDouble(),
        minHeight: height ?? 6.h,
        backgroundColor: track ?? AppColors.bgTertiary,
        valueColor: AlwaysStoppedAnimation(color),
      ),
    );
  }
}

// ─── Hero summary ────────────────────────────────────────────────────────

class HeroStat {
  const HeroStat(this.label, this.value);
  final String label;
  final String value;
}

/// Ink card with a headline value, a saffron progress bar and a stats row.
class HeroSummaryCard extends StatelessWidget {
  const HeroSummaryCard({
    super.key,
    required this.label,
    required this.value,
    required this.stats,
    this.progress,
    this.progressLabel,
    this.badge,
  });

  final String label;
  final String value;
  final List<HeroStat> stats;
  final double? progress;
  final String? progressLabel;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(28.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff17152B).withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            top: -70.h,
            end: -60.w,
            child: Container(
              width: 180.w,
              height: 180.w,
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: AppTextTheme.caption.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ),
                  ?badge,
                ],
              ),
              SizedBox(height: 4.h),
              Text(
                value,
                style: AppTextTheme.display2.copyWith(
                  color: Colors.white,
                  height: 1.3,
                ),
              ),
              if (progress != null) ...[
                SizedBox(height: 14.h),
                SoftProgressBar(
                  value: progress!,
                  color: AppColors.highlight,
                  track: Colors.white.withValues(alpha: 0.14),
                  height: 8.h,
                ),
                if (progressLabel != null) ...[
                  SizedBox(height: 6.h),
                  Text(
                    progressLabel!,
                    style: AppTextTheme.caption.copyWith(color: Colors.white70),
                  ),
                ],
              ],
              if (stats.isNotEmpty) ...[
                SizedBox(height: 16.h),
                Container(
                  padding: EdgeInsets.symmetric(vertical: 10.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(18.r),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Row(
                    children: [
                      for (var i = 0; i < stats.length; i++) ...[
                        if (i > 0)
                          Container(
                            width: 1,
                            height: 28.h,
                            color: Colors.white.withValues(alpha: 0.12),
                          ),
                        Expanded(
                          child: Column(
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  stats[i].value,
                                  style: AppTextTheme.body2.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                stats[i].label,
                                style: AppTextTheme.caption.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Label/value row used inside detail cards.
class DetailRow extends StatelessWidget {
  const DetailRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.icon,
    this.showDivider = true,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final IconData? icon;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18.sp, color: AppColors.textHint),
                SizedBox(width: 10.w),
              ],
              Expanded(
                child: Text(
                  label,
                  style: AppTextTheme.body2.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Text(
                value,
                style: AppTextTheme.body2.copyWith(
                  color: valueColor ?? AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        if (showDivider) Divider(height: 1, color: AppColors.border),
      ],
    );
  }
}

// ─── Timeline ────────────────────────────────────────────────────────────

/// One installment in a vertical timeline: a status dot on a connecting
/// line, then a card with the sequence, date, amount and status chip.
class InstallmentTimelineTile extends StatelessWidget {
  const InstallmentTimelineTile({
    super.key,
    required this.visual,
    required this.title,
    required this.date,
    required this.amount,
    this.isFirst = false,
    this.isLast = false,
    this.footer,
  });

  final InstallmentVisual visual;
  final String title;
  final String date;
  final String amount;
  final bool isFirst;
  final bool isLast;

  /// Optional extra content under the main row (e.g. paid/remaining).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final lineColor = AppColors.border;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 34.w,
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: 2,
                    color: isFirst ? Colors.transparent : lineColor,
                  ),
                ),
                Container(
                  width: 26.w,
                  height: 26.w,
                  decoration: BoxDecoration(
                    color: visual.color,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.bgPrimary, width: 3),
                  ),
                  child: Icon(visual.icon, size: 13.sp, color: Colors.white),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: isLast ? Colors.transparent : lineColor,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 6.h),
              child: Container(
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: AppColors.bgSecondary,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: AppTextTheme.body2.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(date, style: AppTextTheme.caption),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              amount,
                              style: AppTextTheme.body2.copyWith(
                                color: visual.color,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            StatusChip(
                              label: visual.label,
                              color: visual.color,
                              bg: visual.bg,
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (footer != null) ...[SizedBox(height: 10.h), footer!],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Centered icon + title + subtitle for empty / error states.
class SoftEmptyState extends StatelessWidget {
  const SoftEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.color,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? color;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.mainAppColor;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Transform.rotate(
            angle: -0.08,
            child: Container(
              width: 96.w,
              height: 96.w,
              decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius: BorderRadius.circular(30.r),
                boxShadow: [
                  BoxShadow(
                    color: c.withValues(alpha: 0.25),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(
                icon,
                color: color ?? AppColors.highlight,
                size: 40.sp,
              ),
            ),
          ),
          SizedBox(height: 20.h),
          Text(title, style: AppTextTheme.h3, textAlign: TextAlign.center),
          if (subtitle != null) ...[
            SizedBox(height: 6.h),
            Text(
              subtitle!,
              style: AppTextTheme.caption,
              textAlign: TextAlign.center,
            ),
          ],
          if (action != null) ...[SizedBox(height: 16.h), action!],
        ],
      ),
    );
  }
}
