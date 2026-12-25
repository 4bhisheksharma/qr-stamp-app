import 'dart:async';
import 'dart:typed_data';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/pictures/picture_chooser.dart';
import 'package:qr_stamp/features/read_qr/domain/services/qr_picture_reader.dart';

part 'read_qr_event.dart';
part 'read_qr_state.dart';

/// Copies the text out of someone's picture of a QR code.
class ReadQrBloc extends Bloc<ReadQrEvent, ReadQrState> {
  ReadQrBloc({required this._chooser, required this._reader}) : super(const ReadQrIdle()) {
    on<ReadQrOpened>((event, emit) => _read(emit, () => _chooser.recover(PicturePurpose.readQr)));
    on<ReadQrPressed>(
      (event, emit) => _read(emit, () => _chooser.choose(PicturePurpose.readQr)),
      transformer: droppable(),
    );
  }

  /// Most codes are found before this, so only a real wait is mentioned.
  static const _slow = Duration(milliseconds: 400);

  final PictureChooser _chooser;
  final QrPictureReader _reader;

  Future<void> _read(Emitter<ReadQrState> emit, Future<Uint8List?> Function() getFile) async {
    Timer? slow;
    try {
      final file = await getFile();
      if (file == null) return;
      emit(const ReadQrIdle());
      slow = Timer(_slow, () => emit(const ReadQrSearching()));
      final text = await _reader.read(file);
      slow.cancel();
      emit(text == null ? const ReadQrMissing() : ReadQrFound(text));
    } on UnreadablePicture {
      emit(const ReadQrIdle());
      emit(const ReadQrUnreadable());
    } finally {
      slow?.cancel();
    }
  }
}
