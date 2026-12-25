import 'dart:async';

import 'package:flutter/widgets.dart';

/// Waits until nothing covers the app any more, such as Android's picture chooser.
Future<void> untilAppIsInFront() {
  if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) return Future.value();
  final inFront = Completer<void>();
  late final AppLifecycleListener listener;
  listener = AppLifecycleListener(
    onStateChange: (state) {
      if (state != AppLifecycleState.resumed) return;
      listener.dispose();
      inFront.complete();
    },
  );
  return inFront.future;
}
