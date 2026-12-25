import 'package:material_ui/material_ui.dart';
import 'package:qr_stamp/core/motion/app_motion.dart';
import 'package:qr_stamp/core/widgets/paper_card.dart';

/// Lifts a [PaperDialog] off the page. Null when it is closed without an answer.
Future<T?> showPaperDialog<T>(BuildContext context, WidgetBuilder builder) => showGeneralDialog<T>(
  context: context,
  barrierDismissible: true,
  barrierLabel: 'Close',
  barrierColor: const Color(0x7316191D),
  transitionDuration: AppMotion.duration(context, const Duration(milliseconds: 200)),
  transitionBuilder: (context, animation, _, child) {
    final shown = Curves.easeOut.transform(animation.value);
    return Opacity(
      opacity: shown,
      child: Transform.translate(
        offset: Offset(0, 10 * (1 - shown)),
        child: Transform.scale(scale: 0.98 + 0.02 * shown, child: child),
      ),
    );
  },
  pageBuilder: (context, _, _) => builder(context),
);

/// A piece of paper in the middle of the screen, which keeps clear of the edges.
class PaperDialog extends StatelessWidget {
  const PaperDialog({required this.maxWidth, required this.child, super.key});

  /// Up to this screen width there is little room, so things go below each other.
  static const double _narrow = 600;

  static bool isNarrow(BuildContext context) => MediaQuery.sizeOf(context).width <= _narrow;

  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.all(12),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: PaperCard(
            radius: 14,
            shadow: const BoxShadow(
              color: Color(0x4D16191D),
              offset: Offset(0, 24),
              blurRadius: 54,
            ),
            padding: isNarrow(context) ? 16 : 22,
            child: child,
          ),
        ),
      ),
    );
  }
}
