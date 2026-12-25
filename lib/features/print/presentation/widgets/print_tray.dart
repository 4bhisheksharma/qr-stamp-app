import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/graphics/inset_decoration.dart';
import 'package:qr_stamp/core/motion/app_motion.dart';
import 'package:qr_stamp/core/motion/entrance.dart';
import 'package:qr_stamp/core/widgets/push_key.dart';
import 'package:qr_stamp/features/print/domain/entities/print_job.dart';
import 'package:qr_stamp/features/print/presentation/bloc/collect_bloc.dart';
import 'package:qr_stamp/features/print/presentation/bloc/printer_bloc.dart';
import 'package:qr_stamp/features/print/presentation/widgets/paper_feed.dart';
import 'package:qr_stamp/features/print/presentation/widgets/printed_paper.dart';

/// The slot that the paper comes out of, and the tray below it to collect it from.
class PrintTray extends StatelessWidget {
  const PrintTray({super.key});

  static const double _slotHeight = 20;

  /// How far the tray reaches up behind the slot.
  static const double _overlap = 9;

  @override
  Widget build(BuildContext context) {
    return const Stack(
      children: [
        Positioned.fill(top: _slotHeight - _overlap, left: 13, right: 13, child: _Tray()),
        Positioned(top: 0, left: 0, right: 0, height: _slotHeight, child: _Slot()),
      ],
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFAFBF9), Color(0xFFA7ADA6), Color(0xFFCFD4CD)],
          stops: [0, 0.55, 1],
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x73000000), offset: Offset(0, 2), blurRadius: 2.6),
        ],
      ),
      child: const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14),
          child: SizedBox(
            width: double.infinity,
            height: 6,
            child: ColoredBox(color: Color(0xFF000000)),
          ),
        ),
      ),
    );
  }
}

class _Tray extends StatelessWidget {
  const _Tray();

  static const double _gap = 16;
  static const double _tightGap = 8;

  /// With less room than this, everything is kept narrow so that the paper still shows.
  static const double _roomyWidth = 190;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PrinterBloc>().state;
    final job = state.job;
    final file = state is PrinterDone ? state.file : null;
    final message = switch (state) {
      PrinterRunning() => 'Printing',
      PrinterDone(:final file) => 'Printed. Your ${file.type.label} is ready to download.',
      PrinterReady() || PrinterFailed() => 'Pull the lever to print',
    };
    return Semantics(
      container: true,
      explicitChildNodes: true,
      liveRegion: true,
      label: message,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 15, 10, 8),
          decoration: const InsetDecoration(
            radius: 12,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0D090C), Color(0xFF3A3038)],
            ),
            insets: [BoxShadow(blurRadius: 9.5)],
          ),
          child: LayoutBuilder(
            builder: (context, room) => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: room.maxWidth >= _roomyWidth ? _gap : _tightGap,
              children: [
                if (job != null)
                  Flexible(
                    child: PaperFeed(
                      key: ObjectKey(job),
                      isMoving: state is PrinterRunning,
                      child: PrintedPaper(artwork: job.artwork, sheet: job.sheet, hasShadow: true),
                    ),
                  ),
                if (file != null)
                  _Collect(file, isRoomy: room.maxWidth >= _roomyWidth)
                else
                  // Beside the paper it keeps its width, and on its own it may need two lines.
                  Flexible(
                    flex: job == null ? 1 : 0,
                    child: ExcludeSemantics(
                      child: Text(
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFFD3CAD0)),
                      ),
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

/// The keys that take the finished file out of the app.
class _Collect extends StatelessWidget {
  const _Collect(this.file, {required this.isRoomy});

  final PrintedFile file;
  final bool isRoomy;

  @override
  Widget build(BuildContext context) {
    final collect = context.read<CollectBloc>();
    final download = 'Download ${file.type.label}';
    return Entrance(
      duration: const Duration(milliseconds: 280),
      fromScale: 0.85,
      curve: AppMotion.spring,
      child: IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            PushKey(
              label: download,
              text: isRoomy ? download : 'Download',
              padding: isRoomy ? 12 : 8,
              style: PushKeyStyle.primary,
              onPressed: () => collect.add(CollectSavePressed(file)),
            ),
            if (file.type == PrintedFileType.png)
              PushKey(
                label: 'Copy',
                text: 'Copy',
                onPressed: () => collect.add(CollectCopyPressed(file)),
              ),
          ],
        ),
      ),
    );
  }
}
