import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import 'terms_privacy_dialog.dart';

class TermsAgreeText extends StatelessWidget {
  const TermsAgreeText({super.key});

  @override
  Widget build(BuildContext context) {
    final linkStyle = AppTextTheme.captionBold.copyWith(
      color: AppColors.mainAppColor,
    );
    return Wrap(
      alignment: WrapAlignment.start,
      children: [
        Text('auth.i_agree'.tr(), style: AppTextTheme.caption),
        GestureDetector(
          onTap: () => TermsPrivacyDialog.show(context),
          child: Text('auth.terms'.tr(), style: linkStyle),
        ),
        Text('auth.and'.tr(), style: AppTextTheme.caption),
        GestureDetector(
          onTap: () => TermsPrivacyDialog.show(context),
          child: Text('auth.privacy'.tr(), style: linkStyle),
        ),
      ],
    );
  }
}
