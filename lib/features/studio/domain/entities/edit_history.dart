import 'package:equatable/equatable.dart';

/// A value with undo and redo. Every step differs from the one before it, so pressing undo always
/// changes something.
class EditHistory<T extends Object> extends Equatable {
  const EditHistory(this.present) : _past = const [], _future = const [], _openEdit = null;

  const EditHistory._(this._past, this.present, this._future, this._openEdit);

  static const _maxSteps = 80;

  final T present;
  final List<T> _past;
  final List<T> _future;

  /// What is being dragged or typed in, so that one drag becomes one undo step.
  final Object? _openEdit;

  bool get canUndo => _past.isNotEmpty;
  bool get canRedo => _future.isNotEmpty;

  /// Records a new value. Changes with the same [edit] merge into one step until [settle].
  EditHistory<T> record(T next, {Object? edit}) {
    if (next == present) return this;
    if (edit != null && edit == _openEdit) return EditHistory._(_past, next, _future, edit);
    final from = settle();
    final past = [...from._past, from.present];
    return EditHistory._(
      past.length > _maxSteps ? past.sublist(past.length - _maxSteps) : past,
      next,
      const [],
      edit,
    );
  }

  /// Ends the current edit. One that finished where it began leaves no undo step behind.
  EditHistory<T> settle() {
    if (_openEdit == null) return this;
    final unchanged = _past.isNotEmpty && _past.last == present;
    return EditHistory._(unchanged ? _dropLast(_past) : _past, present, _future, null);
  }

  EditHistory<T> undo() {
    final from = settle();
    if (!from.canUndo) return from;
    return EditHistory._(_dropLast(from._past), from._past.last, [
      from.present,
      ...from._future,
    ], null);
  }

  EditHistory<T> redo() {
    final from = settle();
    if (!from.canRedo) return from;
    return EditHistory._(
      [...from._past, from.present],
      from._future.first,
      from._future.sublist(1),
      null,
    );
  }

  /// Changes every step, for when something they refer to no longer exists. Steps that end up the
  /// same as their neighbour are dropped.
  EditHistory<T> rewrite(T Function(T step) change) {
    final from = settle();
    final past = [...from._past.map(change)];
    final present = change(from.present);
    final future = [...from._future.map(change)];
    return EditHistory._(
      [
        for (final (index, step) in past.indexed)
          if (step != (index + 1 < past.length ? past[index + 1] : present)) step,
      ],
      present,
      [
        for (final (index, step) in future.indexed)
          if (step != (index > 0 ? future[index - 1] : present)) step,
      ],
      null,
    );
  }

  static List<T> _dropLast<T>(List<T> items) => items.sublist(0, items.length - 1);

  @override
  List<Object?> get props => [present, _past, _future, _openEdit];
}
