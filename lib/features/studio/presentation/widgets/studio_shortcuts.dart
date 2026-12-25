import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/features/studio/presentation/bloc/studio_bloc.dart';

/// Undo and redo from a keyboard. Text fields handle these keys first, with an undo of their own.
class StudioShortcuts extends StatelessWidget {
  const StudioShortcuts({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final studio = context.read<StudioBloc>();
    void undo() => studio.add(const StudioUndone());
    void redo() => studio.add(const StudioRedone());
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true): undo,
        const SingleActivator(LogicalKeyboardKey.keyZ, meta: true): undo,
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true, shift: true): redo,
        const SingleActivator(LogicalKeyboardKey.keyZ, meta: true, shift: true): redo,
        const SingleActivator(LogicalKeyboardKey.keyY, control: true): redo,
        const SingleActivator(LogicalKeyboardKey.keyY, meta: true): redo,
      },
      // Focus returns here when a text field is left, so the shortcuts keep working.
      child: FocusScope(autofocus: true, child: child),
    );
  }
}
