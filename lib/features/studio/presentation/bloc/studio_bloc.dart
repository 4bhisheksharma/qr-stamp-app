import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/features/studio/domain/entities/edit_history.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_fields.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_picture.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';
import 'package:qr_stamp/features/studio/domain/entities/studio_section.dart';
import 'package:qr_stamp/features/studio/domain/usecases/shuffle_look.dart';

part 'studio_event.dart';
part 'studio_state.dart';

/// The design being edited, with undo and redo.
class StudioBloc extends Bloc<StudioEvent, StudioState> {
  StudioBloc({required this._shuffleLook})
    : super(const StudioState(EditHistory(StampSettings.defaults))) {
    on<StudioSettingsChanged>((event, emit) => _change(emit, (_) => event.settings));
    on<StudioNumberAdjusted>(
      (event, emit) =>
          _change(emit, (now) => now.withNumber(event.field, event.value), edit: event.field),
    );
    on<StudioWordsEdited>(
      (event, emit) =>
          _change(emit, (now) => now.withWords(event.field, event.value), edit: event.field),
    );
    on<StudioSectionReset>((event, emit) => _change(emit, event.section.reset));
    on<StudioShuffled>((event, emit) => _change(emit, _shuffleLook.call));
    on<StudioRestarted>(
      (event, emit) => _change(emit, (now) => StampSettings.defaults.copyWith(link: now.link)),
    );
    on<StudioPictureAdded>(
      (event, emit) => _change(
        emit,
        (now) => now.copyWith(picture: OwnStampPicture(event.id), zoom: 1, panX: 0, panY: 0),
      ),
    );
    on<StudioPicturesKept>(
      (event, emit) => emit(
        StudioState(
          state.history.rewrite(
            (step) => switch (step.picture) {
              OwnStampPicture(:final id) when !event.ids.contains(id) => step.copyWith(
                picture: StampSettings.defaults.picture,
              ),
              _ => step,
            },
          ),
        ),
      ),
    );
    on<StudioEditSettled>((event, emit) => emit(StudioState(state.history.settle())));
    on<StudioUndone>((event, emit) => emit(StudioState(state.history.undo())));
    on<StudioRedone>((event, emit) => emit(StudioState(state.history.redo())));
  }

  final ShuffleLook _shuffleLook;

  void _change(
    Emitter<StudioState> emit,
    StampSettings Function(StampSettings now) change, {
    StampField? edit,
  }) => emit(StudioState(state.history.record(change(state.settings), edit: edit)));
}
