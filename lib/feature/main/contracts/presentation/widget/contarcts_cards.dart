import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:aoun_client/core/theme/app_colors.dart';
import 'package:aoun_client/core/theme/app_text_theme.dart';
import 'package:aoun_client/feature/main/contracts/data/model/contract_model.dart';
import 'package:aoun_client/feature/main/contracts/presentation/widget/ui_kit.dart';

class ContractCards extends StatelessWidget {
  final ContractModel contract;
  const ContractCards({super.key, required this.contract});

  (String, Color, Color, IconData) _status() {
    switch (contract.status) {
      case ContractStatus.active:
        return (
          'contracts.active'.tr(),
          AppColors.success,
          AppColors.successLight,
          Icons.bolt_rounded,
        );
      case ContractStatus.late:
        return (
          'statement.late_status'.tr(),
          AppColors.error,
          AppColors.errorLight,
          Icons.warning_amber_rounded,
        );
      case ContractStatus.ended:
        return (
          'contracts.ended'.tr(),
          AppColors.textSecondary,
          AppColors.bgTertiary,
          Icons.check_circle_outline_rounded,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final (label, fg, bg, icon) = _status();
    final pct = (contract.progressPct * 100).round();
    final barColor = contract.isLate
        ? AppColors.error
        : pct >= 100
        ? AppColors.success
        : AppColors.mainAppColor;

    return Hero(
      tag: 'contract-${contract.id}',
      child: SurfaceCard(
        onTap: () => context.push('/contracts/${contract.id}', extra: contract),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 46.w,
                  height: 46.w,
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                  child: Icon(
                    Icons.inventory_2_rounded,
                    color: AppColors.highlight,
                    size: 22.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contract.productName,
                        style: AppTextTheme.body2.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${contract.contractNo} · ${'contracts.started'.tr()} ${formatDay(contract.purchaseDate)}',
                        style: AppTextTheme.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                StatusChip(label: label, color: fg, bg: bg, icon: icon),
              ],
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Text(
                  '${contract.paidInstallments}/${contract.installmentsCount} ${'contracts.installments_paid'.tr()}',
                  style: AppTextTheme.caption,
                ),
                const Spacer(),
                Text(
                  '$pct%',
                  style: AppTextTheme.captionBold.copyWith(color: barColor),
                ),
              ],
            ),
            SizedBox(height: 6.h),
            SoftProgressBar(value: contract.progressPct, color: barColor),
            SizedBox(height: 14.h),
            Container(
              padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 12.w),
              decoration: BoxDecoration(
                color: AppColors.bgTertiary,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Row(
                children: [
                  _Amount(
                    label: 'contracts.paid'.tr(),
                    value: formatMoney(contract.totalPaid),
                    color: AppColors.success,
                  ),
                  Container(width: 1, height: 28.h, color: AppColors.border),
                  _Amount(
                    label: 'contracts.remain'.tr(),
                    value: formatMoney(contract.remainingAmount),
                    color: contract.isLate
                        ? AppColors.error
                        : AppColors.textPrimary,
                  ),
                  Container(width: 1, height: 28.h, color: AppColors.border),
                  _Amount(
                    label: 'contracts.monthly_installment'.tr(),
                    value: formatMoney(contract.installmentAmount),
                    color: AppColors.mainAppColor,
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

class _Amount extends StatelessWidget {
  const _Amount({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppTextTheme.caption.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(height: 2.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: AppTextTheme.text9.copyWith(fontSize: 10.sp),
            ),
          ),
        ],
      ),
    );
  }
}
