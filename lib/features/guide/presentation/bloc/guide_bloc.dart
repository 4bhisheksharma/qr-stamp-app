import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/features/guide/domain/entities/guide_step.dart';

part 'guide_event.dart';

/// Which step the guide is at. It lives for as long as the guide is open.
class GuideBloc extends Bloc<GuideEvent, GuideStep> {
  GuideBloc() : super(GuideStep.values.first) {
    on<GuideNextPressed>((_, emit) {
      if (!state.isLast) emit(GuideStep.values[state.index + 1]);
    });
    on<GuideBackPressed>((_, emit) {
      if (!state.isFirst) emit(GuideStep.values[state.index - 1]);
    });
  }
}
