import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:aoun_client/core/widgets/stateful/bouncing_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:aoun_client/core/bloc/paginated_bloc/exports.dart';
import 'package:aoun_client/core/enum/status.dart';
import 'package:aoun_client/core/service_locator/service_locator.dart';
import 'package:aoun_client/core/theme/app_text_theme.dart';
import 'package:aoun_client/core/widgets/stateless/failure_widget.dart';
import 'package:aoun_client/feature/main/contracts/data/model/contract_installment_model.dart';
import 'package:aoun_client/feature/main/contracts/data/model/contract_model.dart';
import 'package:aoun_client/feature/main/contracts/presentation/bloc/get_contract_installments_cubit.dart';
import 'package:aoun_client/feature/main/contracts/presentation/widget/installments_shimmer.dart';
import 'package:aoun_client/feature/main/contracts/presentation/widget/ui_kit.dart';

import '../../../../../core/theme/app_colors.dart';

class ContractDetailScreen extends StatelessWidget {
  final int id;
  final ContractModel? contract;
  const ContractDetailScreen({super.key, required this.id, this.contract});

  @override
  Widget build(BuildContext context) {
    if (contract == null) {
      return Scaffold(
        backgroundColor: AppColors.bgPrimary,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(20.w),
              child: Text(
                'common.no_data'.tr(),
                style: AppTextTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }
    return BlocProvider<GetContractInstallmentsCubit>(
      create: (_) => getIt<GetContractInstallmentsCubit>()..getInstallments(id),
      child: _ContractDetailView(contract: contract!),
    );
  }
}

class _ContractDetailView extends StatelessWidget {
  final ContractModel contract;
  const _ContractDetailView({required this.contract});

  @override
  Widget build(BuildContext context) {
    final c = contract;
    final pct = (c.progressPct * 100).round();
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Column(
        children: [
          PageTopBar(
            title: c.productName,
            subtitle:
                '${c.contractNo} · ${'contracts.started'.tr()} ${formatDay(c.purchaseDate)}',
            showBack: true,
          ),
          Expanded(
            child: BouncingRefresh(
              onRefresh: () => context
                  .read<GetContractInstallmentsCubit>()
                  .getInstallments(c.id),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 130.h),
                children: [
                  Hero(
                    tag: 'contract-${c.id}',
                    child: Material(
                      type: MaterialType.transparency,
                      child: HeroSummaryCard(
                        label: 'contracts.remain'.tr(),
                        value: formatMoney(c.remainingAmount),
                        badge: c.isLate
                            ? StatusChip(
                                label: 'statement.late_status'.tr(),
                                color: Colors.white,
                                bg: AppColors.error,
                                icon: Icons.warning_amber_rounded,
                              )
                            : null,
                        progress: c.progressPct,
                        progressLabel:
                            '${c.paidInstallments}/${c.installmentsCount} ${'contracts.installments_paid'.tr()} · $pct%',
                        stats: [
                          HeroStat(
                            'contracts.total'.tr(),
                            formatAmount(c.totalContractAmount),
                          ),
                          HeroStat(
                            'contracts.paid'.tr(),
                            formatAmount(c.totalPaid),
                          ),
                          HeroStat(
                            'contracts.monthly_installment'.tr(),
                            formatAmount(c.installmentAmount),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  _DetailsCard(contract: c),
                  SizedBox(height: 20.h),
                  _ScheduleSection(contractId: c.id),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsCard extends StatelessWidget {
  final ContractModel contract;
  const _DetailsCard({required this.contract});

  @override
  Widget build(BuildContext context) {
    final c = contract;
    return SurfaceCard(
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 6.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('contracts.detail_title'.tr(), style: AppTextTheme.h4),
          SizedBox(height: 4.h),
          DetailRow(
            icon: Icons.sell_outlined,
            label: 'contracts.sale_price'.tr(),
            value: formatMoney(c.cashPrice),
          ),
          DetailRow(
            icon: Icons.savings_outlined,
            label: 'contracts.down_payment'.tr(),
            value: formatMoney(c.downPayment),
            valueColor: AppColors.success,
          ),
          DetailRow(
            icon: Icons.receipt_long_outlined,
            label: 'contracts.total_installments'.tr(),
            value: formatMoney(c.totalContractAmount),
            valueColor: AppColors.mainAppColor,
          ),
          DetailRow(
            icon: Icons.calendar_month_outlined,
            label: 'contracts.monthly_installment'.tr(),
            value: formatMoney(c.installmentAmount),
            valueColor: AppColors.accentTeal,
          ),
          DetailRow(
            icon: Icons.format_list_numbered_rounded,
            label: 'contracts.installments_count'.tr(),
            value: '${c.installmentsCount}',
          ),
          DetailRow(
            icon: Icons.inventory_2_outlined,
            label: 'contracts.quantity'.tr(),
            value: '${c.quantity}',
            showDivider: false,
          ),
        ],
      ),
    );
  }
}

class _ScheduleSection extends StatelessWidget {
  final int contractId;
  const _ScheduleSection({required this.contractId});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('contracts.installment_schedule'.tr(), style: AppTextTheme.h4),
        SizedBox(height: 10.h),
        BlocBuilder<
          GetContractInstallmentsCubit,
          BaseState<List<ContractInstallmentModel>>
        >(
          builder: (context, state) {
            if (state.status == Status.loading ||
                state.status == Status.initial) {
              return const InstallmentsShimmer();
            }
            if (state.status == Status.failure) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: FailureWidget(
                  errorMessage: state.errorMessage ?? 'common.error'.tr(),
                  onRetry: () => context
                      .read<GetContractInstallmentsCubit>()
                      .getInstallments(contractId),
                ),
              );
            }
            final items = state.data ?? const <ContractInstallmentModel>[];
            if (items.isEmpty) {
              return SoftEmptyState(
                icon: Icons.event_busy_rounded,
                title: 'contracts.no_installments'.tr(),
              );
            }
            return Column(
              children: [
                for (var i = 0; i < items.length; i++)
                  InstallmentTimelineTile(
                    visual: InstallmentVisual.of(items[i].status.name),
                    title: 'contracts.installment_n'.tr(
                      namedArgs: {'n': '${items[i].sequence}'},
                    ),
                    date: formatDay(items[i].dueDate),
                    amount: formatMoney(
                      items[i].status == InstallmentStatus.paid
                          ? items[i].amount
                          : items[i].remaining,
                    ),
                    isFirst: i == 0,
                    isLast: i == items.length - 1,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
