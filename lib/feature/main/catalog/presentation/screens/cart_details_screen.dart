part of '../widget/widgets.dart';

class CartDetailsScreen extends StatelessWidget {
  const CartDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<CreateOrderCubit>(
          create: (_) => getIt<CreateOrderCubit>(),
        ),
      ],
      // GetCartCubit comes from the main shell; refresh it on open.
      child: const _RefreshCartOnOpen(child: _CartDetailsView()),
    );
  }
}

class _RefreshCartOnOpen extends StatefulWidget {
  const _RefreshCartOnOpen({required this.child});

  final Widget child;

  @override
  State<_RefreshCartOnOpen> createState() => _RefreshCartOnOpenState();
}

class _RefreshCartOnOpenState extends State<_RefreshCartOnOpen> {
  @override
  void initState() {
    super.initState();
    context.read<GetCartCubit>().getCart();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _CartDetailsView extends StatelessWidget {
  const _CartDetailsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(
          MediaQuery.of(context).padding.top + 96.h,
        ),
        child: PageTopBar(
          title: 'cart.title'.tr(),
          showBack: true,
          trailing: BlocBuilder<GetCartCubit, BaseState<CartModel>>(
            builder: (context, state) {
              final hasItems = (state.data?.items.isNotEmpty ?? false);
              if (!hasItems) return const SizedBox.shrink();
              return IconButton(
                tooltip: 'cart.clear'.tr(),
                icon: Icon(
                  Icons.delete_sweep_outlined,
                  color: AppColors.highlight,
                ),
                onPressed: () => _confirmClearCart(context),
              );
            },
          ),
        ),
      ),
      body: BlocBuilder<GetCartCubit, BaseState<CartModel>>(
        builder: (context, state) {
          // Keep showing the current cart while it refreshes after an edit.
          if ((state.status == Status.loading && state.data == null) ||
              state.status == Status.initial) {
            return const CartShimmer();
          }
          if (state.status == Status.failure) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 60.h),
              child: FailureWidget(
                errorMessage: state.errorMessage ?? 'common.error'.tr(),
                onRetry: () async => context.read<GetCartCubit>().getCart(),
              ),
            );
          }

          final cart = state.data;
          final items = cart?.items ?? const [];

          if (items.isEmpty) return const CartEmptyState();

          return Column(
            children: [
              Expanded(
                child: BouncingRefresh(
                  onRefresh: () => context.read<GetCartCubit>().getCart(),
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => SizedBox(height: 12.h),
                    itemBuilder: (_, i) => CartItemTile(
                      item: items[i],
                      onEdit: () => _openEditDialog(context, items[i]),
                      onDelete: () => _confirmDeleteItem(context, items[i]),
                      onQuantityChanged: (q) =>
                          _changeQuantity(context, items[i], q),
                    ),
                  ),
                ),
              ),
              CartSummary(
                cart: cart!,
                onCompleteOrder: () => _openPlaceOrderDialog(context),
              ),
            ],
          );
        },
      ),
    );
  }

  // ─── Edit ────────────────────────────────────────────────────────
  void _openEditDialog(BuildContext context, CartItemModel item) {
    final cubit = context.read<GetCartCubit>();
    final messenger = ScaffoldMessenger.of(context);
    showDialog(
      context: context,
      builder: (_) => PaymentMethodDialog(
        productId: item.productId,
        initialQuantity: item.quantity,
        maxQuantity: 99,
        initialPaymentMethod: item.isInstallment
            ? OrderPaymentMethod.installment
            : OrderPaymentMethod.cash,
        initialInstallmentMonths: item.installmentMonths ?? 6,
        title: 'cart.edit_title'.tr(),
        onConfirm: (method, months, quantity) async {
          final result = await cubit.updateItem(
            item.id,
            UpdateCartItemModel(
              quantity: quantity,
              paymentMethod: method,
              installmentMonths: method == OrderPaymentMethod.cash ? 0 : months,
            ),
          );
          _showResultSnack(messenger, result, 'cart.edited'.tr());
        },
      ),
    );
  }

  // ─── Quantity stepper ───────────────────────────────────────────
  void _changeQuantity(BuildContext context, CartItemModel item, int qty) {
    if (qty < 1) {
      _confirmDeleteItem(context, item);
      return;
    }
    final cubit = context.read<GetCartCubit>();
    final messenger = ScaffoldMessenger.of(context);
    cubit
        .updateItem(
          item.id,
          UpdateCartItemModel(
            quantity: qty,
            paymentMethod: item.isInstallment
                ? OrderPaymentMethod.installment
                : OrderPaymentMethod.cash,
            installmentMonths: item.isInstallment
                ? (item.installmentMonths ?? 0)
                : 0,
          ),
        )
        .then(
          (result) => result.fold(
            (failure) => messenger.showSnackBar(
              SnackBar(
                content: Text(failure.message),
                backgroundColor: AppColors.error,
              ),
            ),
            (_) {},
          ),
        );
  }

  // ─── Delete one ──────────────────────────────────────────────────
  void _confirmDeleteItem(BuildContext context, CartItemModel item) {
    final cubit = context.read<GetCartCubit>();
    final messenger = ScaffoldMessenger.of(context);
    ConfirmDialog.show(
      context: context,
      title: 'cart.delete_title'.tr(),
      message: 'cart.delete_msg'.tr(namedArgs: {'name': item.productName}),
      confirmLabel: 'cart.delete'.tr(),
      icon: Icons.delete_outline_rounded,
      onConfirm: () async {
        final result = await cubit.deleteItem(item.id);
        _showResultSnack(messenger, result, 'cart.deleted'.tr());
      },
    );
  }

  // ─── Clear all ───────────────────────────────────────────────────
  void _confirmClearCart(BuildContext context) {
    final cubit = context.read<GetCartCubit>();
    final messenger = ScaffoldMessenger.of(context);
    ConfirmDialog.show(
      context: context,
      title: 'cart.clear'.tr(),
      message: 'cart.clear_msg'.tr(),
      confirmLabel: 'cart.clear_action'.tr(),
      icon: Icons.remove_shopping_cart_outlined,
      onConfirm: () async {
        final result = await cubit.clearCart();
        _showResultSnack(messenger, result, 'cart.cleared'.tr());
      },
    );
  }

  // ─── Place order ─────────────────────────────────────────────────
  void _openPlaceOrderDialog(BuildContext context) {
    final orderCubit = context.read<CreateOrderCubit>();
    final cartCubit = context.read<GetCartCubit>();
    final messenger = ScaffoldMessenger.of(context);
    PlaceOrderDialog.show(
      context: context,
      onConfirm: (request) async {
        final result = await orderCubit.createOrder(request);
        result.fold(
          (failure) {
            messenger.showSnackBar(
              SnackBar(
                content: Text(failure.message),
                backgroundColor: AppColors.error,
              ),
            );
          },
          (_) {
            cartCubit.getCart();
            messenger.showSnackBar(
              SnackBar(
                content: Text('cart.order_confirmed'.tr()),
                backgroundColor: AppColors.success,
              ),
            );
            context.go('/home');
          },
        );
      },
    );
  }

  // ─── Helpers ─────────────────────────────────────────────────────
  void _showResultSnack(
    ScaffoldMessengerState messenger,
    Either<Failure, Null> result,
    String successMessage,
  ) {
    result.fold(
      (failure) => messenger.showSnackBar(
        SnackBar(
          content: Text(failure.message),
          backgroundColor: AppColors.error,
        ),
      ),
      (_) => messenger.showSnackBar(
        SnackBar(
          content: Text(successMessage),
          backgroundColor: AppColors.success,
        ),
      ),
    );
  }
}
