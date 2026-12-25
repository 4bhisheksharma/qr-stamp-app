import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/motion/app_motion.dart';
import 'package:qr_stamp/core/motion/entrance.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/features/stamp/presentation/bloc/scan_bloc.dart';

/// Shows whether the finished stamp can really be scanned.
class ScanBadge extends StatelessWidget {
  const ScanBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.select((ScanBloc bloc) => bloc.state.status);
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 6, 14, 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: Color(0x2416191D), offset: Offset(0, 1), blurRadius: 2.6),
          ],
        ),
        child: Wrap(
          spacing: 8,
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                _Light(status: status),
                Entrance(
                  key: ValueKey(status),
                  duration: const Duration(milliseconds: 180),
                  from: const Offset(0, 4),
                  child: Text(status.title, style: AppTextStyles.button),
                ),
              ],
            ),
            if (status.advice case final advice?) Text(advice, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

/// Pulses while the stamp is being tested.
class _Light extends StatefulWidget {
  const _Light({required this.status});

  final ScanStatus status;

  @override
  State<_Light> createState() => _LightState();
}

class _LightState extends State<_Light> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late final _scale = Tween(
    begin: 1.0,
    end: 0.55,
  ).chain(CurveTween(curve: Curves.easeInOut)).animate(_pulse);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(_Light old) {
    super.didUpdateWidget(old);
    if (widget.status != old.status) _update();
  }

  void _update() {
    if (widget.status == ScanStatus.checking && !AppMotion.isReduced(context)) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: switch (widget.status) {
            ScanStatus.checking || ScanStatus.noLink => AppColors.idle,
            ScanStatus.good => AppColors.good,
            ScanStatus.weak => AppColors.warn,
            ScanStatus.lost || ScanStatus.linkTooLong => AppColors.bad,
          },
        ),
      ),
    );
  }
}
