part of 'notice_bloc.dart';

final class NoticeState extends Equatable {
  const NoticeState({this.message, this.count = 0});

  /// Null when there is nothing to say.
  final String? message;

  /// Goes up with every notice, so repeating a message shows it anew.
  final int count;

  @override
  List<Object?> get props => [message, count];
}
