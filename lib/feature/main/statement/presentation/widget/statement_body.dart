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
        if (c.payments.isNotEmpty) ...[
          SizedBox(height: 10.h),
          _PaymentsLog(
            payments: c.payments,
            formatNumber: _formatNumber,
            formatDate: _formatDate,
          ),
        ],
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
class _RowBreakdown extends StatefulWidget {
  final StatementInstallment row;
  const _RowBreakdown({required this.row});

  @override
  State<_InstallmentTile> createState() => _InstallmentTileState();
}

class _InstallmentTileState extends State<_InstallmentTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final row = widget.row;
    final formatNumber = widget.formatNumber;
    final shortDate = widget.shortDate;
    final pct = widget.row.amount == 0
        ? 0.0
        : (row.paidAmount / row.amount).toDouble();
    final remainColor = row.statusEnum == StatementInstallmentStatus.late
        ? AppColors.error
        : AppColors.warning;
    // قسط مش مدفوع ومفيش سندات عليه → مفيش قسم "تم السداد من".
    final canExpand =
        row.parts.isNotEmpty ||
        row.statusEnum == StatementInstallmentStatus.paid;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: canExpand ? () => setState(() => _expanded = !_expanded) : null,
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: AppColors.bgPrimary,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 32.w,
                  height: 32.h,
                  decoration: BoxDecoration(
                    color: st.$2,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Center(
                    child: Text(
                      '${row.sequence}',
                      style: AppTextTheme.labelMedium.copyWith(
                        color: st.$1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shortDate(row.dueDate),
                        style: AppTextTheme.labelMedium,
                      ),
                      if (row.paidDate != null)
                        Padding(
                          padding: EdgeInsets.only(top: 2.h),
                          child: Text(
                            '${'statement.paid_status'.tr()}: ${shortDate(row.paidDate)}',
                            style: AppTextTheme.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: st.$2,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    st.$3,
                    style: AppTextTheme.captionBold.copyWith(color: st.$1),
                  ),
                ),
                if (canExpand) ...[
                  SizedBox(width: 4.w),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.textSecondary,
                    size: 20.sp,
                  ),
                ],
              ],
            ),
            SizedBox(height: 10.h),
            Row(
              children: [
                Expanded(
                  child: _MiniStat(
                    label: 'statement.col_due'.tr(),
                    value: '${formatNumber(row.amount)} ج.م',
                    color: AppColors.textPrimary,
                  ),
                ),
                Container(width: 1, height: 28.h, color: AppColors.border),
                Expanded(
                  child: _MiniStat(
                    label: 'statement.col_paid'.tr(),
                    value: '${formatNumber(row.paidAmount)} ج.م',
                    color: AppColors.success,
                  ),
                ),
                Container(width: 1, height: 28.h, color: AppColors.border),
                Expanded(
                  child: _MiniStat(
                    label: 'statement.col_remain'.tr(),
                    value: '${formatNumber(row.remaining)} ج.م',
                    color: remainColor,
                  ),
                ),
              ],
            ),
            if (canExpand && _expanded)
              _PaidFromSection(
                parts: row.parts,
                formatNumber: formatNumber,
                shortDate: shortDate,
              ),
          ],
        ),
      ),
    );
  }
}

class _PaidFromSection extends StatelessWidget {
  final List<StatementInstallmentPart> parts;
  final String Function(num) formatNumber;
  final String Function(DateTime?) shortDate;

  const _PaidFromSection({
    required this.parts,
    required this.formatNumber,
    required this.shortDate,
  });

  @override
  Widget build(BuildContext context) {
    final secondary = AppTextTheme.caption.copyWith(
      color: AppColors.textSecondary,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 10.h),
        Divider(height: 1.h, color: AppColors.border),
        SizedBox(height: 8.h),
        Text(
          'statement.paid_from'.tr(),
          style: AppTextTheme.labelSmall.copyWith(fontWeight: FontWeight.w700),
        ),
        SizedBox(height: 6.h),
        if (parts.isEmpty)
          Text('statement.no_parts'.tr(), style: secondary)
        else
          ...parts.map(
            (p) => Padding(
              padding: EdgeInsets.only(bottom: 6.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.receipt_outlined,
                        color: AppColors.textSecondary,
                        size: 14.sp,
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          '${'statement.voucher'.tr(namedArgs: {'number': p.voucherNumber})} – ${shortDate(p.date)}',
                          style: AppTextTheme.caption,
                        ),
                      ),
                      Text(
                        '${formatNumber(p.amount)} ج.م',
                        style: AppTextTheme.labelSmall.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  if (p.isPartOfLargerVoucher)
                    Text(
                      'statement.part_of_voucher'.tr(
                        namedArgs: {'amount': formatNumber(p.voucherTotal)},
                      ),
                      style: secondary,
                      textAlign: TextAlign.end,
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _PaymentsLog extends StatelessWidget {
  final List<StatementPayment> payments;
  final String Function(num) formatNumber;
  final String Function(DateTime?) formatDate;

  const _PaymentsLog({
    required this.payments,
    required this.formatNumber,
    required this.formatDate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 10.h),
            child: Text('statement.payments_log'.tr(), style: AppTextTheme.h4),
          ),
          Divider(height: 1.h, color: AppColors.border),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
            itemCount: payments.length,
            separatorBuilder: (_, _) => SizedBox(height: 8.h),
            itemBuilder: (_, i) => _PaymentTile(
              payment: payments[i],
              formatNumber: formatNumber,
              formatDate: formatDate,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  final StatementPayment payment;
  final String Function(num) formatNumber;
  final String Function(DateTime?) formatDate;

  const _PaymentTile({
    required this.payment,
    required this.formatNumber,
    required this.formatDate,
  });

  @override
  Widget build(BuildContext context) {
    final p = payment;
    final (color, bg, label) = p.isDownPayment
        ? (
            AppColors.mainAppColor,
            AppColors.mainLight,
            'statement.down_payment'.tr(),
          )
        : (
            AppColors.success,
            AppColors.successLight,
            'statement.installment_payment'.tr(),
          );
    final secondary = AppTextTheme.caption.copyWith(
      color: AppColors.textSecondary,
    );

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  label,
                  style: AppTextTheme.captionBold.copyWith(color: color),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'statement.voucher'.tr(
                        namedArgs: {'number': p.voucherNumber},
                      ),
                      style: AppTextTheme.labelMedium,
                    ),
                    Text(formatDate(p.date), style: secondary),
                  ],
                ),
              ),
              Text(
                '${formatNumber(p.amount)} ج.م',
                style: AppTextTheme.labelMedium.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (!p.isDownPayment && p.installments.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Text(
              'statement.covered'.tr(
                namedArgs: {
                  'items': p.installments
                      .map(
                        (i) => 'statement.installment_item'.tr(
                          namedArgs: {
                            'sequence': '${i.sequence}',
                            'amount': formatNumber(i.amount),
                          },
                        ),
                      )
                      .join(' – '),
                },
              ),
              style: AppTextTheme.caption,
            ),
          ],
          if (p.notes.isNotEmpty) ...[
            SizedBox(height: 4.h),
            Text(p.notes, style: secondary),
          ],
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: AppTextTheme.caption.copyWith(color: AppColors.textSecondary),
        ),
        SizedBox(height: 2.h),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: AppTextTheme.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
