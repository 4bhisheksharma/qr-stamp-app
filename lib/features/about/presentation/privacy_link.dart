import 'package:flutter/widgets.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/core/widgets/pressable.dart';
import 'package:qr_stamp/features/about/presentation/privacy_dialog.dart';

class PrivacyLink extends StatelessWidget {
  const PrivacyLink({super.key});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onPressed: () => showPrivacyDialog(context),
      builder: (context, state) => Semantics(
        button: true,
        child: ControlOutline(
          color: state.isFocused ? AppColors.focus : null,
          radius: 2,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Privacy',
              maxLines: 1,
              style: AppTextStyles.small.copyWith(
                color: state.isHeld ? AppColors.tomato : AppColors.muted,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
