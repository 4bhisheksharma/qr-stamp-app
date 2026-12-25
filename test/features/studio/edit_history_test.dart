import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/features/studio/domain/entities/edit_history.dart';

void main() {
  test('merges one drag into one step', () {
    final dragged = const EditHistory(1).record(2, edit: 'zoom').record(3, edit: 'zoom');
    expect(dragged.undo().present, 1);
    expect(dragged.undo().redo().present, 3);

    final twice = dragged.settle().record(4, edit: 'zoom');
    expect(twice.undo().present, 3);
  });

  test('keeps edits of different things apart', () {
    final history = const EditHistory(1).record(2, edit: 'zoom').record(3, edit: 'pan');
    expect(history.undo().present, 2);
  });

  test('has no step for a change that changes nothing', () {
    expect(const EditHistory(1).record(1).canUndo, isFalse);
    final back = const EditHistory(1).record(2, edit: 'zoom').record(1, edit: 'zoom');
    expect(back.settle().canUndo, isFalse);
    expect(back.undo().present, 1);
    expect(back.record(5).undo().canUndo, isFalse);
  });

  test('drops the redo steps after a new change', () {
    final history = const EditHistory(1).record(2).undo().record(3);
    expect(history.canRedo, isFalse);
    expect(history.redo().present, 3);
  });

  test('stays put with nothing to undo or redo', () {
    expect(const EditHistory(1).undo(), const EditHistory(1));
    expect(const EditHistory(1).redo(), const EditHistory(1));
  });

  test('rewrites every step and drops the ones that end up alike', () {
    final history = const EditHistory(1).record(2).record(3).record(4).record(5).undo().undo();
    expect(history.present, 3);

    final rounded = history.rewrite((step) => step ~/ 2);
    expect(rounded.present, 1);
    expect(rounded.undo().present, 0);
    expect(rounded.undo().canUndo, isFalse);
    expect(rounded.redo().present, 2);
    expect(rounded.redo().canRedo, isFalse);
  });

  test('keeps the latest 80 steps', () {
    var history = const EditHistory(0);
    for (var value = 1; value <= 100; value++) {
      history = history.record(value);
    }
    var steps = 0;
    for (; history.canUndo; steps++) {
      history = history.undo();
    }
    expect((steps, history.present), (80, 20));
  });
}
