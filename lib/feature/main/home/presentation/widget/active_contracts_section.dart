import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:aoun_client/core/bloc/paginated_bloc/exports.dart';
import 'package:aoun_client/core/enum/status.dart';
import 'package:aoun_client/core/router/app_router.dart';
import 'package:aoun_client/core/theme/app_colors.dart';
import 'package:aoun_client/core/theme/app_text_theme.dart';
import 'package:aoun_client/core/widgets/widgets.dart';
import 'package:aoun_client/feature/main/contracts/data/model/contract_model.dart';
import 'package:aoun_client/feature/main/contracts/presentation/bloc/get_recent_contracts_cubit.dart';
import 'package:aoun_client/feature/main/home/presentation/widget/custom_section_tittle.dart';
import 'package:aoun_client/feature/main/home/presentation/widget/main_contract_card.dart';

class ActiveContractsSection extends StatelessWidget {
  const ActiveContractsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: context.read<GetRecentContractsCubit>(),
      child: const _ActiveContractsView(),
    );
  }
}

class _ActiveContractsView extends StatelessWidget {
  const _ActiveContractsView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetRecentContractsCubit, BaseState<List<ContractModel>>>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionTitle(
              title: 'home.active_contracts'.tr(),
              onMore: () => context.go(AppRouter.contracts),
            ),
            SizedBox(height: 10.h),
            _buildBody(context, state),
          ],
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    BaseState<List<ContractModel>> state,
  ) {
    if (state.status == Status.loading || state.status == Status.initial) {
      return const _ActiveContractsShimmer();
    }
    if (state.status == Status.failure) {
      return _ErrorBox(
        message: state.errorMessage ?? 'common.error'.tr(),
        onRetry: () =>
            context.read<GetRecentContractsCubit>().getRecentContracts(),
      );
    }

    final contracts = state.data ?? const <ContractModel>[];
    if (contracts.isEmpty) {
      return const _EmptyBox();
    }

    return SizedBox(
      height: 196.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: contracts.length,
        separatorBuilder: (_, _) => SizedBox(width: 12.w),
        itemBuilder: (_, i) => _RecentContractCard(
          contract: contracts[i],
          width: contracts.length == 1 ? 358.w : 260.w,
          onTap: () => context.push(
            '/contracts/${contracts[i].id}',
            extra: contracts[i],
          ),
        ),
      ),
    );
  }
}

class _RecentContractCard extends StatelessWidget {
  final ContractModel contract;
  final VoidCallback onTap;
  final double width;
  const _RecentContractCard({
    required this.contract,
    required this.onTap,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    final isLate = contract.isLate;
    final isEnded = contract.isEnded;

    final color = isLate
        ? AppColors.error
        : isEnded
        ? AppColors.textHint
        : AppColors.mainAppColor;

    final statusFg = isLate
        ? AppColors.error
        : isEnded
        ? AppColors.textHint
        : AppColors.success;

    final statusBg = isLate
        ? AppColors.errorLight
        : isEnded
        ? AppColors.bgTertiary
        : AppColors.successLight;

    final statusLabel = isLate
        ? 'statement.late_status'.tr()
        : isEnded
        ? 'contracts.ended'.tr()
        : 'home.on_track'.tr();

    return MiniContractCard(
      name: contract.productName,
      id: contract.contractNo,
      width: width,
      progress: '${contract.paidInstallments}/${contract.installmentsCount}',
      pct: contract.progressPct,
      color: color,
      statusLabel: statusLabel,
      statusFg: statusFg,
      statusBg: statusBg,
      installment: contract.installmentAmount.round(),
      onTap: onTap,
    );
  }
}

class _ActiveContractsShimmer extends StatelessWidget {
  const _ActiveContractsShimmer();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 196.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 2,
        separatorBuilder: (_, _) => SizedBox(width: 12.w),
        itemBuilder: (_, _) =>
            CustomShimmerWidget(width: 260.w, height: 196.h, radius: 22.r),
      ),
    );
  }
}

class _EmptyBox extends StatelessWidget {
  const _EmptyBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 32.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(22.r),
      ),
      child: Column(
        children: [
          Container(
            width: 64.w,
            height: 64.h,
            decoration: BoxDecoration(
              color: AppColors.mainLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.description_outlined,
              color: AppColors.mainAppColor,
              size: 32.sp,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            'home.no_active_contracts'.tr(),
            style: AppTextTheme.labelLarge.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'statement.no_contracts_sub'.tr(),
            style: AppTextTheme.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorBox({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: AppColors.error, size: 22.sp),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              message,
              style: AppTextTheme.bodySmall.copyWith(color: AppColors.error),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(
              'common.retry'.tr(),
              style: AppTextTheme.captionBold.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
