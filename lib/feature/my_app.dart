import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:aoun_client/core/internet_connenction/internet_connection_state.dart';
import 'package:aoun_client/core/internet_connenction/internet_connenction_cubit.dart';
import 'package:aoun_client/core/router/app_router.dart';
import 'package:aoun_client/core/style/assets.dart';
import 'package:aoun_client/core/theme/app_colors.dart';
import 'package:aoun_client/core/theme/app_theme.dart';
import 'package:aoun_client/core/theme/theme_mode_controller.dart';
import 'package:aoun_client/core/theme/text_styles.dart';
import 'package:aoun_client/core/widgets/widgets.dart';
import 'package:aoun_client/main.dart';

class TaqseetProApp extends StatelessWidget {
  const TaqseetProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return ThemeProvider(
          duration: const Duration(milliseconds: 650),
          initTheme: AppThemeData.build(
            dark: ThemeModeController.isDark,
            languageCode: context.locale.languageCode,
          ),
          builder: (context, theme) {
            AppColors.isDark = theme.brightness == Brightness.dark;
            return BlocProvider(
              create: (context) => InternetCubit(),
              child: BlocBuilder<InternetCubit, InternetState>(
                builder: (context, state) {
                  final bool offline = state is InternetOffState;
                  return MaterialApp.router(
                    title: 'عون',
                    debugShowCheckedModeBanner: false,
                    scaffoldMessengerKey: scaffoldMessengerKey,
                    localizationsDelegates: context.localizationDelegates,
                    supportedLocales: context.supportedLocales,
                    locale: context.locale,
                    theme: theme,
                    routerConfig: AppRouter.router,
                    builder: (context, child) {
                      final media = MediaQuery.of(context)
                          .copyWith(textScaler: TextScaler.noScaling);
                      return MediaQuery(
                        data: media,
                        child: _RebuildOnAppearanceChange(
                          token:
                              '${theme.brightness.name}_${context.locale.languageCode}',
                          child: ThemeSwitchingArea(
                            child: offline ? const _OfflineView() : child!,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

class _OfflineView extends StatelessWidget {
  const _OfflineView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child: Lottie.asset(Assets.assetsSvgNoInternet, height: 200.h),
          ),
          Gaps.h18(),
          Center(child: Text('noInternet'.tr(), style: TextStyles.blackBold14)),
        ],
      ),
    );
  }
}

/// [AppColors] and `.tr()` are read statically, so widgets that do not
/// depend on [Theme] or the locale would keep stale values. When the theme
/// brightness or language changes, mark the whole subtree for rebuild.
class _RebuildOnAppearanceChange extends StatefulWidget {
  const _RebuildOnAppearanceChange({required this.token, required this.child});

  final String token;
  final Widget child;

  @override
  State<_RebuildOnAppearanceChange> createState() =>
      _RebuildOnAppearanceChangeState();
}

class _RebuildOnAppearanceChangeState
    extends State<_RebuildOnAppearanceChange> {
  @override
  void didUpdateWidget(covariant _RebuildOnAppearanceChange oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.token != widget.token) {
      void rebuild(Element el) {
        el.markNeedsBuild();
        el.visitChildren(rebuild);
      }

      (context as Element).visitChildren(rebuild);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
