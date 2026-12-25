import 'dart:ui';

import 'package:path_parsing/path_parsing.dart';

/// Turns the `d` attribute of an SVG path into a path that can be painted.
Path parseSvgPath(String data) {
  final path = Path();
  writeSvgPathDataToPath(data, _PathWriter(path));
  return path;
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
