import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:qr_stamp/core/theme/app_colors.dart';
import 'package:qr_stamp/core/widgets/pressable.dart';

/// Keeps track of whether a press repeats the one before it. The two halves of a double tap count
/// as one edit.
class _LastPress {
  static const _maxTime = Duration(milliseconds: 500);
  static const double _maxDistance = 24;

  Duration? _time;
  Offset _place = Offset.zero;

  bool repeats(PointerDownEvent press) {
    final last = _time;
    final isAgain =
        last != null &&
        press.timeStamp - last <= _maxTime &&
        (press.localPosition - _place).distance <= _maxDistance;
    _time = press.timeStamp;
    _place = press.localPosition;
    return isAgain;
  }
}

/// The moving part of a mixing-desk slider: a slot with scale marks and a ribbed cap. It fills the
/// space it is given, with the slot along the bottom.
class Fader extends StatefulWidget {
  const Fader({
    required this.position,
    required this.trackHeight,
    required this.onEditStart,
    required this.onMoved,
    required this.onStepped,
    required this.onReset,
    super.key,
  });

  /// Where the cap is, from 0 to 1.
  final double position;

  /// Height of the part that reacts to taps. All of it reacts to sideways drags.
  final double trackHeight;

  /// A new press or key stroke begins, which is a new undo step.
  final VoidCallback onEditStart;
  final ValueChanged<double> onMoved;

  /// Moved by the keyboard: this many of the smallest steps.
  final ValueChanged<int> onStepped;

  /// Tapped twice.
  final VoidCallback onReset;

  @override
  State<Fader> createState() => _FaderState();
}

class _FaderState extends State<Fader> {
  final _lastPress = _LastPress();
  var _isDoubleTap = false;
  var _isDragged = false;
  var _isHovered = false;
  var _isFocused = false;

  /// From the middle of the cap to the finger that took hold of it.
  var _grip = 0.0;

  double get _length => context.size!.width - _FaderPainter.capWidth;
  double get _capCenter => _FaderPainter.capWidth / 2 + _length * widget.position;

  void _moveTo(double x) =>
      widget.onMoved(((x - _FaderPainter.capWidth / 2) / _length).clamp(0, 1).toDouble());

  void _onDown(PointerDownEvent press) {
    _isDoubleTap = _lastPress.repeats(press);
    if (!_isDoubleTap) widget.onEditStart();
    final distance = press.localPosition.dx - _capCenter;
    // Taking hold of the cap does not move it. Anywhere else, it jumps to the finger.
    _grip = distance.abs() <= _FaderPainter.capHeight ? distance : 0;
  }

  void _onTap(TapUpDetails tap) {
    if (tap.localPosition.dy < context.size!.height - widget.trackHeight) return;
    if (_isDoubleTap) {
      widget.onReset();
    } else {
      _moveTo(tap.localPosition.dx);
    }
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final move = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight || LogicalKeyboardKey.arrowUp => () => widget.onStepped(1),
      LogicalKeyboardKey.arrowLeft || LogicalKeyboardKey.arrowDown => () => widget.onStepped(-1),
      LogicalKeyboardKey.pageUp => () => widget.onStepped(10),
      LogicalKeyboardKey.pageDown => () => widget.onStepped(-10),
      LogicalKeyboardKey.home => () => widget.onMoved(0),
      LogicalKeyboardKey.end => () => widget.onMoved(1),
      _ => null,
    };
    if (move == null) return KeyEventResult.ignored;
    if (event is KeyDownEvent) widget.onEditStart();
    move();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      onKeyEvent: _onKey,
      child: FocusableActionDetector(
        mouseCursor: _isDragged ? SystemMouseCursors.grabbing : SystemMouseCursors.grab,
        onShowHoverHighlight: (isHovered) => setState(() => _isHovered = isHovered),
        onShowFocusHighlight: (isFocused) => setState(() => _isFocused = isFocused),
        child: Listener(
          onPointerDown: _onDown,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            dragStartBehavior: DragStartBehavior.down,
            onTapUp: _onTap,
            onHorizontalDragStart: (_) => setState(() => _isDragged = true),
            onHorizontalDragUpdate: (drag) => _moveTo(drag.localPosition.dx - _grip),
            onHorizontalDragEnd: (_) => setState(() => _isDragged = false),
            onHorizontalDragCancel: () => setState(() => _isDragged = false),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ControlOutline(
                color: _isFocused ? AppColors.focus : null,
                radius: 4,
                child: SizedBox(
                  height: widget.trackHeight,
                  width: double.infinity,
                  child: TweenAnimationBuilder(
                    tween: Tween(end: _isDragged ? 1.16 : (_isHovered ? 1.08 : 1.0)),
                    duration: const Duration(milliseconds: 120),
                    curve: Curves.easeOut,
                    builder: (context, capScale, _) =>
                        CustomPaint(painter: _FaderPainter(widget.position, capScale)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FaderPainter extends CustomPainter {
  const _FaderPainter(this.position, this.capScale);

  static const double capWidth = 13;
  static const double capHeight = 22;
  static const double _slotHeight = 6;
  static const double _markHeight = 16;
  static const _marks = 10;

  final double position;
  final double capScale;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.height / 2;
    final cap = lerpDouble(capWidth / 2, size.width - capWidth / 2, position)!;

    final marks = Paint()..color = AppColors.faderMark;
    final spacing = (size.width - _slotHeight * 2) / _marks;
    for (var i = 0; i < _marks; i++) {
      canvas.drawRect(
        Rect.fromLTWH(_slotHeight + i * spacing, middle - _markHeight / 2, 1, _markHeight),
        marks,
      );
    }
    canvas
      ..drawRect(
        Rect.fromLTWH(0, middle - _slotHeight / 2, size.width, _slotHeight),
        Paint()..color = AppColors.soot,
      )
      // The lit part ends under the middle of the cap.
      ..drawRect(Rect.fromLTWH(0, middle - 1, cap, 2), Paint()..color = AppColors.tomato)
      ..save()
      ..translate(cap, middle)
      ..scale(capScale);
    _paintCap(canvas);
    canvas.restore();
  }

  void _paintCap(Canvas canvas) {
    final box = Rect.fromCenter(center: Offset.zero, width: capWidth, height: capHeight);
    final shape = RRect.fromRectAndRadius(box, const Radius.circular(3));
    canvas
      ..drawRRect(
        shape.shift(const Offset(0, 2)),
        const BoxShadow(color: Color(0x66000000), blurRadius: 2.6).toPaint(),
      )
      ..drawRRect(shape.inflate(1), Paint()..color = AppColors.soot)
      ..save()
      ..clipRRect(shape)
      ..drawRect(box, Paint()..color = AppColors.faderRib);
    final light = Paint()..color = AppColors.keyTop;
    for (var x = box.left; x < box.right; x += 3) {
      canvas.drawRect(Rect.fromLTWH(x, box.top, 1, capHeight), light);
    }
    canvas
      ..drawRect(
        Rect.fromLTWH(box.left + 5, box.top, 3, capHeight),
        Paint()..color = AppColors.tomato,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_FaderPainter old) => old.position != position || old.capScale != capScale;
}
