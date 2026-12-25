import 'package:flutter/widgets.dart';
import 'package:qr_stamp/core/graphics/inset_decoration.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';

/// A small lit display that shows a number.
class Readout extends StatelessWidget {
  const Readout(this.text, {super.key});

  static const double width = 42;
  static const double _height = 19;

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: _height,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: const InsetDecoration(
        radius: 3,
        color: AppColors.tube,
        insets: [BoxShadow(offset: Offset(0, 1), blurRadius: 0.9)],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(text, style: AppTextStyles.readout, maxLines: 1),
      ),
    );
  }
}
