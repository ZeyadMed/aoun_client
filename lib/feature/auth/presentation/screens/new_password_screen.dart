import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/new_password_form.dart';

class NewPasswordScreen extends StatelessWidget {
  const NewPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      onBack: () => context.go(AppRouter.login),
      icon: Icons.password_rounded,
      title: 'auth.new_password'.tr(),
      subtitle: 'auth.new_password_sub'.tr(),
      child: const NewPasswordForm(),
    );
  }
}
