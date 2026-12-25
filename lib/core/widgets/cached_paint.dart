import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// Like [CustomPaint], but it keeps the drawing as an image until the painter asks for a new one.
///
/// Flutter draws everything on the screen again for every frame, also when only a small light
/// blinks. That is too slow for a drawing with thousands of shapes, or with a large blur.
class CachedPaint extends LeafRenderObjectWidget {
  const CachedPaint({
    required this.painter,
    this.margin = 0,
    this.maxPixelRatio = double.infinity,
    super.key,
  });

  final CustomPainter painter;

  /// How far the drawing may reach past its edges, such as for a shadow.
  final double margin;

  /// Limits the pixels per logical pixel, for soft drawings that do not need them all.
  final double maxPixelRatio;

  double _pixelRatio(BuildContext context) =>
      MediaQuery.devicePixelRatioOf(context).clamp(1, maxPixelRatio).toDouble();

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCachedPaint(painter, margin, _pixelRatio(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderCachedPaint).update(painter, margin, _pixelRatio(context));
}

class _RenderCachedPaint extends RenderBox {
  _RenderCachedPaint(this._painter, this._margin, this._pixelRatio);

  CustomPainter _painter;
  double _margin;
  double _pixelRatio;
  ui.Image? _drawing;

  void update(CustomPainter painter, double margin, double pixelRatio) {
    final isSame =
        margin == _margin &&
        pixelRatio == _pixelRatio &&
        painter.runtimeType == _painter.runtimeType &&
        !painter.shouldRepaint(_painter);
    _painter = painter;
    _margin = margin;
    _pixelRatio = pixelRatio;
    if (!isSame) _drawAgain();
  }

  void _drawAgain() {
    _forget();
    markNeedsPaint();
  }

  void _forget() {
    _drawing?.dispose();
    _drawing = null;
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performResize() {
    final before = hasSize ? size : null;
    super.performResize();
    if (size != before) _forget();
  }

  @override
  bool get isRepaintBoundary => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.isEmpty) return;
    final drawing = _drawing ??= _draw();
    context.canvas.drawImageRect(
      drawing,
      Offset.zero & Size(drawing.width.toDouble(), drawing.height.toDouble()),
      // The image is made of whole pixels, so it can be slightly larger than the drawing.
      (offset - Offset(_margin, _margin)) &
          Size(drawing.width / _pixelRatio, drawing.height / _pixelRatio),
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  ui.Image _draw() {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..scale(_pixelRatio)
      ..translate(_margin, _margin);
    _painter.paint(canvas, size);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(
      ((size.width + _margin * 2) * _pixelRatio).ceil(),
      ((size.height + _margin * 2) * _pixelRatio).ceil(),
    );
    picture.dispose();
    return image;
  }

  @override
  void dispose() {
    _forget();
    super.dispose();
  }
}
