import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:aoun_client/core/theme/app_colors.dart';
import 'package:aoun_client/core/theme/app_text_theme.dart';

class SectionTitle extends StatelessWidget {
  final String title;
  final VoidCallback? onMore;
  const SectionTitle({super.key, required this.title, this.onMore});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 4.w,
        height: 18.h,
        decoration: BoxDecoration(
          color: AppColors.highlight,
          borderRadius: BorderRadius.circular(4.r),
        ),
      ),
      SizedBox(width: 8.w),
      Expanded(child: Text(title, style: AppTextTheme.h3)),
      if (onMore != null)
        InkWell(
          onTap: onMore,
          borderRadius: BorderRadius.circular(20.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: AppColors.bgSecondary,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'home.see_all'.tr(),
                  style: AppTextTheme.captionBold.copyWith(
                    color: AppColors.mainAppColor,
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18.sp,
                  color: AppColors.mainAppColor,
                ),
              ],
            ),
          ),
        ),
    ],
  );
}
