import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/features/notice/presentation/bloc/notice_bloc.dart';
import 'package:qr_stamp/features/print/domain/entities/print_job.dart';
import 'package:qr_stamp/features/print/presentation/bloc/collect_bloc.dart';
import 'package:qr_stamp/features/print/presentation/bloc/printer_bloc.dart';

/// Says how printing, saving and copying went.
class PrintLink extends StatelessWidget {
  const PrintLink({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    void say(String message) => context.read<NoticeBloc>().add(NoticeShown(message));
    return MultiBlocListener(
      listeners: [
        BlocListener<PrinterBloc, PrinterState>(
          listenWhen: (_, now) => now is PrinterFailed,
          listener: (_, _) => say('Printing did not work. Try again.'),
        ),
        BlocListener<CollectBloc, CollectState>(
          listener: (_, state) {
            if (_describe(state) case final message?) say(message);
          },
        ),
      ],
      child: child,
    );
  }

  static String? _describe(CollectState state) => switch (state) {
    CollectIdle() => null,
    CollectSaved(type: PrintedFileType.png) => 'Saved to your photos',
    CollectSaved(:final type) => 'Saved your ${type.label}',
    CollectCopied() => 'Copied to clipboard',
    CollectNotAllowed() => 'Allow QR Stamp to add photos in your device settings first.',
    CollectSaveFailed() => 'That could not be saved. Try again.',
    CollectCopyFailed() => 'That could not be copied. Download it instead.',
  };
}
