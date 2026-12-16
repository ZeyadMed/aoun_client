import 'dart:io' show File, Platform;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:aoun_client/core/bloc/paginated_bloc/exports.dart';
import 'package:aoun_client/core/enum/snack_bar_enum.dart';
import 'package:aoun_client/core/enum/status.dart';
import 'package:aoun_client/core/extensions/extensions.dart';
import 'package:aoun_client/core/extention/custom_loading.dart';
import 'package:aoun_client/core/helpers/validators.dart';
import 'package:aoun_client/core/local_storage/local_storage.dart';
import 'package:aoun_client/core/router/app_router.dart';
import 'package:aoun_client/core/service_locator/service_locator.dart';
import 'package:aoun_client/core/theme/app_colors.dart';
import 'package:aoun_client/core/theme/app_text_theme.dart';
import 'package:aoun_client/feature/auth/presentation/screens/register/data/models/register_response.dart';
import 'package:aoun_client/feature/auth/presentation/screens/register/presentation/logic/register_bloc.dart';
import 'package:aoun_client/feature/auth/presentation/screens/register/presentation/logic/register_event.dart';
import 'package:aoun_client/feature/auth/presentation/widgets/account_activation_dialog.dart';
import 'package:aoun_client/feature/auth/presentation/widgets/address_field.dart';
import 'package:aoun_client/feature/auth/presentation/widgets/agree_terms_checkbox.dart';
import 'package:aoun_client/feature/auth/presentation/widgets/auth_primary_button.dart';
import 'package:aoun_client/feature/auth/presentation/widgets/auth_scaffold.dart';
import 'package:aoun_client/feature/auth/presentation/widgets/client_image_field.dart';
import 'package:aoun_client/feature/auth/presentation/widgets/email_field.dart';
import 'package:aoun_client/feature/auth/presentation/widgets/field_label.dart';
import 'package:aoun_client/feature/auth/presentation/widgets/name_field.dart';
import 'package:aoun_client/feature/auth/presentation/widgets/national_id_field.dart';
import 'package:aoun_client/feature/auth/presentation/widgets/password_field.dart';
import 'package:aoun_client/feature/auth/presentation/widgets/password_requirements_box.dart';
import 'package:aoun_client/feature/auth/presentation/widgets/phone_field.dart';
import 'package:aoun_client/feature/auth/presentation/widgets/step_progress.dart';

/// Registration split into 4 steps. The request sent at the end is exactly
/// the same as before (one call to the register endpoint).
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RegisterBloc>(
      create: (_) => getIt<RegisterBloc>(),
      child: const _RegisterView(),
    );
  }
}

class _StepInfo {
  const _StepInfo(this.title, this.subtitle, this.icon);
  final String title;
  final String subtitle;
  final IconData icon;
}

const _steps = [
  _StepInfo('register.step1_title', 'register.step1_sub', Icons.person_rounded),
  _StepInfo('register.step2_title', 'register.step2_sub', Icons.call_rounded),
  _StepInfo('register.step3_title', 'register.step3_sub', Icons.home_rounded),
  _StepInfo('register.step4_title', 'register.step4_sub', Icons.lock_rounded),
];

class _RegisterView extends StatefulWidget {
  const _RegisterView();

  @override
  State<_RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<_RegisterView> {
  final _formKeys = List.generate(_steps.length, (_) => GlobalKey<FormState>());

  final _name = TextEditingController();
  final _nationalId = TextEditingController();
  final _phone = TextEditingController();
  final _whatsapp = TextEditingController();
  final _address = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  File? _image;
  int _step = 0;
  bool _whatsappSameAsPhone = true;
  bool _agreed = true;

  bool get _isLast => _step == _steps.length - 1;

  @override
  void dispose() {
    for (final c in [
      _name,
      _nationalId,
      _phone,
      _whatsapp,
      _address,
      _email,
      _password,
      _confirmPassword,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String _platformName() {
    if (kIsWeb) return 'web';
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    if (Platform.isWindows) return 'windows';
    if (Platform.isMacOS) return 'macos';
    if (Platform.isLinux) return 'linux';
    return 'unknown';
  }

  String get _whatsappValue =>
      _whatsappSameAsPhone ? _phone.text.trim() : _whatsapp.text.trim();

  void _goTo(int step) {
    FocusScope.of(context).unfocus();
    setState(() => _step = step);
  }

  void _back() {
    if (_step > 0) {
      _goTo(_step - 1);
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRouter.login);
    }
  }

  Future<void> _next() async {
    if (!(_formKeys[_step].currentState?.validate() ?? false)) return;
    if (!_isLast) {
      _goTo(_step + 1);
      return;
    }
    if (!_agreed) {
      context.showTopSnackBar(
        message: 'auth.terms_required'.tr(),
        type: SnackBarType.error,
      );
      return;
    }

    FocusScope.of(context).unfocus();
    final deviceId = await HiveServiceImpl.instance.getDeviceId();
    if (!mounted) return;

    context.read<RegisterBloc>().add(
      RegisterEvent(
        fullname: _name.text.trim(),
        email: _email.text.trim(),
        phoneNumber: _phone.text.trim(),
        password: _password.text,
        whatsappNumber: _whatsappValue,
        nationalId: _nationalId.text.trim(),
        rememberMe: true,
        address: _address.text.trim(),
        deviceId: deviceId,
        deviceInfo: _platformName(),
        deviceToken: '',
        image: _image,
      ),
    );
  }

  Future<void> _onRegistered(RegisterResponse response) async {
    // The account is created inactive and no session is stored, so the user
    // stays out of the app until the admin activates the account.
    if (response.requiresActivation || !response.isActive) {
      await AccountActivationDialog.show(context, message: response.message);
    } else {
      context.showTopSnackBar(message: response.message);
    }
    if (!mounted) return;
    context.go(AppRouter.login);
  }

  @override
  Widget build(BuildContext context) {
    final info = _steps[_step];

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: BlocListener<RegisterBloc, BaseState<RegisterResponse>>(
        listener: (context, state) {
          if (state.status == Status.loading) {
            AppLoading.show(context, label: 'auth.creating_account'.tr());
          } else if (state.status == Status.success) {
            AppLoading.hide(context);
            if (state.data != null) _onRegistered(state.data!);
          } else if (state.status == Status.failure) {
            AppLoading.hide(context);
            context.showTopSnackBar(
              message: state.errorMessage ?? 'auth.generic_error'.tr(),
              type: SnackBarType.error,
            );
          }
        },
        child: AuthScaffold(
          onBack: _back,
          header: StepProgress(current: _step, total: _steps.length),
          icon: info.icon,
          title: info.title.tr(),
          subtitle: info.subtitle.tr(),
          footer: _step == 0
              ? AuthFooterLink(
                  question: 'register.has_account'.tr(),
                  action: 'auth.log_in'.tr(),
                  onTap: () => context.go(AppRouter.login),
                )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.04),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey(_step),
                  child: Form(key: _formKeys[_step], child: _stepBody()),
                ),
              ),
              SizedBox(height: 24.h),
              AuthPrimaryButton(
                label: _isLast ? 'register.create'.tr() : 'common.next'.tr(),
                trailingIcon: _isLast
                    ? Icons.check_rounded
                    : Icons.arrow_forward_rounded,
                onPressed: _next,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepBody() {
    switch (_step) {
      case 0:
        return _fields([
          ClientImageField(
            image: _image,
            onChanged: (file) => setState(() => _image = file),
          ),
          SizedBox(height: 18.h),
          const FieldLabel('auth.full_name'),
          NameField(controller: _name),
          SizedBox(height: 18.h),
          const FieldLabel('auth.national_id'),
          NationalIdField(controller: _nationalId),
        ]);
      case 1:
        return _fields([
          const FieldLabel('auth.phone'),
          PhoneField(controller: _phone),
          SizedBox(height: 18.h),
          _SameNumberSwitch(
            value: _whatsappSameAsPhone,
            onChanged: (v) => setState(() => _whatsappSameAsPhone = v),
          ),
          if (!_whatsappSameAsPhone) ...[
            SizedBox(height: 14.h),
            const FieldLabel('auth.whatsapp_number'),
            PhoneField(controller: _whatsapp),
          ],
        ]);
      case 2:
        return _fields([
          const FieldLabel('auth.address'),
          AddressField(controller: _address),
          SizedBox(height: 18.h),
          const FieldLabel('auth.email_optional'),
          EmailField(controller: _email, optional: true),
        ]);
      default:
        return _fields([
          const FieldLabel('auth.password'),
          PasswordField(
            controller: _password,
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: 18.h),
          const FieldLabel('auth.confirm_password'),
          PasswordField(
            controller: _confirmPassword,
            validator: (v) => Validators.repeatPasswordValidator(
              value: v,
              Password: _password.text,
            ),
          ),
          SizedBox(height: 14.h),
          PasswordRequirementsBox(password: _password.text),
          SizedBox(height: 18.h),
          _ReviewCard(
            rows: [
              (Icons.person_outline, _name.text.trim(), 0),
              (Icons.badge_outlined, _nationalId.text.trim(), 0),
              (Icons.phone_iphone_rounded, _phone.text.trim(), 1),
              (Icons.chat_outlined, _whatsappValue, 1),
              (Icons.location_on_outlined, _address.text.trim(), 2),
              if (_email.text.trim().isNotEmpty)
                (Icons.email_outlined, _email.text.trim(), 2),
            ],
            onEdit: _goTo,
          ),
          SizedBox(height: 8.h),
          AgreeTermsCheckbox(
            value: _agreed,
            onChanged: (v) => setState(() => _agreed = v),
          ),
        ]);
    }
  }

  Widget _fields(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: children,
  );
}

class _SameNumberSwitch extends StatelessWidget {
  const _SameNumberSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(14.w, 6.h, 8.w, 6.h),
      decoration: BoxDecoration(
        color: AppColors.whatsappLight,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Icon(Icons.chat_rounded, color: AppColors.whatsapp, size: 22.sp),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'auth.whatsapp_number'.tr(),
                  style: AppTextTheme.captionBold.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                Text('auth.same_as_phone'.tr(), style: AppTextTheme.caption),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.rows, required this.onEdit});

  /// (icon, value, step to jump to when editing)
  final List<(IconData, String, int)> rows;
  final ValueChanged<int> onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('register.review'.tr(), style: AppTextTheme.captionBold),
          SizedBox(height: 6.h),
          for (final (icon, value, step) in rows)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 5.h),
              child: Row(
                children: [
                  Icon(icon, size: 18.sp, color: AppColors.textSecondary),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      value,
                      style: AppTextTheme.body2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  InkWell(
                    onTap: () => onEdit(step),
                    borderRadius: BorderRadius.circular(8.r),
                    child: Padding(
                      padding: EdgeInsets.all(4.w),
                      child: Text(
                        'register.edit'.tr(),
                        style: AppTextTheme.caption.copyWith(
                          color: AppColors.mainAppColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
