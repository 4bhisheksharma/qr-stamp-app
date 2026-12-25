import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:qr_stamp/core/constants/app_info.dart';
import 'package:qr_stamp/core/motion/app_motion.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/core/widgets/pressable.dart';
import 'package:url_launcher/url_launcher.dart';

/// Who made this, with a link to their website.
class Credit extends StatelessWidget {
  const Credit({super.key});

  void _open() =>
      unawaited(launchUrl(Uri.parse(AppInfo.authorUrl), mode: LaunchMode.externalApplication));

  @override
  Widget build(BuildContext context) {
    final words = AppTextStyles.small.copyWith(color: AppColors.muted);
    return Pressable(
      onPressed: _open,
      builder: (context, state) => Semantics(
        link: true,
        label: 'Made with love by ${AppInfo.authorName}',
        excludeSemantics: true,
        child: ControlOutline(
          color: state.isFocused ? AppColors.focus : null,
          radius: 2,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Made with ', style: words),
                _Heart(isBeating: state.isHeld),
                Text(' by ', style: words),
                Text(
                  AppInfo.authorName,
                  style: words.copyWith(
                    color: state.isHeld ? AppColors.tomato : AppColors.ink,
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Heart extends StatefulWidget {
  const _Heart({required this.isBeating});

  final bool isBeating;

  @override
  State<_Heart> createState() => _HeartState();
}

class _HeartState extends State<_Heart> with SingleTickerProviderStateMixin {
  late final _beat = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

  @override
  void didUpdateWidget(_Heart old) {
    super.didUpdateWidget(old);
    if (widget.isBeating == old.isBeating || AppMotion.isReduced(context)) return;
    // Letting go finishes the current beat.
    widget.isBeating ? _beat.repeat() : _beat.forward();
  }

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _beat,
      child: const Text('\u2764\uFE0F', style: TextStyle(fontSize: 11, height: 1.45)),
      builder: (context, child) =>
          Transform.scale(scale: 1 + 0.25 * sin(_beat.value * pi).abs(), child: child),
    );
  }
}
