import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:aoun_client/core/enum/status.dart';
import 'package:aoun_client/core/service_locator/service_locator.dart';
import 'package:aoun_client/core/widgets/animation/fade_slide_in.dart';
import 'package:aoun_client/feature/main/home/presentation/widget/new_user_home.dart';
import 'package:aoun_client/core/widgets/stateful/bouncing_refresh.dart';
import 'package:aoun_client/feature/main/contracts/presentation/bloc/get_overdue_installments_cubit.dart';
import 'package:aoun_client/feature/main/contracts/presentation/bloc/get_recent_contracts_cubit.dart';
import 'package:aoun_client/feature/main/home/presentation/bloc/dashboard_summary_cubit.dart';
import 'package:aoun_client/feature/main/home/presentation/bloc/recent_payments_cubit.dart';
import 'package:aoun_client/feature/main/home/presentation/widget/active_contracts_section.dart';
import 'package:aoun_client/feature/main/home/presentation/widget/custom_late_date_widget.dart';
import 'package:aoun_client/feature/main/home/presentation/widget/home_header_section.dart';
import 'package:aoun_client/feature/main/home/presentation/widget/recent_payments_section.dart';
import 'package:aoun_client/feature/main/profile/presentation/logic/get_profile_cubit.dart';

import '../../../../../core/theme/app_colors.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // The screen owns the section cubits so one pull refreshes all of them.
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<DashboardSummaryCubit>()..getDashboardSummary(),
        ),
        BlocProvider(
          create: (_) =>
              getIt<GetOverdueInstallmentsCubit>()..getOverdueInstallments(),
        ),
        BlocProvider(
          create: (_) => getIt<GetRecentContractsCubit>()..getRecentContracts(),
        ),
        BlocProvider(
          create: (_) => getIt<RecentPaymentsCubit>()..getRecentPayments(),
        ),
        // Only for the client photo in the greeting bar.
        BlocProvider(create: (_) => getIt<GetProfileCubit>()..getProfile()),
      ],
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  Future<void> _refresh(BuildContext context) => Future.wait([
    context.read<DashboardSummaryCubit>().getDashboardSummary(),
    context.read<GetOverdueInstallmentsCubit>().getOverdueInstallments(),
    context.read<GetRecentContractsCubit>().getRecentContracts(),
    context.read<RecentPaymentsCubit>().getRecentPayments(),
    context.read<GetProfileCubit>().getProfile(),
  ]);

  /// A brand-new user (no contracts, no payments) gets one welcome card and
  /// featured products instead of two empty sections.
  List<Widget> _sections(BuildContext context) {
    final contracts = context.watch<GetRecentContractsCubit>().state;
    final payments = context.watch<RecentPaymentsCubit>().state;
    final isNewUser =
        contracts.status == Status.success &&
        (contracts.data ?? const []).isEmpty &&
        payments.status == Status.success &&
        (payments.data ?? const []).isEmpty;

    final sections = isNewUser
        ? const [
            CustomLateDateWidget(),
            WelcomeShopCard(),
            SizedBox(height: 22),
            FeaturedProducts(),
          ]
        : const [
            CustomLateDateWidget(),
            ActiveContractsSection(),
            SizedBox(height: 22),
            RecentPaymentsSection(),
          ];

    return [
      for (var i = 0; i < sections.length; i++)
        FadeSlideIn(
          key: ValueKey('$isNewUser-$i'),
          delay: Duration(milliseconds: 80 * i),
          child: sections[i],
        ),
      SizedBox(height: 120.h),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: BouncingRefresh(
        onRefresh: () => _refresh(context),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            // Greeting + summary hero + quick actions
            const HomeHeaderSection(),

            SliverPadding(
              padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 0),
              sliver: SliverList(
                delegate: SliverChildListDelegate(_sections(context)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
