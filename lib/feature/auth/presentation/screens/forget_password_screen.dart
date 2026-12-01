import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../widgets/auth_scaffold.dart';
import 'forget_password/presentation/screen/forget_password_form.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      onBack: () =>
          context.canPop() ? context.pop() : context.go(AppRouter.login),
      icon: Icons.lock_reset_rounded,
      title: 'auth.forgot_title'.tr(),
      subtitle: 'auth.forgot_sub'.tr(),
      child: const ForgetPasswordForm(),
    );
  }
}
