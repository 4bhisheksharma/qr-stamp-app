import 'package:flutter/painting.dart';
import 'package:qr_stamp/core/theme/app_fonts.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_scene.dart';
import 'package:qr_stamp/features/stamp/domain/services/text_measurer.dart';

/// The typeface of the words printed on a stamp, and the file it comes from.
({String family, FontWeight weight, String file}) typefaceOf(PrintFont font) => switch (font) {
  PrintFont.price => (
    family: AppFonts.sign,
    weight: FontWeight.w400,
    file: 'assets/fonts/Chango-Regular.ttf',
  ),
  PrintFont.caption => (
    family: AppFonts.body,
    weight: FontWeight.w700,
    file: 'assets/fonts/B612Mono-Bold.ttf',
  ),
};

/// Pasted text can hold line breaks, but a stamp has one line.
String onOneLine(String text) => text.replaceAll(RegExp(r'\s'), ' ');

/// Lays out one line of text in a typeface printed on the stamp.
TextPainter layOutPrintText(
  String text,
  PrintFont font,
  double size, {
  Color color = const Color(0xFF000000),
}) => TextPainter(
  text: TextSpan(
    text: onOneLine(text),
    style: TextStyle(
      fontFamily: typefaceOf(font).family,
      fontWeight: typefaceOf(font).weight,
      fontSize: size,
      color: color,
    ),
  ),
  textDirection: TextDirection.ltr,
  maxLines: 1,
)..layout();

class PainterTextMeasurer implements TextMeasurer {
  const PainterTextMeasurer();

  @override
  double widthOf(String text, PrintFont font, double size) {
    final line = layOutPrintText(text, font, size);
    final width = line.width;
    line.dispose();
    return width;
  }
}
