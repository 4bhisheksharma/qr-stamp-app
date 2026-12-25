import 'package:flutter/painting.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/theme/app_fonts.dart';

abstract final class AppTextStyles {
  static const brand = TextStyle(
    fontFamily: AppFonts.sign,
    fontSize: 20,
    height: 1,
    color: AppColors.ink,
  );
  static const heading = TextStyle(
    fontFamily: AppFonts.sign,
    fontSize: 16,
    height: 1.2,
    color: AppColors.ink,
  );
  static const body = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 12,
    height: 1.45,
    color: AppColors.ink,
  );
  static const readout = TextStyle(
    fontFamily: AppFonts.readout,
    fontSize: 17,
    height: 1.1,
    color: AppColors.phosphor,
  );

  static final label = body.copyWith(color: AppColors.muted);
  static final button = body.copyWith(fontWeight: FontWeight.w700);
}
