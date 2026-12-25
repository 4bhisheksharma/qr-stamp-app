import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/features/notice/presentation/bloc/notice_bloc.dart';

void main() {
  blocTest(
    'a new notice takes the place of the last and then goes away',
    build: NoticeBloc.new,
    act: (bloc) async {
      bloc.add(const NoticeShown('One'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      bloc.add(const NoticeShown('One'));
    },
    wait: NoticeBloc.visibleFor + const Duration(milliseconds: 100),
    expect: () => const [
      NoticeState(message: 'One', count: 1),
      NoticeState(message: 'One', count: 2),
      NoticeState(count: 2),
    ],
  );
}
