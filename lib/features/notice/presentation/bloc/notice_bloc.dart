import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'notice_event.dart';
part 'notice_state.dart';

/// Short confirmations and problems, shown briefly. A new one takes the place of the last.
class NoticeBloc extends Bloc<NoticeEvent, NoticeState> {
  NoticeBloc() : super(const NoticeState()) {
    on<NoticeShown>((event, emit) async {
      emit(NoticeState(message: event.message, count: state.count + 1));
      await Future<void>.delayed(visibleFor);
      emit(NoticeState(count: state.count));
    }, transformer: restartable());
  }

  static const visibleFor = Duration(milliseconds: 3200);
}
