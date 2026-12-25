import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as images;
import 'package:qr_stamp/core/graphics/draw_image.dart';
import 'package:qr_stamp/core/paper/paper_texture.dart';
import 'package:qr_stamp/features/print/data/pdf_writer.dart';
import 'package:qr_stamp/features/print/data/svg_writer.dart';
import 'package:qr_stamp/features/print/domain/entities/print_job.dart';
import 'package:qr_stamp/features/print/domain/entities/print_settings.dart';
import 'package:qr_stamp/features/print/domain/entities/sheet_layout.dart';
import 'package:qr_stamp/features/print/domain/services/print_file_maker.dart';
import 'package:qr_stamp/features/stamp/data/picture_painting.dart';
import 'package:qr_stamp/features/stamp/data/print_text.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_scene.dart';
import 'package:qr_stamp/features/stamp/domain/services/stamp_renderer.dart';

class StampFileMaker implements PrintFileMaker {
  StampFileMaker({required this._renderer, required this._texture, AssetBundle? files})
    : _files = files ?? rootBundle;

  /// Pixels along one side of the picture inside an SVG, which can be shown at any size.
  static const double _pictureSide = 1024;
  static const _pictureQuality = 92;

  static const _dotsPerMillimetre = 600 / 25.4;

  /// The largest picture put on a sheet, in pixels per scene unit.
  static const double _maxSheetScale = 4;

  final StampRenderer _renderer;
  final PaperTexture _texture;
  final AssetBundle _files;

  @override
  Future<Uint8List> make(PrintJob job) => switch (job.settings.format) {
    PrintFormat.png => _makePng(job.artwork, job.settings.scale),
    PrintFormat.svg => _makeSvg(job.artwork),
    PrintFormat.sheet => _makeSheet(job.artwork, job.settings.sheet),
  };

  Future<Uint8List> _makePng(StampArtwork artwork, PictureScale scale) async {
    final image = await _renderer.toImage(artwork, scale: scale.factor.toDouble());
    return _takeBytes(image, ImageByteFormat.png);
  }

  Future<Uint8List> _makeSvg(StampArtwork artwork) async {
    await _texture.load();
    final grain = await _bytesOf(_texture.tile, ImageByteFormat.png);
    final writer = SvgWriter(
      pictureUrl: _dataUrl('image/jpeg', await _drawPicture(artwork)),
      grainUrl: _dataUrl('image/png', grain),
      fontCss: await _embedFonts(artwork.scene),
    );
    return utf8.encode(writer.write(artwork.scene));
  }

  /// The picture on its own, as it looks behind the dots.
  Future<Uint8List> _drawPicture(StampArtwork artwork) async {
    final side = _pictureSide.toInt();
    final image = await drawImage(
      side,
      side,
      (canvas) => paintPicture(
        canvas,
        artwork.picture,
        artwork.look,
        const Rect.fromLTWH(0, 0, _pictureSide, _pictureSide),
      ),
    );
    final pixels = await _takeBytes(image, ImageByteFormat.rawRgba);
    return _encodeJpeg(pixels, side);
  }

  // What runs in the background gets its own function, so that nothing else is sent along.
  static Future<Uint8List> _encodeJpeg(Uint8List pixels, int side) => Isolate.run(
    () => images.encodeJpg(
      images.Image.fromBytes(width: side, height: side, bytes: pixels.buffer, numChannels: 4),
      quality: _pictureQuality,
    ),
  );

  /// Puts the font files inside the drawing, so it looks the same on any computer.
  Future<String> _embedFonts(StampScene scene) async {
    final rules = StringBuffer();
    for (final font in {for (final text in scene.ops.whereType<DrawText>()) text.font}) {
      final (:family, :weight, :file) = typefaceOf(font);
      final bytes = Uint8List.sublistView(await _files.load(file));
      rules.write(
        '@font-face{font-family:"$family";font-weight:${weight.value};'
        'src:url(${_dataUrl('font/ttf', bytes)}) format("truetype")}',
      );
    }
    return rules.toString();
  }

  Future<Uint8List> _makeSheet(StampArtwork artwork, SheetSettings settings) async {
    final layout = SheetLayout.of(settings, artwork.scene);
    final scale = min(
      _maxSheetScale,
      layout.piece.width * _dotsPerMillimetre / artwork.scene.width,
    );
    final image = await _renderer.toImage(artwork, scale: scale);
    final (width, height) = (image.width, image.height);
    final pixels = await _takeBytes(image, ImageByteFormat.rawStraightRgba);
    return _writePdf(layout, (
      rgba: pixels,
      width: width,
      height: height,
    ), paper: artwork.scene.paper.color);
  }

  static Future<Uint8List> _writePdf(
    SheetLayout layout,
    PixelPicture picture, {
    required int paper,
  }) => Isolate.run(() => PdfWriter.write(layout, picture, paper: paper));

  static String _dataUrl(String type, Uint8List bytes) =>
      'data:$type;base64,${base64Encode(bytes)}';

  /// Also frees the image, which can be tens of megabytes.
  static Future<Uint8List> _takeBytes(Image image, ImageByteFormat format) async {
    try {
      return await _bytesOf(image, format);
    } finally {
      image.dispose();
    }
  }

  static Future<Uint8List> _bytesOf(Image image, ImageByteFormat format) async {
    final bytes = await image.toByteData(format: format);
    return Uint8List.sublistView(bytes!);
  }
}
