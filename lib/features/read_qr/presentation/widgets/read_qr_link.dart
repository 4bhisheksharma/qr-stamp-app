import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/features/notice/presentation/bloc/notice_bloc.dart';
import 'package:qr_stamp/features/read_qr/presentation/bloc/read_qr_bloc.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';

/// Puts the text of a QR code in the link field, and says how the search went.
class ReadQrLink extends StatelessWidget {
  const ReadQrLink({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ReadQrBloc, ReadQrState>(
      listener: (context, state) {
        if (state is ReadQrFound) {
          final studio = context.read<StudioBloc>();
          studio.add(StudioSettingsChanged(studio.state.settings.copyWith(link: state.text)));
        }
        if (_describe(state) case final message?) {
          context.read<NoticeBloc>().add(NoticeShown(message));
        }
      },
      child: child,
    );
  }

  static String? _describe(ReadQrState state) => switch (state) {
    ReadQrIdle() => null,
    ReadQrSearching() => 'Looking for a QR code…',
    ReadQrFound() => 'Copied from your QR code.',
    ReadQrMissing() => 'No QR code found. Try a sharper or closer picture.',
    ReadQrUnreadable() => 'That picture could not be opened. Try a PNG or JPG.',
  };
}
