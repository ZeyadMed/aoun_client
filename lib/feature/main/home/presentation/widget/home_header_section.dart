import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:aoun_client/core/bloc/paginated_bloc/exports.dart';
import 'package:aoun_client/core/enum/status.dart';
import 'package:aoun_client/core/router/app_router.dart';
import 'package:aoun_client/core/theme/app_colors.dart';
import 'package:aoun_client/core/theme/app_text_theme.dart';
import 'package:aoun_client/core/theme/privacy_controller.dart';
import 'package:aoun_client/core/widgets/stateless/client_photo.dart';
import 'package:aoun_client/core/widgets/widgets.dart';
import 'package:aoun_client/feature/main/home/presentation/bloc/dashboard_summary_cubit.dart';
import 'package:aoun_client/feature/main/home/presentation/widget/quik_buttom.dart';
import 'package:aoun_client/feature/main/profile/presentation/logic/get_profile_cubit.dart';

String formatAmount(num value) => value
    .toStringAsFixed(value.truncateToDouble() == value ? 0 : 2)
    .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');

/// Greeting bar + gradient summary card + quick actions.
class HomeHeaderSection extends StatelessWidget {
  const HomeHeaderSection({super.key});

  String _formatDate(String date) {
    final parsed = DateTime.tryParse(date);
    if (parsed == null) return date;
    return DateFormat('yyyy/MM/dd').format(parsed);
  }

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: BlocProvider.value(
        value: context.read<DashboardSummaryCubit>(),
        child: BlocBuilder<DashboardSummaryCubit, BaseState<dynamic>>(
          builder: (context, state) {
            final top = MediaQuery.of(context).padding.top;
            final loading = state.status == Status.loading;
            final data = state.data;

            Widget card;
            String name = '';
            String date = '';
            if (loading) {
              card = const _HeroShimmer();
            } else if (data == null) {
              card = _ErrorCard(
                onRetry: () =>
                    context.read<DashboardSummaryCubit>().getDashboardSummary(),
              );
            } else {
              name = data.clientName;
              date = _formatDate(data.today);
              card = (data.totalDebt == 0 && data.totalInstallments == 0)
                  ? const _EmptyHero()
                  : _SummaryHero(data: data, formatDate: _formatDate);
            }

            return Padding(
              padding: EdgeInsets.fromLTRB(16.w, top + 12.h, 16.w, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _GreetingBar(name: name, date: date, loading: loading),
                  SizedBox(height: 18.h),
                  card,
                  SizedBox(height: 16.h),
                  Row(
                    children: [
                      QuickBtn(
                        icon: Icons.payments_rounded,
                        label: 'home.quick_pay'.tr(),
                        color: AppColors.mainAppColor,
                        bg: AppColors.mainLight,
                        onTap: () => context.go(AppRouter.payment),
                      ),
                      SizedBox(width: 10.w),
                      QuickBtn(
                        icon: Icons.description_rounded,
                        label: 'home.quick_contracts'.tr(),
                        color: AppColors.accentTeal,
                        bg: AppColors.tealLight,
                        onTap: () => context.go(AppRouter.contracts),
                      ),
                      SizedBox(width: 10.w),
                      QuickBtn(
                        icon: Icons.shopping_bag_rounded,
                        label: 'home.quick_shop'.tr(),
                        color: AppColors.accentPurple,
                        bg: AppColors.purpleLight,
                        onTap: () => context.go(AppRouter.catalog),
                      ),
                      SizedBox(width: 10.w),
                      QuickBtn(
                        icon: Icons.receipt_long_rounded,
                        label: 'home.quick_statement'.tr(),
                        color: AppColors.warning,
                        bg: AppColors.warningLight,
                        onTap: () => context.go(AppRouter.statement),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GreetingBar extends StatelessWidget {
  const _GreetingBar({
    required this.name,
    required this.date,
    required this.loading,
  });

  final String name;
  final String date;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? '' : name.trim().characters.first;
    final imageUrl = context.select<GetProfileCubit, String?>(
      (cubit) => cubit.state.data?.imageUrl,
    );
    return Row(
      children: [
        Container(
          width: 46.w,
          height: 46.w,
          decoration: BoxDecoration(
            color: AppColors.ink,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.highlight, width: 2),
          ),
          alignment: Alignment.center,
          child: ClientPhoto(
            imageUrl: imageUrl,
            size: 46.w - 4, // inside the 2px border
            fallback: initial.isEmpty
                ? Icon(Icons.person_rounded, color: Colors.white, size: 22.sp)
                : Text(
                    initial,
                    style: AppTextTheme.h3.copyWith(color: Colors.white),
                  ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: loading
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomShimmerWidget(height: 14.h, width: 140.w),
                    SizedBox(height: 6.h),
                    CustomShimmerWidget(height: 10.h, width: 80.w),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty
                          ? 'home.hello'.tr()
                          : 'home.greeting'.tr(namedArgs: {'name': name}),
                      style: AppTextTheme.h4,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (date.isNotEmpty)
                      Text(date, style: AppTextTheme.caption),
                  ],
                ),
        ),
        Material(
          color: AppColors.bgSecondary,
          shape: CircleBorder(side: BorderSide(color: AppColors.border)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => context.go(AppRouter.profile),
            child: SizedBox(
              width: 44.w,
              height: 44.w,
              child: Icon(
                Icons.notifications_none_rounded,
                color: AppColors.textPrimary,
                size: 22.sp,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryHero extends StatelessWidget {
  const _SummaryHero({required this.data, required this.formatDate});

  final dynamic data;
  final String Function(String) formatDate;

  @override
  Widget build(BuildContext context) {
    final int pct = data.percentPaid;
    final next = data.nextInstallment;

    return _HeroShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'home.total_debt'.tr(),
                style: AppTextTheme.caption.copyWith(color: Colors.white70),
              ),
              SizedBox(width: 4.w),
              const _HideAmountsToggle(),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  '${data.paidInstallments} / ${data.totalInstallments} ${'home.installment_unit'.tr()}',
                  style: AppTextTheme.captionBold.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: PrivateAmount(
                  formatAmount(data.totalDebt),
                  style: AppTextTheme.display1.copyWith(
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
              ),
              SizedBox(width: 6.w),
              Text(
                'common.sar'.tr(),
                style: AppTextTheme.body1.copyWith(color: Colors.white70),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(20.r),
            child: LinearProgressIndicator(
              value: data.progressPct,
              backgroundColor: Colors.white.withValues(alpha: 0.18),
              valueColor: AlwaysStoppedAnimation(
                pct == 0 ? Colors.white54 : AppColors.highlight,
              ),
              minHeight: 7.h,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            '$pct${'home.paid_pct'.tr()}',
            style: AppTextTheme.captionBold.copyWith(color: Colors.white),
          ),
          SizedBox(height: 14.h),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Row(
              children: [
                Container(
                  width: 38.w,
                  height: 38.w,
                  decoration: BoxDecoration(
                    color: AppColors.highlight,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    Icons.event_rounded,
                    color: const Color(0xff17152B),
                    size: 20.sp,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'home.next_installment'.tr(),
                        style: AppTextTheme.caption.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                      PrivateAmount(
                        '${formatAmount(next.amount)} ${'common.sar'.tr()} · ${formatDate(next.dueDate)}',
                        style: AppTextTheme.captionBold.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'home.days_left'.tr(
                    namedArgs: {'days': '${next.daysUntilDue}'},
                  ),
                  style: AppTextTheme.captionBold.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Ink card with a violet glow and a saffron arc.
class _HeroShell extends StatelessWidget {
  const _HeroShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(30.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff17152B).withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            top: -90,
            end: -70,
            child: Container(
              width: 230.w,
              height: 230.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.mainAppColor.withValues(alpha: 0.75),
                    AppColors.mainAppColor.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          PositionedDirectional(
            bottom: -70,
            start: -50,
            child: Container(
              width: 140.w,
              height: 140.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.highlight.withValues(alpha: 0.25),
                  width: 14,
                ),
              ),
            ),
          ),
          Padding(padding: EdgeInsets.all(20.w), child: child),
        ],
      ),
    );
  }
}

/// Eye button that flips the global "hide amounts" preference.
class _HideAmountsToggle extends StatelessWidget {
  const _HideAmountsToggle();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: PrivacyController.hideAmounts,
      builder: (context, hide, _) => InkResponse(
        radius: 18.r,
        onTap: () => PrivacyController.setHideAmounts(!hide),
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: Icon(
            hide ? Icons.visibility_off_rounded : Icons.visibility_rounded,
            size: 16.sp,
            color: Colors.white70,
          ),
        ),
      ),
    );
  }
}

class _HeroShimmer extends StatelessWidget {
  const _HeroShimmer();

  @override
  Widget build(BuildContext context) {
    return CustomShimmerWidget(height: 210.h, radius: 24.r);
  }
}

class _EmptyHero extends StatelessWidget {
  const _EmptyHero();

  @override
  Widget build(BuildContext context) {
    return _HeroShell(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'home.no_debt'.tr(),
                  style: AppTextTheme.h3.copyWith(color: Colors.white),
                ),
                SizedBox(height: 6.h),
                Text(
                  'home.no_debt_sub'.tr(),
                  style: AppTextTheme.caption.copyWith(color: Colors.white70),
                ),
                SizedBox(height: 14.h),
                Material(
                  color: AppColors.highlight,
                  shape: const StadiumBorder(),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => context.go(AppRouter.catalog),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 18.w,
                        vertical: 10.h,
                      ),
                      child: Text(
                        'home.shop_now'.tr(),
                        style: AppTextTheme.captionBold.copyWith(
                          color: const Color(0xff17152B),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Container(
            width: 72.w,
            height: 72.w,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(22.r),
            ),
            child: Icon(
              Icons.verified_rounded,
              color: Colors.white,
              size: 36.sp,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final VoidCallback onRetry;

  const _ErrorCard({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Row(
        children: [
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: AppColors.errorLight,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(Icons.wifi_off_rounded, color: AppColors.error),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text('home.load_error'.tr(), style: AppTextTheme.body2),
          ),
          TextButton(onPressed: onRetry, child: Text('common.retry'.tr())),
        ],
      ),
    );
  }
}
