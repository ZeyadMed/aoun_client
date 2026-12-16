import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:aoun_client/core/bloc/paginated_bloc/exports.dart';
import 'package:aoun_client/core/enum/status.dart';
import 'package:aoun_client/core/theme/app_colors.dart';
import 'package:aoun_client/core/theme/app_text_theme.dart';
import 'package:aoun_client/core/router/app_router.dart';
import 'package:aoun_client/core/theme/privacy_controller.dart';
import 'package:aoun_client/core/widgets/stateless/settings_kit.dart';
import 'package:go_router/go_router.dart';
import 'package:aoun_client/feature/auth/presentation/screens/logout/presentation/widget/logout_button.dart';
import 'package:aoun_client/feature/main/profile/model/get_profile_model.dart';
import 'package:aoun_client/feature/main/profile/presentation/logic/get_profile_cubit.dart';

class CustomHeaderProfile extends StatefulWidget {
  const CustomHeaderProfile({super.key});

  @override
  State<CustomHeaderProfile> createState() => _CustomHeaderProfileState();
}

class _CustomHeaderProfileState extends State<CustomHeaderProfile> {
  @override
  void initState() {
    super.initState();
    context.read<GetProfileCubit>().getProfile();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetProfileCubit, BaseState<GetProfileModel>>(
      builder: (context, state) {
        if (state.status == Status.loading) {
          return const _ProfileShimmer();
        }

        if (state.status == Status.failure) {
          return Padding(
            padding: EdgeInsets.only(top: 140.h),
            child: Column(
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  color: AppColors.error,
                  size: 40.sp,
                ),
                SizedBox(height: 10.h),
                Text(
                  state.failure?.message ?? 'common.error'.tr(),
                  style: AppTextTheme.body2,
                ),
                SizedBox(height: 14.h),
                SizedBox(
                  width: 180.w,
                  child: ElevatedButton(
                    onPressed: () =>
                        context.read<GetProfileCubit>().getProfile(),
                    child: Text('common.retry'.tr()),
                  ),
                ),
              ],
            ),
          );
        }

        final profile = state.data;
        if (profile == null) return const SizedBox();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _IdentityHero(profile: profile),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 120.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionLabel('settings.preferences'.tr()),
                  TileGroup(
                    children: [
                      SettingsTile(
                        icon: Icons.palette_rounded,
                        title: 'settings.title'.tr(),
                        subtitle: 'profile.settings_sub'.tr(),
                        onTap: () => context.push(AppRouter.settings),
                      ),
                      SettingsTile(
                        icon: Icons.shield_moon_rounded,
                        tint: AppColors.accentTeal,
                        title: 'privacy.title'.tr(),
                        subtitle: 'profile.privacy_sub'.tr(),
                        onTap: () => context.push(AppRouter.privacy),
                      ),
                    ],
                  ),
                  SectionLabel('settings.account'.tr()),
                  TileGroup(
                    children: [
                      SettingsTile(
                        icon: Icons.receipt_long_rounded,
                        tint: AppColors.highlight,
                        title: 'profile.view_statement'.tr(),
                        subtitle: 'profile.view_statement_sub'.tr(),
                        onTap: () => context.go(AppRouter.statement),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),
                  const LogoutButton(),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Full-bleed ink header: avatar with saffron ring, name, phone, rating,
/// and a three-column stats strip.
class _IdentityHero extends StatelessWidget {
  const _IdentityHero({required this.profile});

  final GetProfileModel profile;

  @override
  Widget build(BuildContext context) {
    final name = profile.fullName.trim();
    final initial = name.isEmpty ? '?' : name.characters.first;
    final top = MediaQuery.of(context).padding.top;
    final imageUrl = profile.imageUrl;
    // Shown when there is no photo, while it loads, and if it fails to load.
    final initialText = Text(
      initial,
      style: AppTextTheme.display2.copyWith(
        color: const Color(0xff3B2DB8),
        height: 1.2,
      ),
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36.r)),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            top: -80.h,
            start: -60.w,
            child: Container(
              width: 220.w,
              height: 220.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.mainAppColor.withValues(alpha: 0.35),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, top + 16.h, 20.w, 22.h),
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    'profile.title'.tr(),
                    style: AppTextTheme.captionBold.copyWith(
                      color: AppColors.onInkMuted,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                SizedBox(height: 14.h),
                Container(
                  padding: EdgeInsets.all(3.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.highlight, width: 2.5),
                  ),
                  child: CircleAvatar(
                    radius: 40.r,
                    backgroundColor: Colors.white,
                    child: imageUrl == null || imageUrl.isEmpty
                        ? initialText
                        : ClipOval(
                            child: CachedNetworkImage(
                              imageUrl: imageUrl,
                              width: 80.r,
                              height: 80.r,
                              fit: BoxFit.cover,
                              placeholder: (_, _) => Center(child: initialText),
                              errorWidget: (_, _, _) =>
                                  Center(child: initialText),
                            ),
                          ),
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.h2.copyWith(color: Colors.white),
                ),
                SizedBox(height: 2.h),
                Text(
                  profile.phoneNumber,
                  textDirection: TextDirection.ltr,
                  style: AppTextTheme.caption.copyWith(
                    color: AppColors.onInkMuted,
                  ),
                ),
                SizedBox(height: 10.h),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8.w,
                  runSpacing: 6.h,
                  children: [
                    _chip(
                      Icons.star_rounded,
                      profile.ratingText.isEmpty
                          ? profile.rating
                          : '${profile.rating} · ${profile.ratingText}',
                      iconColor: AppColors.highlight,
                    ),
                    if (profile.address.isNotEmpty)
                      _chip(Icons.location_on_rounded, profile.address),
                  ],
                ),
                SizedBox(height: 20.h),
                Container(
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      children: [
                        _stat(
                          profile.activeContractsCount.toString(),
                          'profile.active_contracts'.tr(),
                        ),
                        _divider(),
                        _stat(
                          '${profile.totalDebt} ${'common.sar'.tr()}',
                          'profile.total_debt'.tr(),
                          private: true,
                        ),
                        _divider(),
                        _stat(profile.durationText, 'profile.since'.tr()),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => VerticalDivider(
    width: 1,
    thickness: 1,
    color: Colors.white.withValues(alpha: 0.1),
  );

  Widget _stat(String value, String label, {bool private = false}) {
    final style = AppTextTheme.body2.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.bold,
    );
    return Expanded(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.w),
        child: Column(
          children: [
            private
                ? PrivateAmount(value, style: style)
                : Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                  ),
            SizedBox(height: 2.h),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTextTheme.caption.copyWith(
                color: AppColors.onInkMuted,
                fontSize: 10.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String text, {Color? iconColor}) => Container(
    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(20.r),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14.sp, color: iconColor ?? AppColors.onInkMuted),
        SizedBox(width: 4.w),
        Text(text, style: AppTextTheme.caption.copyWith(color: Colors.white)),
      ],
    ),
  );
}

class _ProfileShimmer extends StatelessWidget {
  const _ProfileShimmer();

  @override
  Widget build(BuildContext context) {
    Widget box(double h, {double? w, double r = 20}) => Container(
      height: h,
      width: w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(r.r),
      ),
    );

    return Shimmer.fromColors(
      baseColor: AppColors.bgTertiary,
      highlightColor: AppColors.bgSecondary,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16.w,
          MediaQuery.of(context).padding.top + 12.h,
          16.w,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            box(28.h, w: 120.w, r: 8),
            SizedBox(height: 14.h),
            box(130.h, r: 24),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(child: box(90.h)),
                SizedBox(width: 8.w),
                Expanded(child: box(90.h)),
                SizedBox(width: 8.w),
                Expanded(child: box(90.h)),
              ],
            ),
            SizedBox(height: 12.h),
            box(160.h),
          ],
        ),
      ),
    );
  }
}
