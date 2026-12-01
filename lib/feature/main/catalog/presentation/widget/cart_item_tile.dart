part of 'widgets.dart';

class CartItemTile extends StatelessWidget {
  final CartItemModel item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<int>? onQuantityChanged;

  const CartItemTile({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
    this.onQuantityChanged,
  });

  @override
  Widget build(BuildContext context) {
    final sar = 'common.sar'.tr();
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CartItemThumbnail(imageUrl: item.imageUrl),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.productName,
                      style: AppTextTheme.body2.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 6.h),
                    _MethodChip(
                      isInstallment: item.isInstallment,
                      months: item.installmentMonths,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 6.w),
              PopupMenuButton<int>(
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: AppColors.textSecondary,
                  size: 20.sp,
                ),
                color: AppColors.bgSecondary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
                onSelected: (v) => v == 0 ? onEdit() : onDelete(),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 0,
                    child: _MenuRow(
                      icon: Icons.edit_outlined,
                      label: 'cart.edit_title'.tr(),
                      color: AppColors.textPrimary,
                    ),
                  ),
                  PopupMenuItem(
                    value: 1,
                    child: _MenuRow(
                      icon: Icons.delete_outline_rounded,
                      label: 'cart.delete'.tr(),
                      color: AppColors.error,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (item.isInstallment &&
              item.monthlyInstallment != null &&
              item.installmentMonths != null) ...[
            SizedBox(height: 10.h),
            _InstallmentBreakdown(
              downPayment: item.downPayment,
              monthlyInstallment: item.monthlyInstallment!,
            ),
          ],
          SizedBox(height: 10.h),
          Divider(height: 1, color: AppColors.border),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'cart.unit_price'.tr(
                        namedArgs: {
                          'amount': '${_formatMoney(item.unitPrice)} $sar',
                        },
                      ),
                      style: AppTextTheme.caption.copyWith(fontSize: 10.sp),
                    ),
                    Text(
                      '${_formatMoney(item.lineTotal)} $sar',
                      style: AppTextTheme.h4.copyWith(
                        color: AppColors.mainAppColor,
                      ),
                    ),
                  ],
                ),
              ),
              _QuantityStepper(
                quantity: item.quantity,
                onChanged: onQuantityChanged,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18.sp, color: color),
        SizedBox(width: 10.w),
        Text(label, style: AppTextTheme.body2.copyWith(color: color)),
      ],
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({required this.quantity, required this.onChanged});

  final int quantity;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData icon, int next) => Material(
      color: AppColors.bgSecondary,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onChanged == null ? null : () => onChanged!(next),
        child: SizedBox(
          width: 30.w,
          height: 30.w,
          child: Icon(icon, size: 16.sp, color: AppColors.textPrimary),
        ),
      ),
    );

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.bgTertiary,
        borderRadius: BorderRadius.circular(30.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn(
            quantity <= 1 ? Icons.delete_outline_rounded : Icons.remove_rounded,
            quantity - 1,
          ),
          SizedBox(
            width: 32.w,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          btn(Icons.add_rounded, quantity + 1),
        ],
      ),
    );
  }
}

class _CartItemThumbnail extends StatelessWidget {
  final String? imageUrl;
  const _CartItemThumbnail({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72.w,
      height: 72.w,
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        color: AppColors.bgTertiary,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: imageUrl != null && imageUrl!.isNotEmpty
          ? CachedNetworkImage(
              imageUrl: imageUrl!,
              fit: BoxFit.contain,
              placeholder: (_, _) => Center(
                child: SizedBox(
                  width: 18.w,
                  height: 18.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.mainAppColor.withValues(alpha: 0.5),
                  ),
                ),
              ),
              errorWidget: (_, _, _) => const _ThumbnailPlaceholder(),
            )
          : const _ThumbnailPlaceholder(),
    );
  }
}

class _ThumbnailPlaceholder extends StatelessWidget {
  const _ThumbnailPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.image_outlined,
      color: AppColors.mainAppColor.withValues(alpha: 0.35),
      size: 28.sp,
    );
  }
}

class _MethodChip extends StatelessWidget {
  final bool isInstallment;
  final int? months;

  const _MethodChip({required this.isInstallment, required this.months});

  @override
  Widget build(BuildContext context) {
    final color = isInstallment ? AppColors.accentTeal : AppColors.mainAppColor;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: isInstallment ? AppColors.tealLight : AppColors.mainLight,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isInstallment
                ? Icons.calendar_month_rounded
                : Icons.payments_rounded,
            size: 12.sp,
            color: color,
          ),
          SizedBox(width: 4.w),
          Text(
            isInstallment
                ? 'cart.installment_months'.tr(
                    namedArgs: {'months': '${months ?? 0}'},
                  )
                : 'cart.cash'.tr(),
            style: AppTextTheme.captionBold.copyWith(
              color: color,
              fontSize: 10.sp,
            ),
          ),
        ],
      ),
    );
  }
}

class _InstallmentBreakdown extends StatelessWidget {
  final num? downPayment;
  final num monthlyInstallment;

  const _InstallmentBreakdown({
    required this.downPayment,
    required this.monthlyInstallment,
  });

  @override
  Widget build(BuildContext context) {
    final sar = 'common.sar'.tr();
    Widget cell(String label, String value, Color color) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextTheme.caption.copyWith(fontSize: 10.sp)),
          Text(value, style: AppTextTheme.captionBold.copyWith(color: color)),
        ],
      ),
    );

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.bgTertiary,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          if (downPayment != null)
            cell(
              'cart.down_payment'.tr(),
              '${_formatMoney(downPayment!)} $sar',
              AppColors.textPrimary,
            ),
          cell(
            'cart.monthly'.tr(),
            '${_formatMoney(monthlyInstallment)} $sar',
            AppColors.accentTeal,
          ),
        ],
      ),
    );
  }
}
