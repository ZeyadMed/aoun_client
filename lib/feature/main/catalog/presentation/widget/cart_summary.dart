part of 'widgets.dart';

/// Sticky bottom panel with the cart totals and the checkout button.
class CartSummary extends StatelessWidget {
  final CartModel cart;
  final VoidCallback onCompleteOrder;

  const CartSummary({
    super.key,
    required this.cart,
    required this.onCompleteOrder,
  });

  @override
  Widget build(BuildContext context) {
    final sar = 'common.sar'.tr();
    return Container(
      padding: EdgeInsets.fromLTRB(
        20.w,
        18.h,
        20.w,
        MediaQuery.of(context).padding.bottom + 14.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: AppColors.isDark ? 0.3 : 0.12,
            ),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _SummaryRow(
            label: 'cart.items_count'.tr(),
            value: '${cart.totalItems}',
          ),
          if (cart.totalDownPayment > 0) ...[
            SizedBox(height: 8.h),
            _SummaryRow(
              label: 'cart.total_down'.tr(),
              value: '${_formatMoney(cart.totalDownPayment)} $sar',
            ),
          ],
          if (cart.totalMonthlyInstallment > 0) ...[
            SizedBox(height: 8.h),
            _SummaryRow(
              label: 'cart.monthly'.tr(),
              value: '${_formatMoney(cart.totalMonthlyInstallment)} $sar',
              color: AppColors.highlight,
            ),
          ],
          Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Divider(
              height: 1,
              color: Colors.white.withValues(alpha: 0.1),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'cart.total'.tr(),
                      style: AppTextTheme.caption.copyWith(
                        color: AppColors.onInkMuted,
                      ),
                    ),
                    Text(
                      '${_formatMoney(cart.totalAmount)} $sar',
                      style: AppTextTheme.h2.copyWith(
                        color: Colors.white,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: ElevatedButton(
                  onPressed: onCompleteOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.highlight,
                    foregroundColor: const Color(0xff17152B),
                  ),
                  child: Text(
                    'cart.confirm_order'.tr(),
                    style: AppTextTheme.button.copyWith(
                      color: const Color(0xff17152B),
                    ),
                    maxLines: 1,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _SummaryRow({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextTheme.caption.copyWith(color: AppColors.onInkMuted),
          ),
        ),
        Text(
          value,
          style: AppTextTheme.body2.copyWith(
            color: color ?? Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
