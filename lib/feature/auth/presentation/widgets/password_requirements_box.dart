import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import 'password_requirement_item.dart';

class PasswordRequirementsBox extends StatelessWidget {
  final String password;

  const PasswordRequirementsBox({super.key, required this.password});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.bgTertiary,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('auth.password_rules'.tr(), style: AppTextTheme.captionBold),
          SizedBox(height: 6.h),
          PasswordRequirementItem(
            text: 'auth.rule_length'.tr(),
            done: password.length >= 8,
          ),
          PasswordRequirementItem(
            text: 'auth.rule_case'.tr(),
            done:
                password.contains(RegExp(r'[A-Z]')) &&
                password.contains(RegExp(r'[a-z]')),
          ),
          PasswordRequirementItem(
            text: 'auth.rule_digit'.tr(),
            done: password.contains(RegExp(r'[0-9]')),
          ),
        ],
      ),
    );
  }
}
