import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/features/studio/domain/entities/studio_section.dart';

part 'section_event.dart';

/// Which group of controls shows on screens that only have room for one.
class SectionBloc extends Bloc<SectionEvent, StudioSection> {
  SectionBloc() : super(StudioSection.link) {
    on<SectionOpened>((event, emit) => emit(event.section));
  }
}
