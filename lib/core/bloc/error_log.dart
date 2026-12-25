import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Prints what went wrong inside a bloc. The app itself only shows a short, friendly message.
class ErrorLog extends BlocObserver {
  const ErrorLog();

  @override
  void onError(BlocBase<Object?> bloc, Object error, StackTrace stackTrace) {
    debugPrint('${bloc.runtimeType} failed: $error\n$stackTrace');
    super.onError(bloc, error, stackTrace);
  }
}
