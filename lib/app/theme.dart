import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const background = Color(0xFF12506A);
  static const tray = Color(0xFF0B3A4E);
  static const traySlot = Color(0xFF1E4C5C);
  static const tileFace = Color(0xFFFFFAEE);
  static const tileEdge = Color(0xFFD3C3A4);

  /// Only for buttons that open a rewarded ad.
  static const reward = Color(0xFFDB9A2A);
  static const brand = Color(0xFFA62B22);
  static const ink = Color(0xFF2E2620);
  static const inkSoft = Color(0xFF655A4E);
}

abstract final class AppText {
  /// Lora is a variable font, so the weight needs both settings.
  static const title = TextStyle(
    fontFamily: 'Lora',
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation.weight(700)],
    height: 1.2,
  );
}

ThemeData buildTheme() => ThemeData(
  fontFamily: 'Poppins',
  scaffoldBackgroundColor: AppColors.background,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.background,
    primary: AppColors.background,
    surface: AppColors.tileFace,
    onSurface: AppColors.ink,
  ),
  snackBarTheme: const SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: AppColors.tileFace,
    contentTextStyle: TextStyle(
      fontFamily: 'Poppins',
      fontSize: 15,
      color: AppColors.ink,
    ),
  ),
);
