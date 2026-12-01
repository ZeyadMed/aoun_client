import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:aoun_client/core/widgets/stateful/bouncing_refresh.dart';
import 'package:aoun_client/core/widgets/animation/fade_slide_in.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:aoun_client/core/animation/boucing_boult_refresh_indicator.dart';
import 'package:aoun_client/core/bloc/paginated_bloc/exports.dart';
import 'package:aoun_client/core/enum/status.dart';
import 'package:aoun_client/core/service_locator/service_locator.dart';
import 'package:aoun_client/core/widgets/stateless/failure_widget.dart';
import 'package:aoun_client/feature/main/contracts/data/model/contract_model.dart';
import 'package:aoun_client/feature/main/contracts/presentation/bloc/get_contracts_cubit.dart';
import 'package:aoun_client/feature/main/contracts/presentation/widget/contarcts_cards.dart';
import 'package:aoun_client/feature/main/contracts/presentation/widget/contracts_shimmer.dart';
import 'package:aoun_client/feature/main/contracts/presentation/widget/ui_kit.dart';

import '../../../../../core/theme/app_colors.dart';

class ContractsScreen extends StatelessWidget {
  const ContractsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<GetContractsCubit>(
      create: (_) =>
          getIt<GetContractsCubit>()..add(const LoadFirstPage<ContractModel>()),
      child: const _ContractsView(),
    );
  }
}

class _ContractsView extends StatefulWidget {
  const _ContractsView();

  @override
  State<_ContractsView> createState() => _ContractsViewState();
}

class _ContractsViewState extends State<_ContractsView> {
  int _filterIdx = 0;
  final _filters = ['all', 'active', 'completed', 'cancelled'];
  final _scroll = ScrollController();

  // API status values: Active = 1, Completed = 2, Cancelled = 3
  int? _statusFor(int idx) {
    switch (_filters[idx]) {
      case 'active':
        return 1;
      case 'completed':
        return 2;
      case 'cancelled':
        return 3;
      default:
        return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200) {
      final cubit = context.read<GetContractsCubit>();
      final status = cubit.state.status;
      if (status != Status.isLoadingMore && status != Status.loading) {
        cubit.add(const LoadNextPage<ContractModel>());
      }
    }
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _reload() {
    context.read<GetContractsCubit>().add(
      LoadFirstPage<ContractModel>(params: _statusFor(_filterIdx)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: BlocBuilder<GetContractsCubit, BaseState<ContractModel>>(
        builder: (context, state) {
          final contracts = state.items;
          final activeCount = contracts.where((c) => c.isActive).length;

          return Column(
            children: [
              PageTopBar(
                title: 'contracts.title'.tr(),
                subtitle: 'contracts.active_count'.tr(
                  namedArgs: {'count': '$activeCount'},
                ),
              ),
              PillFilterBar(
                labels: [for (final f in _filters) 'contracts.$f'.tr()],
                selected: _filterIdx,
                onSelect: (i) {
                  setState(() => _filterIdx = i);
                  _reload();
                },
              ),
              SizedBox(height: 8.h),
              Expanded(child: _buildBody(context, state, contracts)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    BaseState<ContractModel> state,
    List<ContractModel> filtered,
  ) {
    if (state.status == Status.loading || state.status == Status.initial) {
      return const ContractsShimmer();
    }
    if (state.status == Status.failure && state.items.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 60.h),
        child: FailureWidget(
          errorMessage: state.errorMessage ?? 'common.error'.tr(),
          onRetry: () async => _reload(),
        ),
      );
    }
    if (filtered.isEmpty) {
      return BouncingRefresh(
        onRefresh: () async => _reload(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: 60.h),
            SoftEmptyState(
              icon: Icons.description_outlined,
              title: 'contracts.empty_title'.tr(),
              subtitle: 'contracts.empty_sub'.tr(),
            ),
          ],
        ),
      );
    }
    final isLoadingMore = state.status == Status.isLoadingMore;
    final totalRemaining = filtered.fold<num>(
      0,
      (sum, c) => sum + c.remainingAmount,
    );
    final totalPaid = filtered.fold<num>(0, (sum, c) => sum + c.totalPaid);
    final totalAmount = filtered.fold<num>(
      0,
      (sum, c) => sum + c.totalContractAmount,
    );
    return BouncingRefresh(
      onRefresh: () async => _reload(),
      child: ListView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 130.h),
        itemCount: filtered.length + 1 + (isLoadingMore ? 1 : 0),
        itemBuilder: (_, i) {
          if (i == 0) {
            return Padding(
              padding: EdgeInsets.only(bottom: 16.h),
              child: HeroSummaryCard(
                label: 'contracts.total_remaining'.tr(),
                value: formatMoney(totalRemaining),
                progress: totalAmount == 0 ? 0 : totalPaid / totalAmount,
                progressLabel: 'contracts.paid_of_total'.tr(
                  namedArgs: {
                    'paid': formatMoney(totalPaid),
                    'total': formatMoney(totalAmount),
                  },
                ),
                stats: const [],
              ),
            );
          }
          final idx = i - 1;
          if (idx >= filtered.length) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: const SizedBox(
                height: 60,
                child: BouncingBallRefreshIndicator(
                  progress: 1.0,
                  isRefreshing: true,
                ),
              ),
            );
          }
          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: FadeSlideIn(
              delay: Duration(milliseconds: 50 * (idx < 8 ? idx : 8)),
              child: ContractCards(contract: filtered[idx]),
            ),
          );
        },
      ),
    );
  }
}
