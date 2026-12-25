import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_stamp/core/audio/sound_player.dart';
import 'package:qr_stamp/core/constants/app_info.dart';
import 'package:qr_stamp/core/theme/app_theme.dart';
import 'package:qr_stamp/features/sound/presentation/bloc/sound_bloc.dart';
import 'package:qr_stamp/features/studio/domain/usecases/shuffle_look.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';
import 'package:qr_stamp/features/studio/presentation/pages/studio_page.dart';

/// Puts the app together: shared services first, then the blocs that use them, then the screen.
class QrStampApp extends StatelessWidget {
  const QrStampApp({required this.soundPlayer, super.key});

  final SoundPlayer soundPlayer;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<SoundPlayer>.value(
      value: soundPlayer,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SoundBloc(player: soundPlayer)),
          BlocProvider(create: (_) => StudioBloc(shuffleLook: ShuffleLook())),
        ],
        child: MaterialApp(
          title: AppInfo.name,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const StudioPage(),
        ),
      ),
    );
  }
}
