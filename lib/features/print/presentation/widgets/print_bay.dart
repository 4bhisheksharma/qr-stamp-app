import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/audio/sound_effect.dart';
import 'package:qr_stamp/core/audio/sound_player.dart';
import 'package:qr_stamp/core/layout/window_layout.dart';
import 'package:qr_stamp/core/layout/window_scope.dart';
import 'package:qr_stamp/core/widgets/latch_keys.dart';
import 'package:qr_stamp/core/widgets/lever.dart';
import 'package:qr_stamp/features/print/domain/entities/print_job.dart';
import 'package:qr_stamp/features/print/domain/entities/print_settings.dart';
import 'package:qr_stamp/features/print/presentation/bloc/print_settings_bloc.dart';
import 'package:qr_stamp/features/print/presentation/bloc/printer_bloc.dart';
import 'package:qr_stamp/features/print/presentation/widgets/print_tray.dart';
import 'package:qr_stamp/features/print/presentation/widgets/sheet_dialog.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/stamp/presentation/bloc/artwork_bloc.dart';
import 'package:qr_stamp/features/studio/domain/entities/studio_section.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';

/// Pick a format, pull the lever, then collect the file from the tray. Below the stamp it is one
/// row; on small screens it fills the space it is given.
class PrintBay extends StatelessWidget {
  const PrintBay({super.key});

  static const double _keysWidth = 190;
  static const double _trayWidth = 400;
  static const double _wideGap = 18;
  static const double _gap = 12;
  static const double _leastTray = 136;

  static EdgeInsets _paddingOf(WindowLayout layout) =>
      EdgeInsets.symmetric(horizontal: 16, vertical: layout == WindowLayout.sideways ? 6 : 14);

  /// The least height it needs in one of the layouts for small screens.
  static double leastHeightOf(WindowLayout layout) =>
      _paddingOf(layout).vertical + WindowMetrics.control + _gap + _leastTray;

  @override
  Widget build(BuildContext context) {
    final WindowScope(:layout, :metrics) = WindowScope.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: StudioSection.print.label,
      child: Padding(
        padding: _paddingOf(layout),
        child: layout == WindowLayout.wide
            ? SizedBox(
                height: metrics.printBay,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: _wideGap,
                  children: [
                    SizedBox(width: _keysWidth, child: _StackedKeys()),
                    Flexible(
                      child: SizedBox(width: _trayWidth, child: PrintTray()),
                    ),
                    _PrintLever(),
                  ],
                ),
              )
            : const Column(
                spacing: _gap,
                children: [
                  Row(
                    spacing: _gap,
                    children: [
                      Expanded(child: _FormatKeys()),
                      Expanded(child: _ScaleKeys()),
                    ],
                  ),
                  Expanded(
                    child: Row(
                      spacing: _gap,
                      children: [
                        Expanded(child: PrintTray()),
                        _PrintLever(),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _StackedKeys extends StatelessWidget {
  const _StackedKeys();

  /// A short window has no height for the names, and the keys explain themselves.
  static const double _heightForLabels = 160;

  @override
  Widget build(BuildContext context) {
    final showLabels = WindowScope.of(context).metrics.printBay > _heightForLabels;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        _FormatKeys(showLabel: showLabels),
        _ScaleKeys(showLabel: showLabels),
      ],
    );
  }
}

class _FormatKeys extends StatelessWidget {
  const _FormatKeys({this.showLabel = false});

  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    return LatchKeys(
      label: 'Format',
      showLabel: showLabel,
      options: PrintFormat.values,
      value: context.select((PrintSettingsBloc bloc) => bloc.state.format),
      onChanged: (format) => context.changePrint((print) => print.copyWith(format: format)),
    );
  }
}

class _ScaleKeys extends StatelessWidget {
  const _ScaleKeys({this.showLabel = false});

  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final PrintSettings(:format, :scale) = context.watch<PrintSettingsBloc>().state;
    return LatchKeys(
      label: 'Picture size',
      showLabel: showLabel,
      options: PictureScale.values,
      value: scale,
      // A drawing and a sheet have a size of their own.
      onChanged: format == PrintFormat.png
          ? (PictureScale scale) => context.changePrint((print) => print.copyWith(scale: scale))
          : null,
    );
  }
}

class _PrintLever extends StatelessWidget {
  const _PrintLever();

  @override
  Widget build(BuildContext context) {
    final artwork = context.select((ArtworkBloc bloc) => bloc.state.artwork);
    final isSheet = context.select(
      (PrintSettingsBloc bloc) => bloc.state.format == PrintFormat.sheet,
    );
    final isPrinting = context.select((PrinterBloc bloc) => bloc.state is PrinterRunning);
    return Lever(
      label: isPrinting
          ? 'Printing'
          : isSheet
          ? 'Set up'
          : 'Print',
      onPulled: artwork == null || isPrinting
          ? null
          : () => isSheet ? _setUpSheet(context, artwork) : _print(context, artwork),
    );
  }

  Future<void> _setUpSheet(BuildContext context, StampArtwork artwork) async {
    final isAgreed = await showSheetDialog(context, artwork);
    if (isAgreed && context.mounted) _print(context, artwork);
  }

  void _print(BuildContext context, StampArtwork artwork) {
    context.read<SoundPlayer>().play(SoundEffect.printer);
    context.read<PrinterBloc>().add(
      PrinterStarted(
        PrintJob(
          artwork: artwork,
          settings: context.read<PrintSettingsBloc>().state,
          caption: context.read<StudioBloc>().state.settings.caption,
        ),
      ),
    );
  }
}

extension ChangePrint on BuildContext {
  void changePrint(PrintSettings Function(PrintSettings print) change) {
    final settings = read<PrintSettingsBloc>();
    settings.add(PrintSettingsChanged(change(settings.state)));
  }
}
