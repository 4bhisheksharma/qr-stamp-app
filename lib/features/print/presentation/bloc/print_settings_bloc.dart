import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/features/print/domain/entities/print_settings.dart';

part 'print_settings_event.dart';

/// Remembers what the printer should make.
class PrintSettingsBloc extends Bloc<PrintSettingsEvent, PrintSettings> {
  PrintSettingsBloc() : super(const PrintSettings()) {
    on<PrintSettingsChanged>((event, emit) => emit(event.settings));
  }
}
