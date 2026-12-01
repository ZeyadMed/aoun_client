part of 'widgets.dart';

class ProductsShimmer extends StatelessWidget {
  final int itemCount;
  const ProductsShimmer({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10.h,
        crossAxisSpacing: 10.w,
        mainAxisExtent: 236.h,
      ),
      itemBuilder: (_, _) => Container(
        decoration: BoxDecoration(
          color: AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(20.r),
        ),
        clipBehavior: Clip.antiAlias,
        // Mirrors ProductCard: image tile, name, price row.
        child: Padding(
          padding: EdgeInsets.all(8.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomShimmerWidget(height: 112.h, width: double.infinity),
              SizedBox(height: 10.h),
              CustomShimmerWidget(height: 12.h, width: 100.w),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomShimmerWidget(height: 16.h, width: 80.w),
                        SizedBox(height: 4.h),
                        CustomShimmerWidget(height: 9.h, width: 60.w),
                      ],
                    ),
                  ),
                  CustomShimmerWidget(height: 36.w, width: 36.w),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
