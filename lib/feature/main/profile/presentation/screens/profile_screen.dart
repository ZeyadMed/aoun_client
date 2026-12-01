import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aoun_client/core/service_locator/service_locator.dart';
import 'package:aoun_client/core/theme/app_colors.dart';
import 'package:aoun_client/core/widgets/stateful/bouncing_refresh.dart';
import 'package:aoun_client/feature/main/profile/presentation/logic/get_profile_cubit.dart';
import 'package:aoun_client/feature/main/profile/presentation/widget/custom_header_profile.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // CustomHeaderProfile triggers the first load in its initState.
    return BlocProvider(
      create: (_) => getIt<GetProfileCubit>(),
      child: Builder(
        // The header is always dark ink, so keep status bar icons light.
        builder: (context) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
          ),
          child: Scaffold(
            backgroundColor: AppColors.bgPrimary,
            body: BouncingRefresh(
              onRefresh: () => context.read<GetProfileCubit>().getProfile(),
              child: const SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                child: CustomHeaderProfile(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
