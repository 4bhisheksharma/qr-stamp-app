import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';
import 'package:qr_stamp/features/studio/domain/entities/studio_section.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/section_bloc.dart';

void main() {
  blocTest<SectionBloc, StudioSection>(
    'opens the chosen section',
    build: SectionBloc.new,
    act: (bloc) => bloc.add(const SectionOpened(StudioSection.dots)),
    expect: () => [StudioSection.dots],
  );

  test('a section knows whether it has anything to reset', () {
    const settings = StampSettings(zoom: 2);
    expect(StudioSection.picture.isChanged(settings), isTrue);
    expect(StudioSection.dots.isChanged(settings), isFalse);
    expect(StudioSection.print.isChanged(settings), isFalse);
  });
}
