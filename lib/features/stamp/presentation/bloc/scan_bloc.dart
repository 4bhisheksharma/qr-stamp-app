import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/features/stamp/domain/entities/scan_score.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/stamp/domain/services/scan_checker.dart';

part 'scan_event.dart';
part 'scan_state.dart';

/// Tests whether the finished stamp can really be scanned, once edits pause.
class ScanBloc extends Bloc<ScanEvent, ScanState> {
  ScanBloc({required this._checker}) : super(const ScanState(ScanStatus.checking)) {
    on<ScanRequested>(_onRequested, transformer: restartable());
  }

  /// Longer than the stamp's own movement, which testing would otherwise hold up.
  static const _settleTime = Duration(milliseconds: 300);

  final ScanChecker _checker;

  Future<void> _onRequested(ScanRequested event, Emitter<ScanState> emit) async {
    switch (event.result) {
      case StampWithoutLink():
        emit(const ScanState(ScanStatus.noLink));
      case StampLinkTooLong():
        emit(const ScanState(ScanStatus.linkTooLong));
      case final StampArtwork artwork:
        emit(const ScanState(ScanStatus.checking));
        await Future<void>.delayed(_settleTime);
        // A newer stamp has taken over.
        if (emit.isDone) return;
        final ScanScore(:readable, :total) = await _checker.check(artwork);
        emit(
          ScanState(
            readable == total
                ? ScanStatus.good
                : readable > 0
                ? ScanStatus.weak
                : ScanStatus.lost,
          ),
        );
    }
  }
}
