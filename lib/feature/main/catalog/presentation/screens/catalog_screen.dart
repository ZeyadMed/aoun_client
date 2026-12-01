part of '../widget/widgets.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<GetProductCubit>(
          create: (_) =>
              getIt<GetProductCubit>()
                ..add(const LoadFirstPage<GetProductModel>()),
        ),
        // GetCartCubit comes from the main shell (shared with the nav badge).
      ],
      child: const _CatalogView(),
    );
  }
}

class _CatalogView extends StatefulWidget {
  const _CatalogView();

  @override
  State<_CatalogView> createState() => _CatalogViewState();
}

class _CatalogViewState extends State<_CatalogView> {
  int _chipIdx = 0;
  final _search = TextEditingController();
  Timer? _searchDebounce;
  DateTime? _lastSearchAt;
  final _chips = [
    'catalog.all',
    'catalog.phones',
    'catalog.appliances',
    'catalog.laptops',
    'catalog.furniture',
    'catalog.screens',
  ];
  final _scroll = ScrollController();

  final Map<int, int> _cartItems = {};

  int get _cartCount => _cartItems.values.fold<int>(0, (sum, qty) => sum + qty);

  num _cartTotal(List<GetProductModel> items) => items
      .where((i) => _cartItems.containsKey(i.id))
      .fold<num>(0, (s, i) => s + (i.cashPrice * (_cartItems[i.id] ?? 0)));

  void _increment(GetProductModel item) {
    final currentQty = _cartItems[item.id] ?? 0;
    final remaining = item.availableQuantity - currentQty;
    if (remaining <= 0) return;
    showDialog(
      context: context,
      builder: (ctx) => PaymentMethodDialog(
        productId: item.id,
        initialQuantity: 1,
        maxQuantity: remaining,
        onConfirm: (paymentMethod, months, quantity) {
          _addToCart(
            productId: item.id,
            quantity: quantity,
            paymentMethod: paymentMethod,
            installmentMonths: months,
          );
        },
      ),
    );
  }

  Future<void> _addToCart({
    required int productId,
    required int quantity,
    required OrderPaymentMethod paymentMethod,
    required int installmentMonths,
  }) async {
    final request = AddToCartModel(
      productId: productId,
      quantity: quantity,
      paymentMethod: paymentMethod,
      installmentMonths: installmentMonths,
    );

    final result = await getIt<GenericDataSource>().postData<Null>(
      endpoint: Endpoints.addToCart,
      data: request.toJson(),
    );

    result.fold(
      (failure) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(failure.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      (success) {
        setState(() {
          final current = _cartItems[productId] ?? 0;
          if (current < 100) {
            _cartItems[productId] = current + quantity;
          }
        });
        if (mounted) {
          context.read<GetCartCubit>().getCart();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('catalog.added_success'.tr()),
              backgroundColor: AppColors.success,
            ),
          );
        }
      },
    );
  }

  void _decrement(int productId) {
    setState(() {
      final current = _cartItems[productId] ?? 0;
      if (current <= 1) {
        _cartItems.remove(productId);
      } else {
        _cartItems[productId] = current - 1;
      }
    });
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();

    final now = DateTime.now();
    final shouldThrottle =
        _lastSearchAt != null &&
        now.difference(_lastSearchAt!) < const Duration(milliseconds: 800);

    final delay = shouldThrottle
        ? const Duration(milliseconds: 800)
        : const Duration(milliseconds: 400);

    _searchDebounce = Timer(delay, () {
      if (!mounted) return;
      _lastSearchAt = DateTime.now();
      context.read<GetProductCubit>().add(
        LoadFirstPage<GetProductModel>(
          params: _chipIdx,
          query: {'search': value.trim()},
        ),
      );
    });
  }

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200) {
      final cubit = context.read<GetProductCubit>();
      final status = cubit.state.status;
      if (status != Status.isLoadingMore && status != Status.loading) {
        cubit.add(const LoadNextPage<GetProductModel>());
      }
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scroll.removeListener(_onScroll);
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _syncCartFromApi(CartModel? cart) {
    final apiMap = <int, int>{
      for (final item in cart?.items ?? const <CartItemModel>[])
        item.productId: item.quantity,
    };
    if (apiMap.length == _cartItems.length &&
        apiMap.entries.every((e) => _cartItems[e.key] == e.value)) {
      return;
    }
    setState(() {
      _cartItems
        ..clear()
        ..addAll(apiMap);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: BlocListener<GetCartCubit, BaseState<CartModel>>(
        listenWhen: (prev, curr) => prev.data != curr.data,
        listener: (_, cartState) => _syncCartFromApi(cartState.data),
        child: BlocBuilder<GetProductCubit, BaseState<GetProductModel>>(
          builder: (context, state) {
            final items = state.items;
            final cartTotal = _cartTotal(items);

            return Stack(
              children: [
                Column(
                  children: [
                    BlocBuilder<GetCartCubit, BaseState<CartModel>>(
                      builder: (context, cartState) {
                        final badgeCount = cartState.data != null
                            ? cartState.data!.totalItems
                            : _cartCount;
                        return CatalogHeader(
                          cartCount: badgeCount,
                          searchController: _search,
                          onSearchChanged: _onSearchChanged,
                        );
                      },
                    ),
                    Expanded(
                      child: BouncingRefresh(
                        onRefresh: () async {
                          context.read<GetProductCubit>().add(
                            LoadFirstPage<GetProductModel>(
                              params: _chipIdx,
                              query: {'search': _search.text.trim()},
                            ),
                          );
                        },
                        child: ListView(
                          controller: _scroll,
                          padding: EdgeInsets.only(top: 6.h),
                          children: [
                            CategoryChips(
                              chips: _chips,
                              selected: _chipIdx,
                              onSelect: (i) {
                                setState(() => _chipIdx = i);
                                context.read<GetProductCubit>().add(
                                  LoadFirstPage<GetProductModel>(params: i),
                                );
                              },
                            ),
                            SizedBox(height: 14.h),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: _productsBody(context, state, items),
                            ),
                            if (state.status == Status.isLoadingMore)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 24.h),
                                child: const Center(
                                  child: SizedBox(
                                    height: 60,
                                    child: BouncingBallRefreshIndicator(
                                      progress: 1.0,
                                      isRefreshing: true,
                                    ),
                                  ),
                                ),
                              ),
                            SizedBox(height: 170.h),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (_cartCount > 0)
                  // Above the floating nav dock (included in padding.bottom
                  // because the shell scaffold uses extendBody).
                  PositionedDirectional(
                    bottom: MediaQuery.of(context).padding.bottom + 10.h,
                    start: 16.w,
                    end: 16.w,
                    child: _CartBar(count: _cartCount, total: cartTotal),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _productsBody(
    BuildContext context,
    BaseState<GetProductModel> state,
    List<GetProductModel> items,
  ) {
    if (state.status == Status.loading || state.status == Status.initial) {
      return const ProductsShimmer();
    }
    if (state.status == Status.failure) {
      return Padding(
        padding: EdgeInsets.only(top: 60.h),
        child: FailureWidget(
          errorMessage: state.errorMessage ?? 'common.error'.tr(),
          onRetry: () async => context.read<GetProductCubit>().add(
            LoadFirstPage<GetProductModel>(params: _chipIdx),
          ),
        ),
      );
    }
    if (items.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: 60.h),
        child: Column(
          children: [
            Container(
              width: 84.w,
              height: 84.w,
              decoration: BoxDecoration(
                color: AppColors.mainLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.search_off_rounded,
                color: AppColors.mainAppColor,
                size: 36.sp,
              ),
            ),
            Gap(14.h),
            Text('catalog.no_products'.tr(), style: AppTextTheme.h4),
            Gap(4.h),
            Text(
              'catalog.no_products_sub'.tr(),
              style: AppTextTheme.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12.h,
        crossAxisSpacing: 12.w,
        mainAxisExtent: 236.h,
      ),
      itemBuilder: (_, i) {
        final item = items[i];
        final qty = _cartItems[item.id] ?? 0;
        return ProductCard(
          item: item,
          quantity: qty,
          onIncrement: () => _increment(item),
          onDecrement: () => _decrement(item.id),
        );
      },
    );
  }
}

/// Floating bar shown while the cart has items.
class _CartBar extends StatelessWidget {
  const _CartBar({required this.count, required this.total});

  final int count;
  final num total;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.mainAppColor,
      borderRadius: BorderRadius.circular(30.r),
      elevation: 8,
      shadowColor: AppColors.mainAppColor.withValues(alpha: 0.4),
      child: InkWell(
        borderRadius: BorderRadius.circular(30.r),
        onTap: () => context.push('/catalog/cart'),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(8.w, 8.h, 18.w, 8.h),
          child: Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.shopping_bag_rounded,
                  color: Colors.white,
                  size: 20.sp,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'catalog.cart_count'.tr(namedArgs: {'count': '$count'}),
                      style: AppTextTheme.captionBold.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'catalog.cart_total'.tr(
                        namedArgs: {'total': _formatMoney(total)},
                      ),
                      style: AppTextTheme.caption.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'catalog.view_cart'.tr(),
                style: AppTextTheme.captionBold.copyWith(color: Colors.white),
              ),
              SizedBox(width: 4.w),
              Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 18.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final steps = [
      (
        Icons.fact_check_rounded,
        'catalog.step1_title'.tr(),
        'catalog.step1_desc'.tr(),
        AppColors.warning,
        AppColors.warningLight,
      ),
      (
        Icons.chat_rounded,
        'catalog.step2_title'.tr(),
        'catalog.step2_desc'.tr(),
        AppColors.mainAppColor,
        AppColors.mainLight,
      ),
      (
        Icons.verified_rounded,
        'catalog.step3_title'.tr(),
        'catalog.step3_desc'.tr(),
        AppColors.success,
        AppColors.successLight,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(22.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 16.h),
              Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.6, end: 1),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.elasticOut,
                  builder: (_, v, child) =>
                      Transform.scale(scale: v, child: child),
                  child: Container(
                    width: 140.w,
                    height: 140.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.secondaryLight,
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      width: 90.w,
                      height: 90.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            AppColors.secondaryColor,
                            AppColors.accentTeal,
                          ],
                        ),
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 48.sp,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 24.h),
              Text(
                'catalog.order_success_title'.tr(),
                style: AppTextTheme.h1,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
              Text(
                'catalog.order_success_sub'.tr(),
                style: AppTextTheme.body2.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.7,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24.h),
              Container(
                padding: EdgeInsets.all(18.w),
                decoration: BoxDecoration(
                  color: AppColors.bgSecondary,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('catalog.what_next'.tr(), style: AppTextTheme.h4),
                    SizedBox(height: 14.h),
                    for (var i = 0; i < steps.length; i++)
                      _TimelineStep(
                        icon: steps[i].$1,
                        title: steps[i].$2,
                        desc: steps[i].$3,
                        color: steps[i].$4,
                        bg: steps[i].$5,
                        isLast: i == steps.length - 1,
                      ),
                  ],
                ),
              ),
              SizedBox(height: 24.h),
              ElevatedButton(
                onPressed: () => context.go('/home'),
                child: Text(
                  'payments.return_home'.tr(),
                  style: AppTextTheme.button,
                ),
              ),
              SizedBox(height: 10.h),
              OutlinedButton(
                onPressed: () => context.go('/catalog'),
                child: Text(
                  'catalog.continue_shopping'.tr(),
                  style: AppTextTheme.button.copyWith(
                    color: AppColors.mainAppColor,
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

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.icon,
    required this.title,
    required this.desc,
    required this.color,
    required this.bg,
    required this.isLast,
  });

  final IconData icon;
  final String title;
  final String desc;
  final Color color;
  final Color bg;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 38.w,
                height: 38.w,
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 18.sp),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: EdgeInsets.symmetric(vertical: 4.h),
                    color: AppColors.border,
                  ),
                ),
            ],
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16.h, top: 2.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextTheme.body2.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(desc, style: AppTextTheme.caption.copyWith(height: 1.6)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
