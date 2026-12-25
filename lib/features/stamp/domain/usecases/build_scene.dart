import 'package:qr_stamp/features/stamp/domain/entities/qr_matrix.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_layout.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_scene.dart';
import 'package:qr_stamp/features/stamp/domain/services/text_measurer.dart';
import 'package:qr_stamp/features/stamp/domain/usecases/dot_scale.dart';
import 'package:qr_stamp/features/stamp/domain/usecases/watermark.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';

/// Turns a design into a list of drawing steps.
class BuildScene {
  const BuildScene(this._measurer);

  static const _structuralScale = 0.94;

  /// Height the caption gives up, so that it never touches the watermark below it.
  static const double _watermarkRoom = 22;

  final TextMeasurer _measurer;

  /// [brightness] holds the picture's brightness under each module.
  StampScene call(QrMatrix matrix, List<double> brightness, StampSettings settings) {
    final spec = FrameSpec.of(settings.frame);
    final caption = settings.caption.trim();
    final price = settings.price.trim();
    final layout = StampLayout(
      spec,
      modules: matrix.size,
      footer: caption.isNotEmpty || price.isNotEmpty
          ? StampFooter.text
          : settings.watermark
          ? StampFooter.mark
          : StampFooter.none,
    );

    return StampScene(
      width: StampLayout.width,
      height: layout.height,
      moduleSize: layout.module,
      modules: matrix.size,
      paper: ScenePaper(
        color: settings.paper.argb,
        radius: spec.paperRadius,
        holes: spec.perforated ? layout.perforate(settings.perforation) : const [],
        holeRadius: settings.perforation,
      ),
      ops: [
        if (spec.border case (:final inset, :final lineWidth, :final radius))
          DrawOutline(
            SceneBox(
              inset,
              inset,
              StampLayout.width - inset * 2,
              layout.height - inset * 2,
              radius: radius,
            ),
            settings.ink.argb,
            lineWidth: lineWidth,
          ),
        DrawPicture(layout.code),
        ..._dots(matrix, brightness, settings, layout),
        ..._markers(matrix, settings, layout),
        if (spec.hasFooter) ...[
          ..._footer(caption, price, settings, layout, edge: spec.edge),
          if (settings.watermark)
            ...watermarkOps(
              paperHeight: layout.height,
              inset: spec.markInset,
              color: settings.ink.argb,
            ),
        ],
        DrawGrain(layout.code),
      ],
    );
  }

  Iterable<DrawOp> _dots(
    QrMatrix matrix,
    List<double> brightness,
    StampSettings settings,
    StampLayout layout,
  ) sync* {
    final StampLayout(:code, :module) = layout;
    final structuralShape = settings.shape == DotShape.square ? DotShape.square : DotShape.circle;
    for (var row = 0; row < matrix.size; row++) {
      for (var col = 0; col < matrix.size; col++) {
        final role = matrix.roleAt(row, col);
        if (role == ModuleRole.marker) continue;

        final structural = role == ModuleRole.structural;
        final dark = matrix.isDark(row, col);
        final u = (col + 0.5) / matrix.size;
        final v = (row + 0.5) / matrix.size;
        final scale = structural
            ? _structuralScale
            : dotScale(
                settings,
                dark: dark,
                brightness: brightness[row * matrix.size + col],
                u: u,
                v: v,
              );
        yield DrawDot(
          structural ? structuralShape : settings.shape,
          (x: code.x + u * code.width, y: code.y + v * code.height),
          scale * module,
          dark ? settings.ink.argb : settings.paper.argb,
        );
      }
    }
  }

  /// Finder and alignment markers, drawn as nested rounded squares.
  Iterable<DrawOp> _markers(QrMatrix matrix, StampSettings settings, StampLayout layout) sync* {
    final StampLayout(:code, :module) = layout;
    final ink = settings.ink.argb;
    final paper = settings.paper.argb;
    DrawOp square(int row, int col, int span, double radius, int color) => DrawFill(
      SceneBox(
        code.x + col * module,
        code.y + row * module,
        span * module,
        span * module,
        radius: radius * module,
      ),
      color,
    );

    for (final (:row, :col) in matrix.finders) {
      yield square(row - 1, col - 1, 9, 1.6, paper);
      yield square(row, col, 7, 1.8, ink);
      yield square(row + 1, col + 1, 5, 1.1, paper);
      yield square(row + 2, col + 2, 3, 0.8, ink);
    }
    for (final (:row, :col) in matrix.alignments) {
      yield square(row - 2, col - 2, 5, 1.2, ink);
      yield square(row - 1, col - 1, 3, 0.7, paper);
      yield square(row, col, 1, 0.3, ink);
    }
  }

  Iterable<DrawOp> _footer(
    String caption,
    String price,
    StampSettings settings,
    StampLayout layout, {
    required double edge,
  }) sync* {
    final StampLayout(:code, :module, :height) = layout;
    final top = code.y + code.height + module * StampLayout.quietModules;
    final bottom = height - edge - (settings.watermark ? _watermarkRoom : 0);
    // Capital letters are roughly 0.7 of the font size tall.
    double baseline(double size) => (top + bottom) / 2 + size * 0.35;
    final left = code.x;
    final right = code.x + code.width;

    var priceWidth = 0.0;
    if (price.isNotEmpty) {
      final size = _fit(price, PrintFont.price, 58, 210);
      priceWidth = _measurer.widthOf(price, PrintFont.price, size) + 24;
      yield DrawText(
        price,
        (x: right, y: baseline(size)),
        align: PrintAlign.right,
        font: PrintFont.price,
        size: size,
        color: settings.ink.argb,
      );
    }
    if (caption.isNotEmpty) {
      final alone = price.isEmpty;
      final size = _fit(caption, PrintFont.caption, alone ? 31 : 27, right - left - priceWidth);
      yield DrawText(
        caption,
        // On its own, the caption sits in the middle.
        (x: alone ? (left + right) / 2 : left, y: baseline(size)),
        align: alone ? PrintAlign.center : PrintAlign.left,
        font: PrintFont.caption,
        size: size,
        color: settings.ink.argb,
      );
    }
  }

  /// The font size that keeps the text within [maxWidth], and no larger than [size].
  double _fit(String text, PrintFont font, double size, double maxWidth) {
    final width = _measurer.widthOf(text, font, size);
    return width > maxWidth ? size * maxWidth / width : size;
  }
}
