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
  static const keyText = soot;
  static const keyTextOff = Color(0xFF8D938C);
  static const keyLampOff = Color(0xFFA3AAA2);
  static const keyPressedTop = Color(0xFFD9DDD6);
  static const keyPressedBottom = Color(0xFFE9ECE7);
  static const tomato = Color(0xFFCF3426);
  static const tomatoTop = Color(0xFFDD4B3A);
  static const tomatoBottom = Color(0xFFC43022);
  static const tomatoEdge = Color(0xFF7D1A10);

  // Faders
  static const faderMark = Color(0xFFA5ABA4);
  static const faderRib = Color(0xFFAEB4AD);

  // Lit displays
  static const tube = Color(0xFF0B1812);
  static const phosphor = Color(0xFF8DFFB2);

  /// The scan light while a stamp is being tested.
  static const idle = Color(0xFF8B939D);
}
