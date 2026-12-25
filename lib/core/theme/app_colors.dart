import 'dart:ui';

/// The same palette as the website.
abstract final class AppColors {
  static const ink = Color(0xFF16191D);
  static const muted = Color(0xFF57564F);

  /// Also set as `page` in the Android and iOS launch screens.
  static const page = Color(0xFFF5F3EE);
  static const surface = Color(0xFFFDFCFA);
  static const field = Color(0xFFEBE9E3);
  static const line = Color(0xFFDCD9D1);
  static const lineStrong = Color(0xFFC4C0B6);

  static const good = Color(0xFF1A7A48);
  static const warn = Color(0xFFA15C00);
  static const bad = Color(0xFFB3261E);
  static const focus = Color(0xFF2F62FF);

  // Mechanical keys, print slot and lever
  static const soot = Color(0xFF211A20);
  static const keyTop = Color(0xFFFBFCFA);
  static const keyBottom = Color(0xFFD9DDD7);
  static const keyEdge = Color(0xFF8B918A);
  static const tomato = Color(0xFFCF3426);

  // Lit displays
  static const tube = Color(0xFF0B1812);
  static const phosphor = Color(0xFF8DFFB2);
}
