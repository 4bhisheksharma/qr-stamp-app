import 'package:material_ui/material_ui.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/theme/app_fonts.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';

abstract final class AppTheme {
  /// The stamp is made of paper, so there is only a light theme.
  static final light = ThemeData(
    colorScheme: const ColorScheme.light(
      primary: AppColors.tomato,
      onPrimary: AppColors.surface,
      secondary: AppColors.soot,
      onSecondary: AppColors.surface,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
      outline: AppColors.lineStrong,
      outlineVariant: AppColors.line,
      error: AppColors.bad,
      onError: AppColors.surface,
    ),
    scaffoldBackgroundColor: AppColors.page,
    fontFamily: AppFonts.body,
    textTheme: TextTheme(
      titleLarge: AppTextStyles.brand,
      titleMedium: AppTextStyles.heading,
      bodyMedium: AppTextStyles.body,
      bodySmall: AppTextStyles.label,
      labelLarge: AppTextStyles.button,
    ),
  );
}
