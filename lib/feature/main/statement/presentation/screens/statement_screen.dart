import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:aoun_client/core/widgets/stateful/bouncing_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:aoun_client/core/bloc/paginated_bloc/exports.dart';
import 'package:aoun_client/core/enum/status.dart';
import 'package:aoun_client/core/service_locator/service_locator.dart';
import 'package:aoun_client/feature/main/catalog/presentation/widget/widgets.dart'
    show BouncingRefresh;
import 'package:aoun_client/feature/main/statement/data/model/contract_product_model.dart';
import 'package:aoun_client/feature/main/statement/data/model/statements_model.dart';
import 'package:aoun_client/feature/main/statement/presentation/bloc/get_contract_products_cubit.dart';
import 'package:aoun_client/feature/main/statement/presentation/bloc/get_statement_cubit.dart';
import 'package:aoun_client/feature/main/statement/presentation/widget/statement_body.dart';
import 'package:aoun_client/feature/main/statement/presentation/widget/statement_shimmer.dart';
import 'package:aoun_client/feature/main/contracts/presentation/widget/ui_kit.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';

class StatementScreen extends StatelessWidget {
  const StatementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<GetContractProductsCubit>(
          create: (_) =>
              getIt<GetContractProductsCubit>()..getContractProducts(),
        ),
        BlocProvider<GetStatementCubit>(
          create: (_) => getIt<GetStatementCubit>(),
        ),
      ],
      child: const _StatementView(),
    );
  }
}

class _StatementView extends StatefulWidget {
  const _StatementView();

  @override
  State<_StatementView> createState() => _StatementViewState();
}

class _StatementViewState extends State<_StatementView> {
  int? _selectedProductId;

  void _onProductsLoaded(List<ContractProductModel> products) {
    if (products.isEmpty) return;
    if (_selectedProductId != null) return;
    final firstId = products.first.id;
    _selectedProductId = firstId;
    context.read<GetStatementCubit>().getStatement(firstId);
  }

  Future<void> _refresh() => Future.wait([
    context.read<GetContractProductsCubit>().getContractProducts(),
    if (_selectedProductId != null)
      context.read<GetStatementCubit>().getStatement(_selectedProductId!),
  ]);

  void _selectProduct(int id) {
    if (_selectedProductId == id) return;
    setState(() => _selectedProductId = id);
    context.read<GetStatementCubit>().getStatement(id);
  }

  // الإدارة ممكن تعدّل أو تحذف دفعات، فالكشف لازم يتجاب من جديد مش من الذاكرة.
  Future<void> _refresh() async {
    final id = _selectedProductId;
    if (id == null) {
      await context.read<GetContractProductsCubit>().getContractProducts();
      return;
    }
    await context.read<GetStatementCubit>().getStatement(id, refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Column(
        children: [
          PageTopBar(
            title: 'statement.title'.tr(),
            subtitle: 'statement.subtitle'.tr(),
          ),
          Expanded(
            child:
                BlocConsumer<
                  GetContractProductsCubit,
                  BaseState<List<ContractProductModel>>
                >(
                  listener: (context, state) {
                    if (state.status == Status.success) {
                      _onProductsLoaded(state.data ?? const []);
                    }
                  },
                  builder: (context, productsState) {
                    if (productsState.status == Status.loading ||
                        productsState.status == Status.initial) {
                      return const StatementShimmer();
                    }
                    if (productsState.status == Status.failure) {
                      return _ErrorState(
                        message:
                            productsState.errorMessage ?? 'common.error'.tr(),
                        onRetry: () => context
                            .read<GetContractProductsCubit>()
                            .getContractProducts(),
                      );
                    }
                    final products = productsState.data ?? const [];
                    if (products.isEmpty) {
                      return const _EmptyState();
                    }
                    return BouncingRefresh(
                      onRefresh: _refresh,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.all(12.w),
                        children: [
                          _ProductDropdown(
                            products: products,
                            selectedId: _selectedProductId,
                            onChanged: _selectProduct,
                          ),
                          SizedBox(height: 10.h),
                          BlocBuilder<
                            GetStatementCubit,
                            BaseState<StatementsModel>
                          >(
                            builder: (context, statementState) {
                              if (statementState.status == Status.loading ||
                                  statementState.status == Status.initial) {
                                return const StatementShimmer(
                                  showDropdown: false,
                                );
                              }
                              if (statementState.status == Status.failure) {
                                return _ErrorState(
                                  message:
                                      statementState.errorMessage ??
                                      'حدث خطأ ما',
                                  onRetry: () => context
                                      .read<GetStatementCubit>()
                                      .getStatement(_selectedProductId ?? 0),
                                );
                              }
                              final data = statementState.data;
                              if (data == null || data.statements.isEmpty) {
                                return const _NoDataState();
                              }
                              return Column(
                                children: [
                                  ...List.generate(data.statements.length, (
                                    index,
                                  ) {
                                    final statement = data.statements[index];
                                    return Padding(
                                      padding: EdgeInsets.only(bottom: 16.h),
                                      child: _ContractCardWrapper(
                                        contractNumber:
                                            statement.contractNumber,
                                        contractIndex: index + 1,
                                        totalContracts: data.statements.length,
                                        child: StatementBody(
                                          statement: statement,
                                        ),
                                      ),
                                    );
                                  }),
                                ],
                              );
                            },
                          ),
                          SizedBox(height: 80.h),
                        ],
                      ),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }
}

/// Pill card showing the selected contract; tapping opens a bottom sheet
/// with all contracts.
class _ProductSelector extends StatelessWidget {
  final List<ContractProductModel> products;
  final int? selectedId;
  final ValueChanged<int> onChanged;

  const _ProductSelector({
    required this.products,
    required this.selectedId,
    required this.onChanged,
  });

  Future<void> _open(BuildContext context) async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('statement.select_contract'.tr(), style: AppTextTheme.h4),
              SizedBox(height: 12.h),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: products.length,
                  separatorBuilder: (_, _) => SizedBox(height: 8.h),
                  itemBuilder: (_, i) {
                    final p = products[i];
                    final active = p.id == selectedId;
                    return Material(
                      color: active ? AppColors.mainLight : AppColors.bgPrimary,
                      borderRadius: BorderRadius.circular(16.r),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16.r),
                        onTap: () => Navigator.of(ctx).pop(p.id),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 14.h,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.inventory_2_outlined,
                                size: 20.sp,
                                color: active
                                    ? AppColors.mainAppColor
                                    : AppColors.textSecondary,
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Text(p.name, style: AppTextTheme.body2),
                              ),
                              if (active)
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 20.sp,
                                  color: AppColors.mainAppColor,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final selected = products.where((p) => p.id == selectedId).firstOrNull;
    return Material(
      color: AppColors.bgSecondary,
      shape: StadiumBorder(side: BorderSide(color: AppColors.border)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => _open(context),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(8.w, 8.h, 16.w, 8.h),
          child: Row(
            children: [
              Container(
                width: 36.w,
                height: 36.w,
                decoration: BoxDecoration(
                  color: AppColors.mainLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.inventory_2_rounded,
                  size: 18.sp,
                  color: AppColors.mainAppColor,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'statement.select_contract'.tr(),
                      style: AppTextTheme.text9.copyWith(fontSize: 10.sp),
                    ),
                    Text(
                      selected?.name ?? '—',
                      style: AppTextTheme.body2.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SoftEmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'statement.no_contracts_title'.tr(),
        subtitle: 'statement.no_contracts_sub'.tr(),
      ),
    );
  }
}

class _NoDataState extends StatelessWidget {
  const _NoDataState();

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: SoftEmptyState(
        icon: Icons.inbox_outlined,
        title: 'statement.no_data'.tr(),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SoftEmptyState(
        icon: Icons.error_outline_rounded,
        color: AppColors.error,
        title: message,
        action: SizedBox(
          width: 180.w,
          child: ElevatedButton(
            onPressed: onRetry,
            child: Text('statement.retry'.tr()),
          ),
        ),
      ),
    );
  }
}
