import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/layout/window_layout.dart';
import 'package:qr_stamp/core/layout/window_scope.dart';
import 'package:qr_stamp/core/motion/app_motion.dart';
import 'package:qr_stamp/core/motion/entrance.dart';
import 'package:qr_stamp/features/stamp/presentation/bloc/artwork_bloc.dart';
import 'package:qr_stamp/features/stamp/presentation/widgets/color_wash.dart';
import 'package:qr_stamp/features/stamp/presentation/widgets/scan_badge.dart';
import 'package:qr_stamp/features/stamp/presentation/widgets/stamp_nudge.dart';
import 'package:qr_stamp/features/stamp/presentation/widgets/stamp_view.dart';

/// Where the stamp lies while it is being designed, with the scan result below it.
class StampStage extends StatelessWidget {
  const StampStage({super.key});

  /// With less height than this, such as above an on-screen keyboard, only the colours show.
  static const double _leastHeight = 110;

  @override
  Widget build(BuildContext context) {
    final artwork = context.select((ArtworkBloc bloc) => bloc.state.artwork);
    final isRoomy = WindowScope.of(context).layout == WindowLayout.wide;
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (artwork != null) ColorWash(artwork: artwork),
          LayoutBuilder(
            builder: (context, space) => space.maxHeight < _leastHeight
                ? const SizedBox()
                : Padding(
                    padding: isRoomy
                        ? const EdgeInsets.fromLTRB(28, 28, 28, 16)
                        : const EdgeInsets.fromLTRB(14, 14, 14, 10),
                    child: Column(
                      spacing: isRoomy ? 16 : 10,
                      children: [
                        Expanded(
                          child: artwork == null
                              ? const SizedBox()
                              : Entrance(
                                  duration: const Duration(milliseconds: 420),
                                  from: const Offset(0, -14),
                                  fromScale: 1.03,
                                  curve: AppMotion.spring,
                                  child: StampNudge(child: StampView(artwork: artwork)),
                                ),
                        ),
                        const ScanBadge(),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
