import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:aoun_client/core/bloc/paginated_bloc/exports.dart';
import 'package:aoun_client/core/enum/snack_bar_enum.dart';
import 'package:aoun_client/core/enum/status.dart';
import 'package:aoun_client/core/extensions/extensions.dart';
import 'package:aoun_client/core/extention/custom_loading.dart';
import 'package:aoun_client/core/service_locator/service_locator.dart';
import 'package:aoun_client/feature/auth/presentation/screens/forget_password/presentation/logic/forget_password_bloc.dart';
import 'package:aoun_client/feature/auth/presentation/screens/forget_password/presentation/logic/forget_password_event.dart';

import '../../../../../../../core/router/app_router.dart';

import 'package:aoun_client/feature/auth/presentation/widgets/auth_primary_button.dart';
import 'package:aoun_client/feature/auth/presentation/widgets/field_label.dart';
import 'package:aoun_client/feature/auth/presentation/widgets/phone_field.dart';

class ForgetPasswordForm extends StatelessWidget {
  const ForgetPasswordForm({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ForgetPasswordBloc>(
      create: (_) => getIt<ForgetPasswordBloc>(),
      child: const _ForgetPasswordFormView(),
    );
  }
}

class _ForgetPasswordFormView extends StatefulWidget {
  const _ForgetPasswordFormView();

  @override
  State<_ForgetPasswordFormView> createState() =>
      _ForgetPasswordFormViewState();
}

class _ForgetPasswordFormViewState extends State<_ForgetPasswordFormView> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    context.read<ForgetPasswordBloc>().add(
      ForgetPasswordEvent(phoneNumber: _phone.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ForgetPasswordBloc, BaseState<String>>(
      listener: (context, state) {
        if (state.status == Status.loading) {
          AppLoading.show(context, label: 'auth.sending'.tr());
        } else if (state.status == Status.success) {
          AppLoading.hide(context);
          context.showTopSnackBar(message: 'auth.code_sent'.tr());
          context.push(
            '${AppRouter.otp}?phone=${_phone.text.trim()}&type=forgot',
          );
        } else if (state.status == Status.failure) {
          AppLoading.hide(context);
          context.showTopSnackBar(
            message: state.errorMessage ?? 'auth.generic_error'.tr(),
            type: SnackBarType.error,
          );
        }
      },
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FieldLabel('auth.phone'),
            PhoneField(controller: _phone),
            SizedBox(height: 24.h),
            AuthPrimaryButton(
              label: 'auth.send_code'.tr(),
              onPressed: _submit,
              trailingIcon: Icons.arrow_forward_rounded,
            ),
          ],
        ),
      ),
    );
  }
}
