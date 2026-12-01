import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:aoun_client/core/theme/app_colors.dart';
import 'package:aoun_client/core/theme/app_text_theme.dart';

/// Compact contract card used in the home carousel.
class MiniContractCard extends StatelessWidget {
  final String name, id, progress, statusLabel;
  final double pct;
  final Color color, statusFg, statusBg;
  final int installment;
  final VoidCallback onTap;
  final double? width;

  const MiniContractCard({
    super.key,
    required this.name,
    required this.id,
    required this.progress,
    required this.pct,
    required this.color,
    required this.statusLabel,
    required this.statusFg,
    required this.statusBg,
    required this.installment,
    required this.onTap,
    this.width,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Material(
      color: AppColors.bgSecondary,
      borderRadius: BorderRadius.circular(22.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(22.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(22.r)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(13.r),
                    ),
                    child: Icon(
                      Icons.inventory_2_rounded,
                      color: color,
                      size: 20.sp,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      statusLabel,
                      style: AppTextTheme.captionBold.copyWith(color: statusFg),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Text(
                name,
                style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w700),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(id, style: AppTextTheme.caption),
              const Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'contracts.monthly_installment'.tr(),
                          style: AppTextTheme.caption,
                        ),
                        Text(
                          '$installment ${'common.sar'.tr()}',
                          style: AppTextTheme.h4.copyWith(color: color),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '$progress ${'home.installment_unit'.tr()}',
                    style: AppTextTheme.caption,
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(20.r),
                child: LinearProgressIndicator(
                  value: pct,
                  backgroundColor: AppColors.bgTertiary,
                  valueColor: AlwaysStoppedAnimation(color),
                  minHeight: 6.h,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
