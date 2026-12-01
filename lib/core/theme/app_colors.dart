import 'package:flutter/material.dart';

/// App palette. Every color resolves against [isDark], which the app root
/// keeps in sync with the active theme (see `TaqseetProApp`).
class AppColors {
  AppColors._();

  /// Set by the app root whenever the theme changes.
  static bool isDark = false;

  static Color _c(int light, int dark) => Color(isDark ? dark : light);

  // ─── Main Colors ─────────────────────────────────
  static Color get mainAppColor => _c(0xff3B2DB8, 0xff8B7FFF); // ink violet
  static Color get secondaryColor => _c(0xff6D5DF6, 0xffA99CFF); // lilac
  static Color get accentGreen => _c(0xff16A34A, 0xff22C55E);
  static Color get accentTeal => _c(0xff0D9488, 0xff2DD4BF);
  static Color get accentRed => _c(0xffDC2626, 0xffF87171);
  static Color get accentPurple => _c(0xff7C3AED, 0xffA78BFA);

  // ─── Signature accent (saffron) ──────────────────
  static Color get highlight => _c(0xffF5A524, 0xffFFC15C);
  static Color get highlightLight => _c(0xffFFF1D6, 0xff2E2412);

  /// Dark "ink" surface used by the nav dock and hero cards in both modes.
  static Color get ink => _c(0xff17152B, 0xff221D45);
  static Color get onInkMuted => const Color(0x99FFFFFF);

  // ─── Light variants ───────────────────────────────
  static Color get mainLight => _c(0xffECE9FF, 0xff1E1A3D);
  static Color get mainSoft => _c(0xffCFC8FF, 0xff332C66);
  static Color get secondaryLight => _c(0xffF1EEFF, 0xff221D45);
  static Color get greenLight => _c(0xffDCFCE7, 0xff10261A);
  static Color get tealLight => _c(0xffCCFBF1, 0xff0F2A27);
  static Color get redLight => _c(0xffFEE2E2, 0xff2E1515);
  static Color get purpleLight => _c(0xffEDE9FE, 0xff221A3A);

  // ─── Background ───────────────────────────────────
  static Color get bgPrimary => _c(0xffF6F4EF, 0xff0D0C14);
  static Color get bgSecondary => _c(0xffFFFFFF, 0xff17161F);
  static Color get bgTertiary => _c(0xffEEEBE3, 0xff22202E);

  // ─── Text ─────────────────────────────────────────
  static Color get textPrimary => _c(0xff17152B, 0xffF1EFFA);
  static Color get textSecondary => _c(0xff6B6880, 0xffA6A3B8);
  static Color get textHint => _c(0xffA19EB3, 0xff6F6C82);

  // ─── Border ───────────────────────────────────────
  static Color get border => _c(0xffE7E3DA, 0xff262433);
  static Color get borderDark => _c(0xffD3CEC2, 0xff3A3750);

  // ─── Status ───────────────────────────────────────
  static Color get success => _c(0xff16A34A, 0xff22C55E);
  static Color get successLight => _c(0xffDCFCE7, 0xff10261A);
  static Color get warning => _c(0xffD97706, 0xffF59E0B);
  static Color get warningLight => _c(0xffFEF3C7, 0xff2B2110);
  static Color get error => _c(0xffDC2626, 0xffF87171);
  static Color get errorLight => _c(0xffFEE2E2, 0xff2E1515);
  static Color get info => _c(0xff2563EB, 0xff60A5FA);
  static Color get infoLight => _c(0xffDBEAFE, 0xff13233F);

  // ─── WhatsApp ──────────────────────────────────────
  static const Color whatsapp = Color(0xff25D366);
  static Color get whatsappLight => _c(0xffE8F9F1, 0xff0E2A1C);

  // ─── Progress (percentage → color) ────────────────
  static Color progressColor(num pct) {
    if (pct >= 100) return success;
    if (pct >= 50) return secondaryColor;
    if (pct > 0) return warning;
    return error;
  }

  // ─── Gradients ────────────────────────────────────
  static LinearGradient get mainGradient => LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: isDark
        ? const [Color(0xff4436C9), Color(0xff1F1873)]
        : const [Color(0xff4B3CD6), Color(0xff221A80)],
  );

  // ─── Legacy aliases (text_styles compatibility) ───
  static Color get semiBlackColor => _c(0xff221F38, 0xffE6E3F5);
  static Color get darkTextColor => textPrimary;
  static Color get greyColor => _c(0xff64748B, 0xff94A3B8);
  static Color get greyColor4 => _c(0xff94A3B8, 0xff64748B);
  static Color get lightBlueColor2 => _c(0xffCFC8FF, 0xff332C66);
  static Color get orangeColor => secondaryColor;
  static const Color whiteColor = Color(0xffFFFFFF);
  static Color get primaryColor => mainAppColor;
  static Color get greenColor => success;
  static const Color blackColor = Color(0xff000000);
  static Color get lightTextColor => textHint;
  static Color get hintTextColor => textHint;
}
