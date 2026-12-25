import 'package:flutter/widgets.dart';

/// A [BoxDecoration] that can also have shadows on its inside, which make it look pressed in.
class InsetDecoration extends Decoration {
  const InsetDecoration({
    required this.radius,
    required this.insets,
    this.color,
    this.gradient,
    this.shadows,
  });

  final double radius;
  final Color? color;
  final Gradient? gradient;

  /// Shadows around the outside, painted first to last with the last on top.
  final List<BoxShadow>? shadows;

  /// Shadows cast onto the surface by its own edges.
  final List<BoxShadow> insets;

  BoxDecoration get _surface => BoxDecoration(
    color: color,
    gradient: gradient,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: shadows,
  );

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _InsetPainter(this, onChanged);
}

class _InsetPainter extends BoxPainter {
  _InsetPainter(this._decoration, super.onChanged)
    : _surface = _decoration._surface.createBoxPainter(onChanged);

  final InsetDecoration _decoration;
  final BoxPainter _surface;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    _surface.paint(canvas, offset, configuration);
    final edge = RRect.fromRectAndRadius(
      offset & configuration.size!,
      Radius.circular(_decoration.radius),
    );
    canvas
      ..save()
      ..clipRRect(edge);
    for (final shadow in _decoration.insets) {
      // Everything outside the edge casts the shadow, so what is painted is a thick frame.
      final reach = shadow.blurRadius * 2 + shadow.offset.distance + 1;
      canvas.drawDRRect(
        RRect.fromRectAndRadius(edge.outerRect.inflate(reach), Radius.zero),
        edge.shift(shadow.offset).deflate(shadow.spreadRadius),
        shadow.toPaint(),
      );
    }
    canvas.restore();
  }

  @override
  void dispose() {
    _surface.dispose();
    super.dispose();
  }
}
