import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/core/theme/app_fonts.dart';

/// Tests use a placeholder typeface unless the real ones are loaded.
Future<void> loadPrintFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await (FontLoader(
    AppFonts.sign,
  )..addFont(rootBundle.load('assets/fonts/Chango-Regular.ttf'))).load();
  await (FontLoader(AppFonts.body)
        ..addFont(rootBundle.load('assets/fonts/B612Mono-Regular.ttf'))
        ..addFont(rootBundle.load('assets/fonts/B612Mono-Bold.ttf')))
      .load();
}
