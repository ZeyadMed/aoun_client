import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';

/// "Step 2 of 4" label with a segmented progress bar.
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.current, required this.total});

  /// Zero-based index of the current step.
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'register.step_of'.tr(
            namedArgs: {'current': '${current + 1}', 'total': '$total'},
          ),
          style: AppTextTheme.captionBold.copyWith(
            color: AppColors.secondaryColor,
          ),
        ),
        SizedBox(height: 10.h),
        Row(
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0) SizedBox(width: 6.w),
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                  height: 6.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6.r),
                    color: i <= current
                        ? AppColors.mainAppColor
                        : AppColors.border,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
