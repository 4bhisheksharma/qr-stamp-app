import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_stamp/core/audio/sound_player.dart';
import 'package:qr_stamp/core/constants/app_info.dart';
import 'package:qr_stamp/core/paper/paper_texture.dart';
import 'package:qr_stamp/core/theme/app_theme.dart';
import 'package:qr_stamp/features/sound/presentation/bloc/sound_bloc.dart';
import 'package:qr_stamp/features/stamp/data/canvas_picture_sampler.dart';
import 'package:qr_stamp/features/stamp/data/canvas_stamp_renderer.dart';
import 'package:qr_stamp/features/stamp/data/package_qr_encoder.dart';
import 'package:qr_stamp/features/stamp/data/print_text.dart';
import 'package:qr_stamp/features/stamp/data/qr_scan_checker.dart';
import 'package:qr_stamp/features/stamp/data/sample_picture_repository.dart';
import 'package:qr_stamp/features/stamp/domain/repositories/picture_repository.dart';
import 'package:qr_stamp/features/stamp/domain/services/stamp_renderer.dart';
import 'package:qr_stamp/features/stamp/domain/usecases/build_scene.dart';
import 'package:qr_stamp/features/stamp/domain/usecases/compose_artwork.dart';
import 'package:qr_stamp/features/stamp/presentation/bloc/artwork_bloc.dart';
import 'package:qr_stamp/features/stamp/presentation/bloc/scan_bloc.dart';
import 'package:qr_stamp/features/stamp/presentation/widgets/stamp_pipeline.dart';
import 'package:qr_stamp/features/studio/domain/usecases/shuffle_look.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/section_bloc.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';
import 'package:qr_stamp/features/studio/presentation/pages/studio_page.dart';

/// Puts the app together: shared services first, then the blocs that use them, then the screen.
class QrStampApp extends StatelessWidget {
  const QrStampApp({required this.soundPlayer, super.key});

  final SoundPlayer soundPlayer;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<SoundPlayer>.value(value: soundPlayer),
        RepositoryProvider(create: (_) => PaperTexture()),
        RepositoryProvider<PictureRepository>(create: (_) => SamplePictureRepository()),
        RepositoryProvider<StampRenderer>(
          create: (context) => CanvasStampRenderer(context.read<PaperTexture>()),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SoundBloc(player: soundPlayer)),
          BlocProvider(create: (_) => StudioBloc(shuffleLook: ShuffleLook())),
          BlocProvider(create: (_) => SectionBloc()),
          BlocProvider(
            create: (context) => ArtworkBloc(
              renderer: context.read<StampRenderer>(),
              composeArtwork: ComposeArtwork(
                encoder: const PackageQrEncoder(),
                pictures: context.read<PictureRepository>(),
                sampler: CanvasPictureSampler(),
                buildScene: const BuildScene(PainterTextMeasurer()),
              ),
            ),
          ),
          BlocProvider(
            create: (context) => ScanBloc(checker: QrScanChecker(context.read<StampRenderer>())),
          ),
        ],
        child: MaterialApp(
          title: AppInfo.name,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          // Larger text is welcome up to the size at which the controls stop fitting.
          builder: (context, child) =>
              MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: child!),
          home: const StampPipeline(child: StudioPage()),
        ),
      ),
    );
  }
}
