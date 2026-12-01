import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../../../core/theme/privacy_controller.dart';
import '../../../../../core/widgets/stateless/settings_kit.dart';
import '../../../../auth/presentation/widgets/terms_privacy_dialog.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: 'privacy.title'.tr(),
      subtitle: 'privacy.subtitle'.tr(),
      children: [
        SizedBox(height: 10.h),
        const _ShieldHero(),
        SectionLabel('privacy.controls'.tr()),
        TileGroup(
          children: [
            ValueListenableBuilder<bool>(
              valueListenable: PrivacyController.hideAmounts,
              builder: (context, hide, _) => SettingsTile(
                icon: hide
                    ? Icons.visibility_off_rounded
                    : Icons.visibility_rounded,
                title: 'privacy.hide_amounts'.tr(),
                subtitle: 'privacy.hide_amounts_sub'.tr(),
                trailing: Switch(
                  value: hide,
                  onChanged: PrivacyController.setHideAmounts,
                ),
              ),
            ),
          ],
        ),
        SectionLabel('privacy.your_data'.tr()),
        TileGroup(
          children: [
            for (final (icon, key) in const [
              (Icons.badge_rounded, 'collect'),
              (Icons.tune_rounded, 'use'),
              (Icons.lock_rounded, 'protect'),
              (Icons.share_rounded, 'share'),
            ])
              _PolicyTile(icon: icon, keyName: key),
          ],
        ),
        SectionLabel('privacy.legal'.tr()),
        TileGroup(
          children: [
            SettingsTile(
              icon: Icons.gavel_rounded,
              tint: AppColors.highlight,
              title: 'auth.terms_and_privacy'.tr(),
              onTap: () => TermsPrivacyDialog.show(context),
            ),
          ],
        ),
      ],
    );
  }
}

class _ShieldHero extends StatelessWidget {
  const _ShieldHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(26.r),
      ),
      child: Row(
        children: [
          Container(
            width: 58.w,
            height: 58.w,
            decoration: BoxDecoration(
              color: AppColors.highlight,
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Icon(
              Icons.verified_user_rounded,
              color: const Color(0xff17152B),
              size: 30.sp,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'privacy.hero_title'.tr(),
                  style: AppTextTheme.h4.copyWith(color: Colors.white),
                ),
                SizedBox(height: 4.h),
                Text(
                  'privacy.hero_sub'.tr(),
                  style: AppTextTheme.caption.copyWith(
                    color: AppColors.onInkMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Expandable explanation of one part of the privacy policy.
class _PolicyTile extends StatelessWidget {
  const _PolicyTile({required this.icon, required this.keyName});

  final IconData icon;
  final String keyName;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 2.h),
        childrenPadding: EdgeInsetsDirectional.fromSTEB(64.w, 0, 16.w, 14.h),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        iconColor: AppColors.mainAppColor,
        collapsedIconColor: AppColors.textHint,
        leading: Container(
          width: 36.w,
          height: 36.w,
          decoration: BoxDecoration(
            color: AppColors.mainLight,
            borderRadius: BorderRadius.circular(11.r),
          ),
          child: Icon(icon, size: 19.sp, color: AppColors.mainAppColor),
        ),
        title: Text(
          'privacy.$keyName.title'.tr(),
          style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w600),
        ),
        children: [
          Text(
            'privacy.$keyName.body'.tr(),
            style: AppTextTheme.caption.copyWith(height: 1.7),
          ),
        ],
      ),
    );
  }
}
