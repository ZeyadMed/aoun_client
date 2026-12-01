part of 'widgets.dart';

String _formatMoney(num value) => value
    .toStringAsFixed(value.truncateToDouble() == value ? 0 : 2)
    .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');

class ProductCard extends StatelessWidget {
  final GetProductModel item;
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const ProductCard({
    super.key,
    required this.item,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
  });

  bool get inCart => quantity > 0;

  String? _resolveImage() {
    final path = item.imageUrl;
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http')) return path;
    final base = Endpoints.baseUrl.endsWith('/')
        ? Endpoints.baseUrl.substring(0, Endpoints.baseUrl.length - 1)
        : Endpoints.baseUrl;
    return path.startsWith('/') ? '$base$path' : '$base/$path';
  }

  /// Cheapest monthly plan, shown as "from X / month".
  InstallmentPlanModel? get _bestPlan {
    if (item.installmentPlans.isEmpty) return null;
    return item.installmentPlans.reduce(
      (a, b) => a.monthlyInstallment <= b.monthlyInstallment ? a : b,
    );
  }

  @override
  Widget build(BuildContext context) {
    final stock = item.availableQuantity;
    final isOut = stock <= 0;
    final isLow = stock > 0 && stock <= 2;
    final plan = _bestPlan;
    final sar = 'common.sar'.tr();

    void add() {
      HapticFeedback.lightImpact();
      onIncrement();
    }

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 220),
      // Sold-out products stay visible but faded instead of a dead button.
      opacity: isOut ? 0.55 : 1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(26.r),
          border: Border.all(
            color: inCart ? AppColors.highlight : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ProductImage(
              imageUrl: _resolveImage(),
              // One badge only, and only when stock needs attention.
              stockBadge: isOut || isLow
                  ? _StockBadge(isOut: isOut, isLow: isLow, stock: stock)
                  : null,
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(12.w, 0, 10.w, 10.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: AppTextTheme.body2.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Installment-first pricing: monthly is the
                              // headline, cash price is secondary.
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: _formatMoney(
                                          plan?.monthlyInstallment ??
                                              item.cashPrice,
                                        ),
                                        style: AppTextTheme.h4.copyWith(
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 16.sp,
                                          height: 1.2,
                                        ),
                                      ),
                                      TextSpan(
                                        text: plan != null
                                            ? ' $sar ${'catalog.per_month'.tr()}'
                                            : ' $sar',
                                        style: AppTextTheme.caption.copyWith(
                                          fontSize: 10.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (plan != null)
                                Text(
                                  '${'catalog.cash'.tr()} ${_formatMoney(item.cashPrice)} $sar',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextTheme.caption.copyWith(
                                    fontSize: 10.sp,
                                    height: 1.3,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        SizedBox(width: 6.w),
                        if (!isOut)
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            transitionBuilder: (child, anim) =>
                                ScaleTransition(scale: anim, child: child),
                            child: inCart
                                ? _QuantityPill(
                                    key: const ValueKey('qty'),
                                    quantity: quantity,
                                    maxQuantity: stock,
                                    onIncrement: add,
                                    onDecrement: onDecrement,
                                  )
                                : _RoundButton(
                                    key: const ValueKey('add'),
                                    icon: Icons.add_rounded,
                                    onTap: add,
                                  ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _RoundButton({super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(13.r),
    );
    return Material(
      color: enabled ? AppColors.ink : AppColors.bgTertiary,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: onTap,
        child: SizedBox(
          width: 38.w,
          height: 38.w,
          child: Icon(
            icon,
            size: 20.sp,
            color: enabled ? AppColors.highlight : AppColors.textHint,
          ),
        ),
      ),
    );
  }
}

/// Compact "− n +" pill shown once the product is in the cart.
class _QuantityPill extends StatelessWidget {
  final int quantity;
  final int maxQuantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const _QuantityPill({
    super.key,
    required this.quantity,
    required this.maxQuantity,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final canIncrement = quantity < maxQuantity;
    return Container(
      height: 36.w,
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(13.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PillIcon(icon: Icons.remove_rounded, onTap: onDecrement),
          Text(
            '$quantity',
            style: AppTextTheme.captionBold.copyWith(
              color: Colors.white,
              fontSize: 13.sp,
            ),
          ),
          _PillIcon(
            icon: Icons.add_rounded,
            onTap: canIncrement ? onIncrement : null,
          ),
        ],
      ),
    );
  }
}

class _PillIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _PillIcon({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: SizedBox(
        width: 28.w,
        height: 36.w,
        child: Icon(
          icon,
          size: 16.sp,
          color: onTap == null
              ? Colors.white.withValues(alpha: 0.3)
              : AppColors.highlight,
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String? imageUrl;
  final Widget? stockBadge;

  const _ProductImage({required this.imageUrl, required this.stockBadge});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(8.w),
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            height: 118.h,
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.bgTertiary,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: imageUrl != null
                ? CachedNetworkImage(
                    imageUrl: imageUrl!,
                    fit: BoxFit.contain,
                    placeholder: (_, _) => Center(
                      child: SizedBox(
                        width: 20.w,
                        height: 20.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.mainAppColor.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                    errorWidget: (_, _, _) => const _PlaceholderIcon(),
                  )
                : const _PlaceholderIcon(),
          ),
          if (stockBadge != null)
            PositionedDirectional(top: 6.h, start: 6.w, child: stockBadge!),
        ],
      ),
    );
  }
}

class _PlaceholderIcon extends StatelessWidget {
  const _PlaceholderIcon();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 56.w,
        height: 56.w,
        decoration: BoxDecoration(
          color: AppColors.bgSecondary,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.shopping_bag_rounded,
          size: 26.sp,
          color: AppColors.highlight,
        ),
      ),
    );
  }
}

class _StockBadge extends StatelessWidget {
  final bool isOut;
  final bool isLow;
  final int stock;

  const _StockBadge({
    required this.isOut,
    required this.isLow,
    required this.stock,
  });

  @override
  Widget build(BuildContext context) {
    final args = {'count': '$stock'};
    final (fg, label) = isOut
        ? (AppColors.error, 'catalog.sold_out'.tr())
        : isLow
        ? (AppColors.warning, 'catalog.low_stock'.tr(namedArgs: args))
        : (AppColors.success, 'catalog.in_stock'.tr(namedArgs: args));

    return _Badge(label: label, color: fg, background: AppColors.bgSecondary);
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  final Color background;

  const _Badge({
    required this.label,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5.w,
            height: 5.w,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: 4.w),
          Text(
            label,
            style: AppTextTheme.captionBold.copyWith(
              color: color,
              fontSize: 9.sp,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
