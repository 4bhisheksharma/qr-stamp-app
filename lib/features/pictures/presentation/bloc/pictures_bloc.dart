import 'dart:typed_data';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/pictures/picture_chooser.dart';
import 'package:qr_stamp/features/pictures/domain/entities/own_picture.dart';
import 'package:qr_stamp/features/pictures/domain/repositories/own_picture_repository.dart';

part 'pictures_event.dart';
part 'pictures_state.dart';

/// The person's own pictures: brought back from earlier visits, added and removed.
class PicturesBloc extends Bloc<PicturesEvent, PicturesState> {
  PicturesBloc({required this._pictures, required this._chooser}) : super(const PicturesState()) {
    on<PicturesOpened>(_onOpened);
    on<PictureUploadPressed>(_onUploadPressed, transformer: droppable());
    on<PictureRemoved>(_onRemoved);
  }

  final OwnPictureRepository _pictures;
  final PictureChooser _chooser;

  Future<void> _onOpened(PicturesOpened event, Emitter<PicturesState> emit) async {
    await _pictures.restore();
    emit(PicturesState(pictures: _pictures.pictures));
    if (await _chooser.recover(PicturePurpose.stamp) case final file?) await _add(file, emit);
  }

  Future<void> _onUploadPressed(PictureUploadPressed event, Emitter<PicturesState> emit) async {
    try {
      if (await _chooser.choose(PicturePurpose.stamp) case final file?) await _add(file, emit);
    } on UnreadablePicture {
      _tell(emit, PictureUnreadable());
    }
  }

  Future<void> _add(Uint8List file, Emitter<PicturesState> emit) async {
    try {
      final (:id, :isSaved, :isReplacing) = await _pictures.add(file);
      _tell(emit, PictureAdded(id, isSaved: isSaved, isReplacing: isReplacing));
    } on UnreadablePicture {
      _tell(emit, PictureUnreadable());
    }
  }

  Future<void> _onRemoved(PictureRemoved event, Emitter<PicturesState> emit) async {
    final isDeleted = await _pictures.remove(event.id);
    _tell(emit, PictureDropped(isDeleted: isDeleted));
  }

  void _tell(Emitter<PicturesState> emit, PictureNews news) =>
      emit(PicturesState(pictures: _pictures.pictures, news: news));
}
