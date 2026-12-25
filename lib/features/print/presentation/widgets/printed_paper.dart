import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_stamp/core/graphics/draw_image.dart';
import 'package:qr_stamp/core/widgets/cached_paint.dart';
import 'package:qr_stamp/features/print/domain/entities/print_settings.dart';
import 'package:qr_stamp/features/print/domain/entities/sheet_layout.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/stamp/domain/services/stamp_renderer.dart';

/// What comes out of the printer, as large as fits: the stamp itself, or a whole sheet of them.
class PrintedPaper extends StatefulWidget {
  const PrintedPaper({required this.artwork, this.sheet, this.hasShadow = false, super.key});

  final StampArtwork artwork;

  /// Null for the stamp itself.
  final SheetSettings? sheet;
  final bool hasShadow;

  @override
  State<PrintedPaper> createState() => _PrintedPaperState();
}

class _PrintedPaperState extends State<PrintedPaper> {
  /// Pixels per scene unit of a stamp.
  static const _stampScale = 0.6;

  /// Height of a sheet, in pixels.
  static const _sheetHeight = 720;

  ui.Image? _image;

  @override
  void initState() {
    super.initState();
    _draw();
  }

  @override
  void didUpdateWidget(PrintedPaper old) {
    super.didUpdateWidget(old);
    if (widget.artwork != old.artwork || widget.sheet != old.sheet) _draw();
  }

  /// Drawn once as an image, because a sheet has far too many dots to draw for every frame.
  Future<void> _draw() async {
    final paper = widget;
    final renderer = context.read<StampRenderer>();
    final image = switch (paper.sheet) {
      null => await renderer.toImage(paper.artwork, scale: _stampScale),
      final sheet => await _drawSheet(renderer, paper.artwork, sheet),
    };
    // It may have changed again meanwhile.
    if (!mounted || widget.artwork != paper.artwork || widget.sheet != paper.sheet) {
      return image.dispose();
    }
    setState(() {
      _image?.dispose();
      _image = image;
    });
  }

  static Future<ui.Image> _drawSheet(
    StampRenderer renderer,
    StampArtwork artwork,
    SheetSettings settings,
  ) async {
    final SheetLayout(:page, :piece, :positions, :cutMarks) = SheetLayout.of(
      settings,
      artwork.scene,
    );
    final scale = _sheetHeight / page.height;
    final stamp = await renderer.toImage(artwork, scale: piece.width * scale / artwork.scene.width);
    final sheet = await drawImage((page.width * scale).round(), _sheetHeight, (canvas) {
      canvas
        ..drawColor(const Color(0xFFFFFFFF), BlendMode.src)
        ..scale(scale);
      final whole = Offset.zero & Size(stamp.width.toDouble(), stamp.height.toDouble());
      for (final (:x, :y) in positions) {
        canvas.drawImageRect(
          stamp,
          whole,
          Rect.fromLTWH(x, y, piece.width, piece.height),
          Paint()..filterQuality = FilterQuality.medium,
        );
      }
      final pen = Paint()
        ..color = const Color(0xFF777777)
        ..strokeWidth = 0.4;
      for (final (:from, :to) in cutMarks) {
        canvas.drawLine(Offset(from.x, from.y), Offset(to.x, to.y), pen);
      }
    });
    stamp.dispose();
    return sheet;
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PageSpan size = switch (widget.sheet) {
      null => (width: widget.artwork.scene.width, height: widget.artwork.scene.height),
      final sheet => SheetLayout.of(sheet, widget.artwork.scene).page,
    };
    return AspectRatio(
      aspectRatio: size.width / size.height,
      child: CachedPaint(
        painter: _PaperPainter(_image, hasShadow: widget.hasShadow),
        margin: widget.hasShadow ? _PaperPainter.shadowReach : 0,
      ),
    );
  }
}

class _PaperPainter extends CustomPainter {
  const _PaperPainter(this.image, {required this.hasShadow});

  /// How far the shadow shows past the paper.
  static const double shadowReach = 9;

  final ui.Image? image;
  final bool hasShadow;

  @override
  void paint(Canvas canvas, Size size) {
    final image = this.image;
    if (image == null) return;
    final whole = Offset.zero & Size(image.width.toDouble(), image.height.toDouble());
    final place = Offset.zero & size;
    if (hasShadow) {
      // Made from the paper itself, so it has the same holes along its edge.
      final shadow = Paint()
        ..colorFilter = const ColorFilter.mode(Color(0x99000000), BlendMode.srcIn)
        ..imageFilter = ui.ImageFilter.blur(sigmaX: 2, sigmaY: 2);
      canvas.drawImageRect(image, whole, place.shift(const Offset(0, 3)), shadow);
    }
    canvas.drawImageRect(image, whole, place, Paint()..filterQuality = FilterQuality.medium);
  }

  @override
  bool shouldRepaint(_PaperPainter old) => old.image != image || old.hasShadow != hasShadow;
}
