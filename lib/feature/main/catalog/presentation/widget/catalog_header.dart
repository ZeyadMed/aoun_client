part of 'widgets.dart';

class CatalogHeader extends StatelessWidget {
  final int cartCount;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  const CatalogHeader({
    super.key,
    required this.cartCount,
    required this.searchController,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    return PageTopBar(
      title: 'catalog.title'.tr(),
      subtitle: 'catalog.subtitle'.tr(),
      trailing: _CartIconBadge(count: cartCount),
      bottom: TextField(
        controller: searchController,
        onChanged: onSearchChanged,
        textInputAction: TextInputAction.search,
        style: AppTextTheme.body2.copyWith(color: Colors.white),
        cursorColor: AppColors.highlight,
        decoration: InputDecoration(
          hintText: 'catalog.search_hint'.tr(),
          hintStyle: AppTextTheme.body2.copyWith(color: AppColors.onInkMuted),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 22.sp,
            color: AppColors.onInkMuted,
          ),
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.08),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18.r),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18.r),
            borderSide: BorderSide(color: AppColors.highlight, width: 1.5),
          ),
          contentPadding: EdgeInsets.symmetric(vertical: 12.h),
        ),
      ),
    );
  }
}

class _CartIconBadge extends StatelessWidget {
  final int count;
  const _CartIconBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.1),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => context.push('/catalog/cart'),
        child: SizedBox(
          width: 46.w,
          height: 46.w,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.shopping_bag_outlined,
                color: Colors.white,
                size: 22.sp,
              ),
              if (count > 0)
                PositionedDirectional(
                  top: -2.h,
                  end: -2.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 5.w),
                    constraints: BoxConstraints(
                      minWidth: 20.w,
                      minHeight: 20.w,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.highlight,
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(color: AppColors.ink, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$count',
                      style: AppTextTheme.captionBold.copyWith(
                        color: const Color(0xff17152B),
                        fontSize: 9.sp,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
