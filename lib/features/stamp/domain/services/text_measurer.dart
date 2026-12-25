import 'package:qr_stamp/features/stamp/domain/entities/stamp_scene.dart';

abstract interface class TextMeasurer {
  double widthOf(String text, PrintFont font, double size);
}
