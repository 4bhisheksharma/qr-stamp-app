import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/features/guide/domain/entities/guide_step.dart';

/// Knows where the parts of the screen are that the guide points at.
class GuideTargets {
  final _parts = <GuideStep, BuildContext>{};

  /// Null when that part is not on the screen.
  Rect? boundsOf(GuideStep step) {
    final box = _parts[step]?.findRenderObject();
    return box is RenderBox && box.hasSize ? box.localToGlobal(Offset.zero) & box.size : null;
  }

  /// Side panels scroll when they are too tall for the screen.
  void bringIntoView(GuideStep step) {
    final part = _parts[step];
    if (part != null && Scrollable.maybeOf(part) != null) Scrollable.ensureVisible(part);
  }
}

/// Marks the part of the screen that some steps of the guide are about.
class GuideTarget extends StatefulWidget {
  const GuideTarget({required this.steps, required this.child, super.key});

  final Iterable<GuideStep> steps;
  final Widget child;

  @override
  State<GuideTarget> createState() => _GuideTargetState();
}

class _GuideTargetState extends State<GuideTarget> {
  late final _parts = context.read<GuideTargets>()._parts;

  @override
  void initState() {
    super.initState();
    for (final step in widget.steps) {
      _parts[step] = context;
    }
  }

  @override
  void dispose() {
    // When the layout changes, the new part is there before the old one is gone.
    _parts.removeWhere((_, part) => part == context);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
