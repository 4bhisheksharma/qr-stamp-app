import 'package:flutter/widgets.dart';
import 'package:qr_stamp/core/motion/app_motion.dart';
import 'package:qr_stamp/features/print/presentation/bloc/printer_bloc.dart';

/// Feeds its child out of the slot above it, line by line in time with the printer's sound.
class PaperFeed extends StatefulWidget {
  const PaperFeed({required this.isMoving, required this.child, super.key});

  /// Whether the paper is coming out now. If not, it is out already.
  final bool isMoving;
  final Widget child;

  @override
  State<PaperFeed> createState() => _PaperFeedState();
}

class _PaperFeedState extends State<PaperFeed> with SingleTickerProviderStateMixin {
  /// As many as can be heard in the sound.
  static const _lines = 22;

  /// How far above its place the paper starts, compared to its height.
  static const _start = 1.15;

  late final _feed = AnimationController(vsync: this, duration: PrinterBloc.runTime);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_feed.isDismissed) return;
    if (widget.isMoving && !AppMotion.isReduced(context)) {
      _feed.forward();
    } else {
      _feed.value = 1;
    }
  }

  @override
  void dispose() {
    _feed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _feed,
      child: RepaintBoundary(child: widget.child),
      builder: (context, paper) {
        final fed = (_feed.value * _lines).floor() / _lines;
        return FractionalTranslation(translation: Offset(0, -_start * (1 - fed)), child: paper);
      },
    );
  }
}
