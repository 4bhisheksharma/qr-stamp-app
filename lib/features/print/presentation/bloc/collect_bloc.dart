import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/features/print/domain/entities/print_job.dart';
import 'package:qr_stamp/features/print/domain/services/file_delivery.dart';

part 'collect_event.dart';
part 'collect_state.dart';

/// Takes the printed file out of the tray, and out of the app.
class CollectBloc extends Bloc<CollectEvent, CollectState> {
  CollectBloc({required this._delivery}) : super(const CollectIdle()) {
    on<CollectEvent>(_onPressed, transformer: droppable());
  }

  final FileDelivery _delivery;

  Future<void> _onPressed(CollectEvent event, Emitter<CollectState> emit) async {
    // So that the same outcome twice in a row is news both times.
    emit(const CollectIdle());
    final file = event.file;
    try {
      switch (event) {
        case CollectSavePressed():
          if (await _delivery.save(file)) emit(CollectSaved(file.type));
        case CollectCopyPressed():
          await _delivery.copy(file);
          emit(const CollectCopied());
      }
    } on PhotosNotAllowed {
      emit(const CollectNotAllowed());
    } on Object catch (error, stack) {
      addError(error, stack);
      emit(event is CollectCopyPressed ? const CollectCopyFailed() : const CollectSaveFailed());
    }
  }
}
