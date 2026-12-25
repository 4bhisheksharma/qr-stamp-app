import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/bloc/latest_event.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/stamp/domain/services/stamp_renderer.dart';
import 'package:qr_stamp/features/stamp/domain/usecases/compose_artwork.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';

part 'artwork_event.dart';
part 'artwork_state.dart';

/// Keeps the drawn stamp in step with the design.
class ArtworkBloc extends Bloc<ArtworkEvent, ArtworkState> {
  ArtworkBloc({required this._renderer, required this._composeArtwork})
    : super(const ArtworkState()) {
    on<ArtworkRequested>(_onRequested, transformer: latestEvent());
  }

  final StampRenderer _renderer;
  final ComposeArtwork _composeArtwork;

  Future<void> _onRequested(ArtworkRequested event, Emitter<ArtworkState> emit) async {
    await _renderer.load();
    emit(ArtworkState(await _composeArtwork(event.settings)));
  }
}
