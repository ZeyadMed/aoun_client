import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:aoun_client/core/bloc/paginated_bloc/exports.dart';
import 'package:aoun_client/core/http/http.dart';
import 'package:aoun_client/core/router/app_router.dart';
import 'package:aoun_client/core/service_locator/service_locator.dart';
import 'package:aoun_client/core/theme/app_colors.dart';
import 'package:aoun_client/core/theme/app_text_theme.dart';
import 'package:aoun_client/feature/main/catalog/data/model/get_product_model.dart';
import 'package:aoun_client/feature/main/catalog/presentation/bloc/get_product_cubit.dart';

/// One welcome card shown instead of two empty sections when the user has
/// no contracts and no payments yet.
class WelcomeShopCard extends StatelessWidget {
  const WelcomeShopCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('home.welcome_title'.tr(), style: AppTextTheme.h4),
                SizedBox(height: 6.h),
                Text(
                  'home.welcome_sub'.tr(),
                  style: AppTextTheme.caption.copyWith(height: 1.6),
                ),
                SizedBox(height: 14.h),
                SizedBox(
                  height: 40.h,
                  child: ElevatedButton.icon(
                    onPressed: () => context.go(AppRouter.catalog),
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(0, 40.h),
                      padding: EdgeInsets.symmetric(horizontal: 18.w),
                    ),
                    icon: Icon(Icons.shopping_bag_rounded, size: 18.sp),
                    label: Text(
                      'home.shop_now'.tr(),
                      style: AppTextTheme.captionBold.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Container(
            width: 84.w,
            height: 84.w,
            decoration: BoxDecoration(
              color: AppColors.mainLight,
              borderRadius: BorderRadius.circular(26.r),
            ),
            child: Icon(
              Icons.local_mall_rounded,
              size: 40.sp,
              color: AppColors.mainAppColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal strip of the first catalog products.
class FeaturedProducts extends StatelessWidget {
  const FeaturedProducts({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<GetProductCubit>()..add(const LoadFirstPage<GetProductModel>()),
      child: BlocBuilder<GetProductCubit, BaseState<GetProductModel>>(
        builder: (context, state) {
          final items = state.items.take(8).toList();
          if (items.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('home.featured'.tr(), style: AppTextTheme.h4),
                  ),
                  TextButton(
                    onPressed: () => context.go(AppRouter.catalog),
                    child: Text('home.see_all'.tr()),
                  ),
                ],
              ),
              SizedBox(height: 4.h),
              SizedBox(
                height: 190.h,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  itemCount: items.length,
                  separatorBuilder: (_, _) => SizedBox(width: 10.w),
                  itemBuilder: (_, i) => _MiniProduct(item: items[i]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MiniProduct extends StatelessWidget {
  const _MiniProduct({required this.item});

  final GetProductModel item;

  String? get _image {
    final path = item.imageUrl;
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http')) return path;
    final base = Endpoints.baseUrl.endsWith('/')
        ? Endpoints.baseUrl.substring(0, Endpoints.baseUrl.length - 1)
        : Endpoints.baseUrl;
    return path.startsWith('/') ? '$base$path' : '$base/$path';
  }

  @override
  Widget build(BuildContext context) {
    final plans = item.installmentPlans;
    final monthly = plans.isEmpty
        ? null
        : plans
              .map((p) => p.monthlyInstallment)
              .reduce((a, b) => a < b ? a : b);
    final price = NumberFormat.decimalPattern().format(
      (monthly ?? item.cashPrice).round(),
    );

    return Material(
      color: AppColors.bgSecondary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20.r),
        onTap: () => context.go(AppRouter.catalog),
        child: SizedBox(
          width: 140.w,
          child: Padding(
            padding: EdgeInsets.all(8.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 100.h,
                  width: double.infinity,
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: AppColors.mainLight.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: _image != null
                      ? CachedNetworkImage(
                          imageUrl: _image!,
                          fit: BoxFit.contain,
                          errorWidget: (_, _, _) => _placeholder(),
                        )
                      : _placeholder(),
                ),
                SizedBox(height: 8.h),
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.captionBold.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: price,
                        style: AppTextTheme.captionBold.copyWith(
                          color: AppColors.mainAppColor,
                          fontSize: 14.sp,
                        ),
                      ),
                      TextSpan(
                        text: monthly != null
                            ? ' ${'common.sar'.tr()} ${'catalog.per_month'.tr()}'
                            : ' ${'common.sar'.tr()}',
                        style: AppTextTheme.caption.copyWith(fontSize: 10.sp),
                      ),
                    ],
                  ),
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _placeholder() => Center(
    child: Icon(
      Icons.shopping_bag_rounded,
      size: 28.sp,
      color: AppColors.mainAppColor.withValues(alpha: 0.5),
    ),
  );
}
