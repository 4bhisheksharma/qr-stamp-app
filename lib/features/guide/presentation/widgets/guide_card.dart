import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/core/audio/sound_player.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/core/widgets/paper_card.dart';
import 'package:qr_stamp/core/widgets/pressable.dart';
import 'package:qr_stamp/core/widgets/push_key.dart';
import 'package:qr_stamp/features/guide/domain/entities/guide_step.dart';

/// What one step says, and the ways on from it.
class GuideCard extends StatelessWidget {
  const GuideCard({
    required this.step,
    required this.onNext,
    required this.onBack,
    required this.onClose,
    super.key,
  });

  final GuideStep step;
  final VoidCallback onNext;
  final VoidCallback onBack;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return PaperCard(
      radius: 12,
      shadow: const BoxShadow(color: Color(0x5916191D), offset: Offset(0, 16), blurRadius: 34),
      padding: 18,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Step ${step.index + 1} of ${GuideStep.values.length}',
                    style: AppTextStyles.label,
                  ),
                  const SizedBox(height: 4),
                  Text(step.title, style: AppTextStyles.heading.copyWith(fontSize: 17)),
                  const SizedBox(height: 8),
                  Text(step.body, style: AppTextStyles.body.copyWith(fontSize: 13)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            spacing: 8,
            children: [
              if (!step.isLast) _Skip(onPressed: onClose),
              const Spacer(),
              if (!step.isFirst) PushKey(label: 'Back', text: 'Back', onPressed: onBack),
              PushKey(
                label: step.isLast ? 'Done' : 'Next',
                text: step.isLast ? 'Done' : 'Next',
                style: PushKeyStyle.primary,
                autofocus: true,
                onPressed: step.isLast ? onClose : onNext,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Skip extends StatelessWidget {
  const _Skip({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onPressed: () {
        context.read<SoundPlayer>().play(SoundEffect.key);
        onPressed();
      },
      builder: (context, state) => Semantics(
        button: true,
        child: ControlOutline(
          color: state.isFocused ? AppColors.focus : null,
          radius: 4,
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            alignment: Alignment.center,
            child: Text(
              'Skip',
              style: AppTextStyles.label.copyWith(decoration: TextDecoration.underline),
            ),
          ),
        ),
      ),
    );
  }
}
