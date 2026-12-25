import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Lets sliders inside it be dragged from the very edge of the screen. Otherwise Android takes such
/// a swipe as "back" and closes the app. Android allows this for 200 logical pixels of height at
/// most, counted from the bottom.
class EdgeDragArea extends SingleChildRenderObjectWidget {
  const EdgeDragArea({required Widget super.child, super.key});

  /// MainActivity.kt has the other end. Where that is missing, as in tests, nothing happens.
  static const channel = OptionalMethodChannel('qr_stamp/edge_gestures');

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderEdgeDragArea(MediaQuery.devicePixelRatioOf(context));

  @override
  void updateRenderObject(BuildContext context, covariant RenderObject renderObject) =>
      (renderObject as _RenderEdgeDragArea).pixelRatio = MediaQuery.devicePixelRatioOf(context);
}

class _RenderEdgeDragArea extends RenderProxyBox {
  _RenderEdgeDragArea(this._pixelRatio);

  double _pixelRatio;
  set pixelRatio(double value) {
    if (value == _pixelRatio) return;
    _pixelRatio = value;
    markNeedsPaint();
  }

  /// Left, top, right and bottom, in physical pixels.
  List<int> _reserved = const [];

  void _reserve(List<int> area) {
    if (defaultTargetPlatform != TargetPlatform.android || listEquals(area, _reserved)) return;
    _reserved = area;
    unawaited(EdgeDragArea.channel.invokeMethod<void>('reserve', area));
  }

  /// Painting is the one step that always follows a move or a change of size.
  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final Rect(:left, :top, :right, :bottom) = localToGlobal(Offset.zero) & size;
    _reserve([
      for (final side in [left, top, right, bottom]) (side * _pixelRatio).round(),
    ]);
  }

  @override
  void detach() {
    _reserve(const []);
    super.detach();
  }
}
