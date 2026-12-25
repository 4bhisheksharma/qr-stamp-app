import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/motion/entrance.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/features/notice/presentation/bloc/notice_bloc.dart';

/// The current notice. Taps go through it to whatever is below.
class NoticeBanner extends StatelessWidget {
  const NoticeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final NoticeState(:message, :count) = context.watch<NoticeBloc>().state;
    if (message == null) return const SizedBox();
    return IgnorePointer(
      child: Entrance(
        key: ValueKey(count),
        duration: const Duration(milliseconds: 160),
        from: const Offset(0, -8),
        child: Semantics(
          liveRegion: true,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [
                BoxShadow(color: Color(0x4016191D), offset: Offset(0, 8), blurRadius: 20),
              ],
            ),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: const Color(0xFFFFFFFF)),
            ),
          ),
        ),
      ),
    );
  }
}
