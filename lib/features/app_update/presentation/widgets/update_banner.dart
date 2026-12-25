import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/motion/entrance.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/core/widgets/push_key.dart';
import 'package:qr_stamp/features/app_update/presentation/bloc/app_update_bloc.dart';

/// Offers to install a new version that has been downloaded.
class UpdateBanner extends StatelessWidget {
  const UpdateBanner({super.key});

  static const double _maxWidth = 400;

  @override
  Widget build(BuildContext context) {
    final update = context.watch<AppUpdateBloc>();
    if (update.state != AppUpdateState.ready) return const SizedBox();
    return Entrance(
      duration: const Duration(milliseconds: 160),
      from: const Offset(0, -8),
      child: Semantics(
        container: true,
        liveRegion: true,
        child: Container(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(color: Color(0x4016191D), offset: Offset(0, 8), blurRadius: 20),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Text(
                'A new version is ready. Updating restarts the app and clears this design.',
                style: AppTextStyles.body.copyWith(color: const Color(0xFFFFFFFF)),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: 8,
                children: [
                  PushKey(
                    label: 'Later',
                    text: 'Later',
                    onPressed: () => update.add(const AppUpdateLaterPressed()),
                  ),
                  PushKey(
                    label: 'Update',
                    text: 'Update',
                    style: PushKeyStyle.primary,
                    onPressed: () => update.add(const AppUpdateInstallPressed()),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
