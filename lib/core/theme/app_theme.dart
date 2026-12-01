import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:aoun_client/core/theme/app_colors.dart';
import 'package:aoun_client/core/theme/app_text_theme.dart';

/// Carries the active language inside [ThemeData] so that a language change
/// produces a different theme, which is what makes animated_theme_switcher
/// play its circular reveal for language switches too.
@immutable
class LocaleThemeMarker extends ThemeExtension<LocaleThemeMarker> {
  const LocaleThemeMarker(this.languageCode);

  final String languageCode;

  @override
  LocaleThemeMarker copyWith({String? languageCode}) =>
      LocaleThemeMarker(languageCode ?? this.languageCode);

  @override
  LocaleThemeMarker lerp(LocaleThemeMarker? other, double t) => other ?? this;

  @override
  bool operator ==(Object other) =>
      other is LocaleThemeMarker && other.languageCode == languageCode;

  @override
  int get hashCode => languageCode.hashCode;
}

abstract final class AppThemeData {
  /// Builds the app theme. Also switches [AppColors] to the requested mode,
  /// since the theme being built is always the one about to be shown.
  static ThemeData build({required bool dark, required String languageCode}) {
    AppColors.isDark = dark;

    final radius = BorderRadius.circular(16.r);
    OutlineInputBorder inputBorder(Color color, [double width = 1.2]) =>
        OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: color, width: width),
        );

    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.mainAppColor,
          brightness: dark ? Brightness.dark : Brightness.light,
        ).copyWith(
          primary: AppColors.mainAppColor,
          onPrimary: Colors.white,
          secondary: AppColors.secondaryColor,
          onSecondary: Colors.white,
          error: AppColors.error,
          onError: Colors.white,
          surface: AppColors.bgSecondary,
          onSurface: AppColors.textPrimary,
          outline: AppColors.border,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      primaryColor: AppColors.mainAppColor,
      fontFamily: 'Alexandria',
      scaffoldBackgroundColor: AppColors.bgPrimary,
      canvasColor: AppColors.bgPrimary,
      dividerColor: AppColors.border,
      extensions: [LocaleThemeMarker(languageCode)],
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bgPrimary,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: AppTextTheme.h4,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
          statusBarBrightness: dark ? Brightness.dark : Brightness.light,
        ),
      ),
      textTheme: TextTheme(
        bodyLarge: AppTextTheme.bodyLarge,
        bodyMedium: AppTextTheme.bodyMedium,
        bodySmall: AppTextTheme.bodySmall,
        labelLarge: AppTextTheme.labelLarge,
        labelMedium: AppTextTheme.labelMedium,
        labelSmall: AppTextTheme.labelSmall,
        titleLarge: AppTextTheme.titleLarge,
        titleMedium: AppTextTheme.titleMedium,
        titleSmall: AppTextTheme.titleSmall,
        displayLarge: AppTextTheme.displayLarge,
        displayMedium: AppTextTheme.displayMedium,
        displaySmall: AppTextTheme.displaySmall,
        headlineLarge: AppTextTheme.headlineLarge,
        headlineMedium: AppTextTheme.headlineMedium,
        headlineSmall: AppTextTheme.headlineSmall,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.mainAppColor,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: Size(double.infinity, 52.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.r),
          ),
          textStyle: AppTextTheme.button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.mainAppColor,
          minimumSize: Size(double.infinity, 52.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.r),
          ),
          side: BorderSide(color: AppColors.mainAppColor, width: 1.2),
          textStyle: AppTextTheme.button,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.mainAppColor),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bgTertiary,
        border: inputBorder(Colors.transparent),
        enabledBorder: inputBorder(Colors.transparent),
        focusedBorder: inputBorder(AppColors.mainAppColor, 1.5),
        errorBorder: inputBorder(AppColors.error),
        focusedErrorBorder: inputBorder(AppColors.error, 1.5),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
        hintStyle: AppTextTheme.bodySmall.copyWith(color: AppColors.textHint),
        errorStyle: AppTextTheme.caption.copyWith(color: AppColors.error),
        prefixIconColor: AppColors.textSecondary,
        suffixIconColor: AppColors.textSecondary,
      ),
      cardTheme: CardThemeData(
        color: AppColors.bgSecondary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.bgSecondary,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.bgSecondary,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.bgTertiary,
        selectedColor: AppColors.mainAppColor,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        labelStyle: AppTextTheme.caption.copyWith(color: AppColors.textPrimary),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.mainAppColor
              : AppColors.borderDark,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.mainAppColor,
        linearTrackColor: AppColors.mainLight,
      ),
      iconTheme: IconThemeData(color: AppColors.textPrimary),
      dividerTheme: DividerThemeData(color: AppColors.border, thickness: 1),
    );
  }
}
