import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_stamp/core/motion/app_motion.dart';
import 'package:qr_stamp/core/paper/paper_texture.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/theme/app_text_styles.dart';
import 'package:qr_stamp/core/widgets/latch_keys.dart';
import 'package:qr_stamp/core/widgets/paper_background.dart';
import 'package:qr_stamp/core/widgets/push_key.dart';
import 'package:qr_stamp/core/widgets/rocker_switch.dart';
import 'package:qr_stamp/features/print/domain/entities/print_settings.dart';
import 'package:qr_stamp/features/print/domain/entities/sheet_layout.dart';
import 'package:qr_stamp/features/print/presentation/bloc/print_settings_bloc.dart';
import 'package:qr_stamp/features/print/presentation/widgets/printed_paper.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';

/// Sets up a page of copies. True when the person wants to print it.
Future<bool> showSheetDialog(BuildContext context, StampArtwork artwork) async {
  final isAgreed = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close',
    barrierColor: const Color(0x7316191D),
    transitionDuration: AppMotion.duration(context, const Duration(milliseconds: 200)),
    transitionBuilder: (context, animation, _, child) {
      final shown = Curves.easeOut.transform(animation.value);
      return Opacity(
        opacity: shown,
        child: Transform.translate(
          offset: Offset(0, 10 * (1 - shown)),
          child: Transform.scale(scale: 0.98 + 0.02 * shown, child: child),
        ),
      );
    },
    pageBuilder: (context, _, _) => SheetDialog(artwork: artwork),
  );
  return isAgreed ?? false;
}

class SheetDialog extends StatelessWidget {
  const SheetDialog({required this.artwork, super.key});

  static const double _margin = 12;

  /// Up to this screen width, the page is shown below the options instead of beside them.
  static const double _narrow = 600;

  final StampArtwork artwork;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final isNarrow = screen.width <= _narrow;
    final options = _Options(artwork: artwork);
    final page = _Page(
      artwork: artwork,
      height: isNarrow ? min(170, screen.height * 0.24) : min(360, screen.height * 0.6),
    );
    return SafeArea(
      minimum: const EdgeInsets.all(_margin),
      child: Center(
        child: _Card(
          padding: isNarrow ? 16 : 22,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'Set up your sheet',
                  style: AppTextStyles.heading.copyWith(fontSize: 20),
                ),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: isNarrow
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 14,
                          children: [options, page],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 24,
                          children: [
                            Expanded(flex: 23, child: options),
                            Expanded(flex: 20, child: page),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 20),
              const _Actions(),
            ],
          ),
        ),
      ),
    );
  }
}

/// The piece of paper that the dialog is written on.
class _Card extends StatelessWidget {
  const _Card({required this.padding, required this.child});

  static const double _maxWidth = 660;
  static const _corners = BorderRadius.all(Radius.circular(14));

  final double padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      child: Container(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        decoration: const BoxDecoration(
          borderRadius: _corners,
          boxShadow: [BoxShadow(color: Color(0x4D16191D), offset: Offset(0, 24), blurRadius: 54)],
        ),
        child: ClipRRect(
          borderRadius: _corners,
          child: PaperBackground(
            texture: context.read<PaperTexture>(),
            child: Material(
              type: MaterialType.transparency,
              child: Padding(padding: EdgeInsets.all(padding), child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: 10,
      children: [
        PushKey(label: 'Cancel', text: 'Cancel', onPressed: () => Navigator.pop(context, false)),
        PushKey(
          label: 'Print sheet',
          text: 'Print sheet',
          style: PushKeyStyle.primary,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
  }
}

class _Options extends StatelessWidget {
  const _Options({required this.artwork});

  final StampArtwork artwork;

  @override
  Widget build(BuildContext context) {
    final sheet = context.select((PrintSettingsBloc bloc) => bloc.state.sheet);
    final layout = SheetLayout.of(sheet, artwork.scene);
    final isFull = sheet.kind == SheetKind.full;
    void change(SheetSettings sheet) {
      final settings = context.read<PrintSettingsBloc>();
      settings.add(PrintSettingsChanged(settings.state.copyWith(sheet: sheet)));
    }

    final amount = isFull
        ? '${layout.positions.length} on the page.'
        : 'One piece, with the page cut to its size.';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        LatchKeys(
          label: 'Layout',
          showLabel: true,
          options: SheetKind.values,
          value: sheet.kind,
          onChanged: (kind) => change(sheet.copyWith(kind: kind)),
        ),
        LatchKeys(
          label: 'Width of each',
          showLabel: true,
          options: PieceWidth.values,
          value: sheet.width,
          onChanged: (width) => change(sheet.copyWith(width: width)),
        ),
        if (isFull) ...[
          LatchKeys(
            label: 'Page',
            showLabel: true,
            options: PageSize.values,
            value: sheet.page,
            onChanged: (page) => change(sheet.copyWith(page: page)),
          ),
          RockerSwitch(
            label: 'Cut marks',
            height: 30,
            isOn: sheet.cutMarks,
            onChanged: (cutMarks) => change(sheet.copyWith(cutMarks: cutMarks)),
          ),
        ],
        Text('$amount Test one with your phone before you cut.'),
        if (layout.isTooSmallToScan(artwork.scene))
          Text(
            'The dots will print very small. Choose a wider size or a coarser code.',
            style: AppTextStyles.button.copyWith(color: AppColors.bad),
          ),
      ],
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.artwork, required this.height});

  final StampArtwork artwork;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Preview of the printed page',
      child: Container(
        height: height,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.field, borderRadius: BorderRadius.circular(10)),
        child: Center(
          child: PrintedPaper(
            artwork: artwork,
            sheet: context.select((PrintSettingsBloc bloc) => bloc.state.sheet),
          ),
        ),
      ),
    );
  }
}
