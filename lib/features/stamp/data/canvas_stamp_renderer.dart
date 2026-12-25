import 'dart:ui';

import 'package:path_parsing/path_parsing.dart';
import 'package:qr_stamp/core/paper/paper_texture.dart';
import 'package:qr_stamp/features/stamp/data/picture_painting.dart';
import 'package:qr_stamp/features/stamp/data/print_text.dart';
import 'package:qr_stamp/features/stamp/domain/entities/dot_outline.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_scene.dart';
import 'package:qr_stamp/features/stamp/domain/services/stamp_renderer.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';

class CanvasStampRenderer implements StampRenderer {
  const CanvasStampRenderer(this._texture);

  /// How much of the grain is laid over the code itself. Scanners mistake stronger grain for
  /// detail, most of all in the largest download, so raise this only after testing that size.
  static const _codeGrain = 0.2;

  final PaperTexture _texture;

  @override
  Future<void> load() => _texture.load();

  @override
  Future<Image> toImage(StampArtwork artwork, {required double scale, Color? backdrop}) {
    final StampScene(:width, :height) = artwork.scene;
    final pixelWidth = (width * scale).round();
    final pixelHeight = (height * scale).round();
    return drawImage(pixelWidth, pixelHeight, (canvas) {
      if (backdrop != null) canvas.drawColor(backdrop, BlendMode.src);
      canvas.scale(pixelWidth / width, pixelHeight / height);
      paint(canvas, artwork);
    });
  }

  @override
  void paint(Canvas canvas, StampArtwork artwork) {
    final scene = artwork.scene;
    final bounds = Offset.zero & Size(scene.width, scene.height);
    // The stamp gets its own layer, so its holes show whatever is behind it.
    canvas.saveLayer(bounds, Paint());
    _paintPaper(canvas, bounds, scene.paper);
    final dots = <int, Path>{};
    for (final op in scene.ops) {
      if (op is DrawDot) {
        _addDot(dots[op.color] ??= Path(), op);
        continue;
      }
      _paintDots(canvas, dots);
      _paintOp(canvas, op, artwork, bounds);
    }
    _paintDots(canvas, dots);
    canvas.restore();
  }

  /// Paints the dots gathered so far, one colour at a time. A code has thousands, and painting each
  /// on its own makes the preview trail behind a slider.
  void _paintDots(Canvas canvas, Map<int, Path> dots) {
    dots
      ..forEach((color, path) => canvas.drawPath(path, _fill(color)))
      ..clear();
  }

  void _paintPaper(Canvas canvas, Rect bounds, ScenePaper paper) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(bounds, Radius.circular(paper.radius)),
      _fill(paper.color),
    );
    final punch = Paint()..blendMode = BlendMode.dstOut;
    for (final hole in paper.holes) {
      canvas.drawCircle(_offset(hole), paper.holeRadius, punch);
    }
  }

  void _paintOp(Canvas canvas, DrawOp op, StampArtwork artwork, Rect bounds) {
    switch (op) {
      case DrawPicture(:final box):
        canvas
          ..save()
          ..clipRRect(_rounded(box));
        paintPicture(canvas, artwork.picture, artwork.look, _rounded(box).outerRect);
        canvas.restore();
      case DrawFill(:final box, :final color):
        canvas.drawRRect(_rounded(box), _fill(color));
      case DrawOutline(:final box, :final color, :final lineWidth):
        canvas.drawRRect(
          _rounded(box),
          _fill(color)
            ..style = PaintingStyle.stroke
            ..strokeWidth = lineWidth,
        );
      case DrawDot():
        break; // Gathered and painted together, in [paint].
      case DrawGrain(:final code):
        _paintGrain(canvas, bounds, _rounded(code));
      case DrawIcon(:final path, :final at, :final scale, :final color):
        canvas
          ..save()
          ..translate(at.x, at.y)
          ..scale(scale)
          ..drawPath(_parse(path)..fillType = PathFillType.evenOdd, _fill(color))
          ..restore();
      case DrawText():
        _paintText(canvas, op);
    }
  }

  /// Only touches what is already painted, so the holes and rounded corners stay clear.
  void _paintGrain(Canvas canvas, Rect bounds, RRect code) {
    final around = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(bounds)
      ..addRRect(code);
    canvas
      ..drawPath(around, _texture.paint(blendMode: BlendMode.srcATop))
      ..drawRRect(code, _texture.paint(strength: _codeGrain, blendMode: BlendMode.srcATop));
  }

  void _addDot(Path path, DrawDot dot) {
    final outline = DotOutline(dot.shape, dot.size);
    final reach = outline.reach;
    final center = _offset(dot.center);
    final Offset(dx: x, dy: y) = center;
    final box = Rect.fromCircle(center: center, radius: reach);
    switch (dot.shape) {
      case DotShape.circle:
        path.addOval(box);
      case DotShape.square:
        path.addRRect(RRect.fromRectAndRadius(box, Radius.circular(outline.cornerRadius)));
      case DotShape.diamond:
        path.addPolygon([box.topCenter, box.centerRight, box.bottomCenter, box.centerLeft], true);
      case DotShape.spark:
        final waist = outline.waist;
        path
          ..moveTo(x, y - reach)
          ..quadraticBezierTo(x + waist, y - waist, x + reach, y)
          ..quadraticBezierTo(x + waist, y + waist, x, y + reach)
          ..quadraticBezierTo(x - waist, y + waist, x - reach, y)
          ..quadraticBezierTo(x - waist, y - waist, x, y - reach)
          ..close();
    }
  }

  void _paintText(Canvas canvas, DrawText op) {
    final line = layOutPrintText(op.text, op.font, op.size, color: Color(op.color));
    final before = switch (op.align) {
      PrintAlign.left => 0.0,
      PrintAlign.center => line.width / 2,
      PrintAlign.right => line.width,
    };
    final baseline = line.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    line
      ..paint(canvas, Offset(op.at.x - before, op.at.y - baseline))
      ..dispose();
  }

  static Offset _offset(ScenePoint point) => Offset(point.x, point.y);

  static RRect _rounded(SceneBox box) => RRect.fromRectAndRadius(
    Rect.fromLTWH(box.x, box.y, box.width, box.height),
    Radius.circular(box.radius),
  );

  static Paint _fill(int color) => Paint()..color = Color(color);

  static Path _parse(String svgPath) {
    final path = Path();
    writeSvgPathDataToPath(svgPath, _PathWriter(path));
    return path;
  }
}

class _PathWriter extends PathProxy {
  _PathWriter(this._path);

  final Path _path;

  @override
  void moveTo(double x, double y) => _path.moveTo(x, y);

  @override
  void lineTo(double x, double y) => _path.lineTo(x, y);

  @override
  void cubicTo(double x1, double y1, double x2, double y2, double x3, double y3) =>
      _path.cubicTo(x1, y1, x2, y2, x3, y3);

  @override
  void close() => _path.close();
}
