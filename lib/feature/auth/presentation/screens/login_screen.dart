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
    final isLogin = _tab == 0;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            AuthHeader(
              title: 'تقسيط برو',
              subtitle: isLogin ? 'auth.log_in'.tr() : 'auth.register'.tr(),
            ),
            Padding(
              padding: EdgeInsets.all(22.w),
              child: Column(
                children: [
                  AuthTabBar(
                    selectedIndex: _tab,
                    labels: const ['تسجيل الدخول', 'إنشاء حساب'],
                    onChanged: (i) => setState(() => _tab = i),
                  ),
                  SizedBox(height: 20.h),
                  isLogin
                      ? const LoginForm()
                      : RegisterForm(
                          onBackToLogin: () => setState(() => _tab = 0),
                        ),
                  SizedBox(height: 20.h),
                  // if (isLogin) const TermsAgreeText(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
