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
        if (c.payments.isNotEmpty) ...[
          SizedBox(height: 12.h),
          _PaymentsLog(payments: c.payments),
        ],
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
          _InstallmentTile(
            row: rows[i],
            isFirst: i == 0,
            isLast: i == rows.length - 1,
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

/// Timeline row that expands on tap to show the vouchers that paid it.
class _InstallmentTile extends StatefulWidget {
  final StatementInstallment row;
  final bool isFirst;
  final bool isLast;

  const _InstallmentTile({
    required this.row,
    required this.isFirst,
    required this.isLast,
  });

  @override
  State<_InstallmentTile> createState() => _InstallmentTileState();
}

class _InstallmentTileState extends State<_InstallmentTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final row = widget.row;
    final isPaid = row.statusEnum == StatementInstallmentStatus.paid;
    // قسط مش مدفوع ومفيش سندات عليه → مفيش قسم "تم السداد من".
    final canExpand = row.parts.isNotEmpty || isPaid;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: canExpand ? () => setState(() => _expanded = !_expanded) : null,
      child: InstallmentTimelineTile(
        visual: InstallmentVisual.of(row.statusEnum.name),
        title: 'contracts.installment_n'.tr(
          namedArgs: {'n': '${row.sequence}'},
        ),
        date: row.paidDate != null
            ? '${formatDay(row.dueDate)} · ${'statement.paid_on'.tr()} ${formatDay(row.paidDate, withYear: false)}'
            : formatDay(row.dueDate),
        amount: formatMoney(row.amount),
        isFirst: widget.isFirst,
        isLast: widget.isLast,
        footer: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!isPaid) _RowBreakdown(row: row),
            if (canExpand) ...[
              if (!isPaid) SizedBox(height: 8.h),
              _PaidFromSection(parts: row.parts, expanded: _expanded),
            ],
          ],
        ),
      ),
    );
  }
}

/// "Paid from" header, with the vouchers listed under it when [expanded].
class _PaidFromSection extends StatelessWidget {
  final List<StatementInstallmentPart> parts;
  final bool expanded;

  const _PaidFromSection({required this.parts, required this.expanded});

  @override
  Widget build(BuildContext context) {
    final secondary = AppTextTheme.caption.copyWith(
      color: AppColors.textSecondary,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(height: 1.h, color: AppColors.border),
        SizedBox(height: 8.h),
        Row(
          children: [
            Expanded(
              child: Text(
                'statement.paid_from'.tr(),
                style: AppTextTheme.labelSmall.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Icon(
              expanded ? Icons.expand_less : Icons.expand_more,
              color: AppColors.textSecondary,
              size: 20.sp,
            ),
          ],
        ),
        if (expanded) ...[
          SizedBox(height: 6.h),
          if (parts.isEmpty)
            Text('statement.no_parts'.tr(), style: secondary)
          else
            for (final p in parts)
              Padding(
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
                            '${'statement.voucher'.tr(namedArgs: {'number': p.voucherNumber})} – ${formatDay(p.date)}',
                            style: AppTextTheme.caption,
                          ),
                        ),
                        Text(
                          formatMoney(p.amount),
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
                          namedArgs: {'amount': formatAmount(p.voucherTotal)},
                        ),
                        style: secondary,
                        textAlign: TextAlign.end,
                      ),
                  ],
                ),
              ),
        ],
      ],
    );
  }
}

class _PaymentsLog extends StatelessWidget {
  final List<StatementPayment> payments;
  const _PaymentsLog({required this.payments});

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: EdgeInsets.all(14.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('statement.payments_log'.tr(), style: AppTextTheme.h4),
          for (final p in payments) ...[
            SizedBox(height: 8.h),
            _PaymentTile(payment: p),
          ],
        ],
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  final StatementPayment payment;
  const _PaymentTile({required this.payment});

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
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              StatusChip(label: label, color: color, bg: bg),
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
                    Text(formatDay(p.date), style: secondary),
                  ],
                ),
              ),
              Text(
                formatMoney(p.amount),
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
                            'amount': formatAmount(i.amount),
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
