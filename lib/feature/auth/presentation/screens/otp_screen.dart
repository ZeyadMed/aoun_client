import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../widgets/auth_scaffold.dart';
import 'verify_otp/presentation/screen/verify_otp_body.dart';

class OtpScreen extends StatelessWidget {
  final String phone;
  final String type;

  const OtpScreen({super.key, required this.phone, required this.type});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      onBack: () =>
          context.canPop() ? context.pop() : context.go(AppRouter.login),
      icon: Icons.sms_rounded,
      title: 'auth.otp_enter'.tr(),
      subtitle: '${'auth.otp_sent_to'.tr()} $phone',
      child: VerifyOtpBody(phone: phone, type: type),
    );
  }
}
