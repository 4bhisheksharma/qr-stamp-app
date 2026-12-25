import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/features/stamp/presentation/bloc/artwork_bloc.dart';
import 'package:qr_stamp/features/stamp/presentation/bloc/scan_bloc.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';

/// Passes each new design on to be drawn, and each new stamp on to be tested. The blocs do not
/// know about each other.
class StampPipeline extends StatefulWidget {
  const StampPipeline({required this.child, super.key});

  final Widget child;

  @override
  State<StampPipeline> createState() => _StampPipelineState();
}

class _StampPipelineState extends State<StampPipeline> {
  @override
  void initState() {
    super.initState();
    _draw(context.read<StudioBloc>().state);
  }

  void _draw(StudioState studio) =>
      context.read<ArtworkBloc>().add(ArtworkRequested(studio.settings));

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<StudioBloc, StudioState>(
          listenWhen: (before, now) => before.settings != now.settings,
          listener: (_, studio) => _draw(studio),
        ),
        BlocListener<ArtworkBloc, ArtworkState>(
          listener: (context, state) {
            if (state.result case final result?) {
              context.read<ScanBloc>().add(ScanRequested(result));
            }
          },
        ),
      ],
      child: widget.child,
    );
  }
}
