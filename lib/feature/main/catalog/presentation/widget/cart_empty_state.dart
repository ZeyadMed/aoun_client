part of 'widgets.dart';

class CartEmptyState extends StatelessWidget {
  const CartEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.rotate(
              angle: -0.08,
              child: Container(
                width: 110.w,
                height: 110.w,
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(34.r),
                ),
                child: Icon(
                  Icons.shopping_bag_outlined,
                  color: AppColors.highlight,
                  size: 46.sp,
                ),
              ),
            ),
            SizedBox(height: 20.h),
            Text('cart.empty'.tr(), style: AppTextTheme.h3),
            SizedBox(height: 6.h),
            Text(
              'cart.empty_sub'.tr(),
              textAlign: TextAlign.center,
              style: AppTextTheme.body2.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: 22.h),
            ElevatedButton(
              onPressed: () => context.go('/catalog'),
              child: Text('cart.browse'.tr(), style: AppTextTheme.button),
            ),
          ],
        ),
      ),
    );
  }
}
