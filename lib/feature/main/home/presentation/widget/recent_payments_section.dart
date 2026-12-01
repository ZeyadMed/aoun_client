import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:aoun_client/core/bloc/paginated_bloc/exports.dart';
import 'package:aoun_client/core/enum/status.dart';
import 'package:aoun_client/core/theme/app_colors.dart';
import 'package:aoun_client/core/theme/app_text_theme.dart';
import 'package:aoun_client/core/widgets/widgets.dart';
import 'package:aoun_client/feature/main/home/data/model/recent_payment_model.dart';
import 'package:aoun_client/feature/main/home/presentation/bloc/recent_payments_cubit.dart';
import 'package:aoun_client/feature/main/home/presentation/widget/custom_pay_row.dart';
import 'package:aoun_client/feature/main/home/presentation/widget/custom_section_tittle.dart';

class RecentPaymentsSection extends StatelessWidget {
  const RecentPaymentsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: context.read<RecentPaymentsCubit>(),
      child: const _RecentPaymentsView(),
    );
  }
}

class _RecentPaymentsView extends StatelessWidget {
  const _RecentPaymentsView();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // من غير "عرض الكل"
        SectionTitle(title: 'home.recent_payments'.tr()),
        SizedBox(height: 10.h),
        BlocBuilder<RecentPaymentsCubit, BaseState<List<RecentPaymentModel>>>(
          builder: (context, state) {
            if (state.status == Status.loading ||
                state.status == Status.initial) {
              return const _RecentPaymentsShimmer();
            }

            if (state.status == Status.failure) {
              return const SizedBox.shrink();
            }

            final items = state.data ?? const <RecentPaymentModel>[];
            if (items.isEmpty) {
              return const _EmptyPaymentsCard();
            }

            return Container(
              decoration: BoxDecoration(
                color: AppColors.bgSecondary,
                borderRadius: BorderRadius.circular(22.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < items.length; i++) ...[
                    _RecentPaymentRow(payment: items[i]),
                    if (i != items.length - 1)
                      Divider(
                        height: 1,
                        indent: 66.w,
                        endIndent: 14.w,
                        color: AppColors.border,
                      ),
                  ],
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _RecentPaymentRow extends StatelessWidget {
  final RecentPaymentModel payment;
  const _RecentPaymentRow({required this.payment});

  String _formatNumber(num value) => value
      .toStringAsFixed(value.truncateToDouble() == value ? 0 : 2)
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');

  String _formatDate(BuildContext context, DateTime? d) {
    if (d == null) return '—';
    try {
      return DateFormat('d MMMM', context.locale.languageCode).format(d);
    } catch (_) {
      return DateFormat('yyyy/MM/dd').format(d);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = payment.isFullyPaid
        ? '${payment.productName} — ${'home.installment_no'.tr(namedArgs: {'n': '${payment.sequence}'})}'
        : '${payment.productName} — ${'home.partial_payment'.tr()}';
    return PayRow(
      name,
      _formatDate(context, payment.paidDate),
      '${_formatNumber(payment.amount)} ${'common.sar'.tr()}',
      partial: !payment.isFullyPaid,
    );
  }
}

class _EmptyPaymentsCard extends StatelessWidget {
  const _EmptyPaymentsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(22.r),
      ),
      child: Column(
        children: [
          Container(
            width: 56.w,
            height: 56.h,
            decoration: BoxDecoration(
              color: AppColors.mainLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long_outlined,
              color: AppColors.mainAppColor,
              size: 28.sp,
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            'home.no_payments'.tr(),
            style: AppTextTheme.labelMedium.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentPaymentsShimmer extends StatelessWidget {
  const _RecentPaymentsShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(22.r),
      ),
      child: Column(
        children: List.generate(3, (i) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            child: Row(
              children: [
                CustomShimmerWidget(width: 40.w, height: 40.w, radius: 13.r),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomShimmerWidget(height: 12.h, width: 140.w),
                      SizedBox(height: 6.h),
                      CustomShimmerWidget(height: 10.h, width: 80.w),
                    ],
                  ),
                ),
                SizedBox(width: 10.w),
                CustomShimmerWidget(height: 14.h, width: 60.w),
              ],
            ),
          );
        }),
      ),
    );
  }
}
