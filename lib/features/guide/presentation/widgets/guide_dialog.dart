import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_stamp/core/layout/place_beside.dart';
import 'package:qr_stamp/core/motion/app_motion.dart';
import 'package:qr_stamp/features/guide/domain/entities/guide_step.dart';
import 'package:qr_stamp/features/guide/presentation/bloc/guide_bloc.dart';
import 'package:qr_stamp/features/guide/presentation/widgets/guide_card.dart';
import 'package:qr_stamp/features/guide/presentation/widgets/guide_highlight.dart';
import 'package:qr_stamp/features/guide/presentation/widgets/guide_target.dart';

/// Walks through the screen, lighting up the real controls one group at a time. [onStep] brings
/// the controls of a step into view on screens that only show one group.
Future<void> showGuide(BuildContext context, {required ValueChanged<GuideStep> onStep}) {
  // Puts the on-screen keyboard away, and keeps it away once the guide is closed.
  FocusManager.instance.primaryFocus?.unfocus();
  return showGeneralDialog<void>(
    context: context,
    barrierColor: Colors.transparent,
    transitionDuration: Duration.zero,
    pageBuilder: (_, _, _) => BlocProvider(
      create: (_) => GuideBloc(),
      child: GuideDialog(onStep: onStep),
    ),
  );
}

class GuideDialog extends StatefulWidget {
  const GuideDialog({required this.onStep, super.key});

  final ValueChanged<GuideStep> onStep;

  @override
  State<GuideDialog> createState() => _GuideDialogState();
}

class _GuideDialogState extends State<GuideDialog> {
  /// Space between the lit part and the card, and between the card and the screen's edge.
  static const double _gap = 12;
  static const double _cardWidth = 300;
  static const _move = Duration(milliseconds: 320);
  static const _curve = Cubic(0.3, 0, 0.2, 1);

  final _card = GlobalKey();
  Rect? _lit;
  Offset? _spot;

  @override
  void initState() {
    super.initState();
    _show(context.read<GuideBloc>().state);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Turning the phone moves everything, and so does a keyboard on its way out.
    MediaQuery.of(context);
    _placeAfterLayout();
  }

  void _show(GuideStep step) {
    // The page cannot change while this one is being built.
    scheduleMicrotask(() {
      if (!mounted) return;
      widget.onStep(step);
      context.read<GuideTargets>().bringIntoView(step);
    });
    _placeAfterLayout();
  }

  /// Both the lit part and the card have to be laid out before the card can go beside it.
  void _placeAfterLayout() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    final lit = context.read<GuideTargets>().boundsOf(context.read<GuideBloc>().state);
    final card = _card.currentContext?.size;
    if (lit == null || card == null) return;
    final MediaQueryData(:size, :viewPadding) = MediaQuery.of(context);
    final spot = placeBeside(lit, card, viewPadding.deflateRect(Offset.zero & size), _gap);
    if (lit != _lit || spot != _spot) {
      setState(() {
        _lit = lit;
        _spot = spot;
      });
    }
  });

  @override
  Widget build(BuildContext context) {
    final guide = context.read<GuideBloc>();
    final duration = AppMotion.duration(context, _move);
    final width = min(
      _cardWidth,
      MediaQuery.sizeOf(context).width - MediaQuery.viewPaddingOf(context).horizontal - 2 * _gap,
    );
    final spot = _spot;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            guide.add(const GuideNextPressed()),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            guide.add(const GuideBackPressed()),
        const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.pop(context),
      },
      child: Stack(
        children: [
          if (_lit case final lit?)
            Positioned.fill(
              child: GuideHighlight(lit: lit, duration: duration, curve: _curve),
            ),
          AnimatedPositioned(
            // Starts anew once its place is known, so that it does not slide in from a corner.
            key: ValueKey(spot == null),
            duration: duration,
            curve: _curve,
            left: spot?.dx ?? 0,
            top: spot?.dy ?? 0,
            width: width,
            child: Opacity(
              opacity: spot == null ? 0 : 1,
              child: BlocConsumer<GuideBloc, GuideStep>(
                key: _card,
                listener: (_, step) => _show(step),
                builder: (context, step) => GuideCard(
                  step: step,
                  onNext: () => guide.add(const GuideNextPressed()),
                  onBack: () => guide.add(const GuideBackPressed()),
                  onClose: () => Navigator.pop(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
