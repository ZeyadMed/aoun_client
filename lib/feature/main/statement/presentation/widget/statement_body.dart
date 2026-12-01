import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:aoun_client/core/theme/app_colors.dart';
import 'package:aoun_client/core/theme/app_text_theme.dart';
import 'package:aoun_client/feature/main/contracts/presentation/widget/ui_kit.dart';
import 'package:aoun_client/feature/main/statement/data/model/statement_model.dart';

class StatementBody extends StatelessWidget {
  final StatementModel statement;

  /// 1-based position of this contract and the number of contracts, shown
  /// as a "1/3" badge when there is more than one.
  final int index;
  final int count;

  const StatementBody({
    super.key,
    required this.statement,
    this.index = 1,
    this.count = 1,
  });

  @override
  Widget build(BuildContext context) {
    final c = statement;
    final isLate = c.isLate;
    final percentInt = c.progress.percent.round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HeroSummaryCard(
          label: '${c.contractNumber} · ${'statement.remain'.tr()}',
          value: formatMoney(c.remainingAmount),
          badge: isLate
              ? StatusChip(
                  label: 'statement.late_status'.tr(),
                  color: Colors.white,
                  bg: AppColors.error,
                  icon: Icons.warning_amber_rounded,
                )
              : count > 1
              ? StatusChip(
                  label: '$index/$count',
                  color: Colors.white,
                  bg: Colors.white.withValues(alpha: 0.18),
                )
              : null,
          progress: c.progress.pct,
          progressLabel:
              '${c.progress.paidInstallmentsCount}/${c.progress.totalInstallmentsCount} ${'statement.progress'.tr()} · $percentInt%',
          stats: [
            HeroStat(
              'statement.total'.tr(),
              formatAmount(c.totalContractAmount),
            ),
            HeroStat('statement.paid'.tr(), formatAmount(c.totalPaid)),
          ],
        ),
        if (isLate) ...[
          SizedBox(height: 12.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: AppColors.errorLight,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.error,
                  size: 20.sp,
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    'statement.late_alert'.tr(
                      namedArgs: {'amount': formatAmount(c.remainingAmount)},
                    ),
                    style: AppTextTheme.caption.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (c.nextInstallment != null) ...[
          SizedBox(height: 12.h),
          SurfaceCard(
            padding: EdgeInsets.all(14.w),
            child: Row(
              children: [
                Container(
                  width: 44.w,
                  height: 44.w,
                  decoration: BoxDecoration(
                    color: AppColors.secondaryLight,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Icon(
                    Icons.event_rounded,
                    color: AppColors.secondaryColor,
                    size: 22.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'statement.next_installment'.tr(),
                        style: AppTextTheme.caption,
                      ),
                      Text(
                        formatDay(c.nextInstallment!.dueDate),
                        style: AppTextTheme.body2.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  formatMoney(c.nextInstallment!.amount),
                  style: AppTextTheme.h4.copyWith(
                    color: AppColors.mainAppColor,
                  ),
                ),
              ],
            ),
          ),
        ],
        SizedBox(height: 20.h),
        _Schedule(statement: c),
      ],
    );
  }
}

class _Schedule extends StatelessWidget {
  final StatementModel statement;
  const _Schedule({required this.statement});

  Widget _legend(Color c, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8.w,
        height: 8.w,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      ),
      SizedBox(width: 4.w),
      Text(label, style: AppTextTheme.text9.copyWith(fontSize: 10.sp)),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final rows = statement.installments;
    if (rows.isEmpty) return const SizedBox.shrink();

    final totalDue = rows.fold<num>(0, (s, r) => s + r.amount);
    final totalPaid = rows.fold<num>(0, (s, r) => s + r.paidAmount);
    final totalRemain = rows.fold<num>(0, (s, r) => s + r.remaining);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'statement.schedule_title'.tr(),
                style: AppTextTheme.h4,
              ),
            ),
            Wrap(
              spacing: 8.w,
              children: [
                _legend(AppColors.success, 'statement.paid_status'.tr()),
                _legend(AppColors.warning, 'statement.partial_status'.tr()),
                _legend(AppColors.error, 'statement.late_status'.tr()),
              ],
            ),
          ],
        ),
        SizedBox(height: 10.h),
        for (var i = 0; i < rows.length; i++)
          InstallmentTimelineTile(
            visual: InstallmentVisual.of(rows[i].statusEnum.name),
            title: 'contracts.installment_n'.tr(
              namedArgs: {'n': '${rows[i].sequence}'},
            ),
            date: rows[i].paidDate != null
                ? '${formatDay(rows[i].dueDate)} · ${'statement.paid_on'.tr()} ${formatDay(rows[i].paidDate, withYear: false)}'
                : formatDay(rows[i].dueDate),
            amount: formatMoney(rows[i].amount),
            isFirst: i == 0,
            isLast: i == rows.length - 1,
            footer: rows[i].statusEnum == StatementInstallmentStatus.paid
                ? null
                : _RowBreakdown(row: rows[i]),
          ),
        SizedBox(height: 12.h),
        SurfaceCard(
          padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 6.h),
          child: Column(
            children: [
              DetailRow(
                label: 'statement.totals'.tr(),
                value: formatMoney(totalDue),
                valueColor: AppColors.mainAppColor,
              ),
              DetailRow(
                label: 'statement.paid'.tr(),
                value: formatMoney(totalPaid),
                valueColor: AppColors.success,
              ),
              DetailRow(
                label: 'statement.remain'.tr(),
                value: formatMoney(totalRemain),
                valueColor: totalRemain == 0
                    ? AppColors.success
                    : AppColors.error,
                showDivider: false,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Paid / remaining split for an installment that is not fully paid.
class _RowBreakdown extends StatelessWidget {
  final StatementInstallment row;
  const _RowBreakdown({required this.row});

  @override
  Widget build(BuildContext context) {
    final pct = row.amount == 0
        ? 0.0
        : (row.paidAmount / row.amount).toDouble();
    final remainColor = row.statusEnum == StatementInstallmentStatus.late
        ? AppColors.error
        : AppColors.warning;
    return Column(
      children: [
        SoftProgressBar(value: pct, color: AppColors.success, height: 4.h),
        SizedBox(height: 6.h),
        Row(
          children: [
            Text(
              '${'statement.col_paid'.tr()}: ${formatMoney(row.paidAmount)}',
              style: AppTextTheme.text9.copyWith(
                fontSize: 10.sp,
                color: AppColors.success,
              ),
            ),
            const Spacer(),
            Text(
              '${'statement.col_remain'.tr()}: ${formatMoney(row.remaining)}',
              style: AppTextTheme.text9.copyWith(
                fontSize: 10.sp,
                color: remainColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
