part of 'notice_bloc.dart';

sealed class NoticeEvent extends Equatable {
  const NoticeEvent();
}

final class NoticeShown extends NoticeEvent {
  const NoticeShown(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
