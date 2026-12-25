import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';

typedef ScenePoint = ({double x, double y});

/// A rectangle with rounded corners, in scene units.
class SceneBox {
  const SceneBox(this.x, this.y, this.width, this.height, {this.radius = 0});

  final double x;
  final double y;
  final double width;
  final double height;
  final double radius;
}

/// The typefaces printed on the stamp itself.
enum PrintFont { price, caption }

enum PrintAlign { left, center, right }

/// One step of drawing a stamp. Colours are ARGB numbers.
sealed class DrawOp {
  const DrawOp();
}

/// The person's picture.
final class DrawPicture extends DrawOp {
  const DrawPicture(this.box);

  final SceneBox box;
}

final class DrawFill extends DrawOp {
  const DrawFill(this.box, this.color);

  final SceneBox box;
  final int color;
}

final class DrawOutline extends DrawOp {
  const DrawOutline(this.box, this.color, {required this.lineWidth});

  final SceneBox box;
  final int color;
  final double lineWidth;
}

final class DrawDot extends DrawOp {
  const DrawDot(this.shape, this.center, this.size, this.color);

  final DotShape shape;
  final ScenePoint center;
  final double size;
  final int color;
}

/// Paper grain over everything drawn so far, kept faint inside [code] so it still scans.
final class DrawGrain extends DrawOp {
  const DrawGrain(this.code);

  /// How much of the grain is laid over the code itself. Scanners mistake stronger grain for
  /// detail, most of all in the largest download, so raise this only after testing that size.
  static const codeStrength = 0.2;

  final SceneBox code;
}

/// A small filled drawing, as SVG path data. Overlapping outlines cut holes in it.
final class DrawIcon extends DrawOp {
  const DrawIcon(this.path, this.at, this.scale, this.color);

  final String path;
  final ScenePoint at;
  final double scale;
  final int color;
}

final class DrawText extends DrawOp {
  const DrawText(
    this.text,
    this.at, {
    required this.align,
    required this.font,
    required this.size,
    required this.color,
  });

  final String text;

  /// Where the baseline starts, is centred or ends, depending on [align].
  final ScenePoint at;
  final PrintAlign align;
  final PrintFont font;
  final double size;
  final int color;
}

/// The sheet a stamp is printed on.
class ScenePaper {
  const ScenePaper({
    required this.color,
    required this.radius,
    required this.holes,
    required this.holeRadius,
  });

  final int color;
  final double radius;

  /// Centres of the perforation holes.
  final List<ScenePoint> holes;
  final double holeRadius;
}

/// A complete description of a stamp in abstract units. The screen, the scan check and every
/// export draw this, so they always match.
class StampScene {
  const StampScene({
    required this.width,
    required this.height,
    required this.moduleSize,
    required this.modules,
    required this.paper,
    required this.ops,
  });

  final double width;
  final double height;

  /// Size of one QR module.
  final double moduleSize;

  /// Modules along one side of the code.
  final int modules;
  final ScenePaper paper;
  final List<DrawOp> ops;
}
