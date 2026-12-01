part of 'widgets.dart';

class CategoryChips extends StatelessWidget {
  final List<String> chips;
  final int selected;
  final ValueChanged<int> onSelect;

  const CategoryChips({
    super.key,
    required this.chips,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<GetCatagoryCubit>(),
      child: BlocBuilder<GetCatagoryCubit, BaseState<List<GetCategoryModel>>>(
        builder: (context, state) {
          final categoriesWithAll = [
            GetCategoryModel(id: 0, name: 'catalog.all'.tr()),
            ...?state.data,
          ];
          return SizedBox(
            height: 38.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              itemCount: categoriesWithAll.length,
              separatorBuilder: (_, _) => SizedBox(width: 8.w),
              itemBuilder: (_, i) {
                final cat = categoriesWithAll[i];
                final isSelected = cat.id == selected;
                return GestureDetector(
                  onTap: () => onSelect(cat.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    alignment: Alignment.center,
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.ink : AppColors.bgSecondary,
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Text(
                      isSelected ? '●  ${cat.name}' : cat.name,
                      style: AppTextTheme.caption.copyWith(
                        color: isSelected
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
