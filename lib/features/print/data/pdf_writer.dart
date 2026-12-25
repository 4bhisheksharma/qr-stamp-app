import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:qr_stamp/features/print/domain/entities/sheet_layout.dart';

/// A picture as red, green, blue and opacity for each pixel. The colours are not multiplied by the
/// opacity.
typedef PixelPicture = ({Uint8List rgba, int width, int height});

/// Writes a page of identical pictures as a PDF, which holds the picture only once.
///
/// The app needs nothing else from a PDF, so this takes the place of a whole library.
abstract final class PdfWriter {
  static const _pointsPerMillimetre = 72 / 25.4;
  static const _markWidth = 0.15;

  /// How light the cut marks are, from 0 for black to 1 for white.
  static const _markGrey = 0.55;

  /// [paper] shows through where the picture is clear, as 0xRRGGBB. It only matters where a viewer
  /// blends the edge of a hole with the pixels in it.
  static Uint8List write(SheetLayout layout, PixelPicture picture, {required int paper}) {
    final (:colors, :opacities) = _separate(picture, paper);
    final page = layout.page;
    final size =
        '/Type /XObject /Subtype /Image /Width ${picture.width} /Height ${picture.height} '
        '/BitsPerComponent 8';
    return _file([
      // The sizes are in centimetres on purpose, so printers should not fit the page to the paper.
      _object('/Type /Catalog /Pages 2 0 R /ViewerPreferences << /PrintScaling /None >>'),
      _object('/Type /Pages /Kids [3 0 R] /Count 1'),
      _object(
        '/Type /Page /Parent 2 0 R /Contents 4 0 R '
        '/MediaBox [0 0 ${_n(page.width * _pointsPerMillimetre)} '
        '${_n(page.height * _pointsPerMillimetre)}] '
        '/Resources << /XObject << /Piece 5 0 R >> >>',
      ),
      _stream('', ascii.encode(_drawing(layout))),
      _stream(
        '$size /ColorSpace /DeviceRGB /SMask 6 0 R ${_rows(picture.width, channels: 3)}',
        colors,
      ),
      _stream('$size /ColorSpace /DeviceGray ${_rows(picture.width, channels: 1)}', opacities),
    ]);
  }

  /// PDF measures from the bottom left corner. The first step switches it to millimetres.
  static String _drawing(SheetLayout layout) {
    final SheetLayout(:page, :piece, :positions, :cutMarks) = layout;
    String at(PagePoint point) => '${_n(point.x)} ${_n(page.height - point.y)}';
    return [
      '${_n(_pointsPerMillimetre)} 0 0 ${_n(_pointsPerMillimetre)} 0 0 cm',
      for (final (:x, :y) in positions)
        'q ${_n(piece.width)} 0 0 ${_n(piece.height)} ${at((x: x, y: y + piece.height))} cm '
            '/Piece Do Q',
      if (cutMarks.isNotEmpty) '$_markGrey G $_markWidth w',
      for (final (:from, :to) in cutMarks) '${at(from)} m ${at(to)} l S',
    ].join('\n');
  }

  /// PDF keeps the opacity apart from the colours. Each row notes how it differs from the one
  /// above, which compresses better.
  static ({Uint8List colors, Uint8List opacities}) _separate(PixelPicture picture, int paper) {
    final (:rgba, :width, :height) = picture;
    final colors = Uint8List(width * height * 3);
    final opacities = Uint8List(width * height);
    for (var i = 0; i < width * height; i++) {
      final opacity = rgba[i * 4 + 3];
      opacities[i] = opacity;
      for (var channel = 0; channel < 3; channel++) {
        colors[i * 3 + channel] = opacity == 0
            ? paper >> (16 - channel * 8)
            : rgba[i * 4 + channel];
      }
    }
    return (
      colors: _differences(colors, width * 3, height),
      opacities: _differences(opacities, width, height),
    );
  }

  static const _sameAsAbove = 2;

  static Uint8List _differences(Uint8List bytes, int rowLength, int rows) {
    final result = Uint8List((rowLength + 1) * rows);
    var next = 0;
    for (var row = 0; row < rows; row++) {
      result[next++] = _sameAsAbove;
      for (var i = row * rowLength; i < (row + 1) * rowLength; i++) {
        result[next++] = bytes[i] - (row == 0 ? 0 : bytes[i - rowLength]);
      }
    }
    return result;
  }

  static String _rows(int width, {required int channels}) =>
      '/DecodeParms << /Predictor 15 /Colors $channels /BitsPerComponent 8 /Columns $width >>';

  static List<int> _object(String entries) => ascii.encode('<< $entries >>');

  static List<int> _stream(String entries, List<int> content) {
    final packed = zlib.encode(content);
    return (BytesBuilder(copy: false)
          ..add(_object('$entries /Filter /FlateDecode /Length ${packed.length}'))
          ..add(ascii.encode('\nstream\n'))
          ..add(packed)
          ..add(ascii.encode('\nendstream')))
        .takeBytes();
  }

  /// Numbers the objects from 1, and ends with a table of where each one starts.
  static Uint8List _file(List<List<int>> objects) {
    final file = BytesBuilder(copy: false)
      ..add(ascii.encode('%PDF-1.5\n'))
      // Tells programs that move the file that it is not text.
      ..add(const [0x25, 0xE2, 0xE3, 0xCF, 0xD3, 0x0A]);
    final starts = <int>[];
    for (final (index, object) in objects.indexed) {
      starts.add(file.length);
      file
        ..add(ascii.encode('${index + 1} 0 obj\n'))
        ..add(object)
        ..add(ascii.encode('\nendobj\n'));
    }
    final table = file.length;
    final count = objects.length + 1;
    file.add(
      ascii.encode(
        [
          'xref',
          '0 $count',
          '0000000000 65535 f ',
          for (final start in starts) '${'$start'.padLeft(10, '0')} 00000 n ',
          'trailer',
          '<< /Size $count /Root 1 0 R >>',
          'startxref',
          '$table',
          '%%EOF\n',
        ].join('\n'),
      ),
    );
    return file.takeBytes();
  }

  static String _n(double value) => value.toStringAsFixed(4);
}
