import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:aoun_client/core/theme/app_colors.dart';
import 'package:aoun_client/core/theme/app_text_theme.dart';

/// One payment line: check badge, title + date, amount.
class PayRow extends StatelessWidget {
  final String name, date, amount;
  final bool partial;
  const PayRow(
    this.name,
    this.date,
    this.amount, {
    super.key,
    this.partial = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = partial ? AppColors.warning : AppColors.success;
    final bg = partial ? AppColors.warningLight : AppColors.successLight;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(13.r),
            ),
            child: Icon(
              partial ? Icons.timelapse_rounded : Icons.check_rounded,
              color: color,
              size: 20.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTextTheme.captionBold.copyWith(
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(date, style: AppTextTheme.caption),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            amount,
            style: AppTextTheme.body2.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
