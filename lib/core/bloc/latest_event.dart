import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stream_transform/stream_transform.dart';

/// Handles one event at a time. Of the events that arrive meanwhile, only the newest is kept.
///
/// This suits a slider: unlike `restartable`, work that has begun is always finished, so the
/// screen keeps up during a drag even when each step takes longer than the gap between events.
EventTransformer<E> latestEvent<E>() =>
    (events, handle) => events.asyncMapSample((event) async {
      await handle(event).drain<void>();
      return event;
    });
