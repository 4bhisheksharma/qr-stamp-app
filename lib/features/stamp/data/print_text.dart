import 'package:flutter/painting.dart';
import 'package:qr_stamp/core/theme/app_fonts.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_scene.dart';
import 'package:qr_stamp/features/stamp/domain/services/text_measurer.dart';

/// Lays out one line of text in a typeface printed on the stamp.
TextPainter layOutPrintText(
  String text,
  PrintFont font,
  double size, {
  Color color = const Color(0xFF000000),
}) => TextPainter(
  text: TextSpan(
    // Pasted text can hold line breaks, but a stamp has one line.
    text: text.replaceAll(RegExp(r'\s'), ' '),
    style: switch (font) {
      PrintFont.price => TextStyle(fontFamily: AppFonts.sign, fontSize: size, color: color),
      PrintFont.caption => TextStyle(
        fontFamily: AppFonts.body,
        fontWeight: FontWeight.w700,
        fontSize: size,
        color: color,
      ),
    },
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
