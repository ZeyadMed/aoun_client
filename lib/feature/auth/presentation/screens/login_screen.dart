import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../widgets/auth_scaffold.dart';
import 'login/presentation/screen/login_form.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'auth.welcome_back'.tr(),
      subtitle: 'auth.login_sub'.tr(),
      footer: AuthFooterLink(
        question: 'auth.no_account'.tr(),
        action: 'auth.register'.tr(),
        onTap: () => context.push(AppRouter.register),
      ),
      child: const LoginForm(),
    );
  }
}
