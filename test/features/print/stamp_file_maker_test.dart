import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as images;
import 'package:qr_stamp/core/paper/paper_texture.dart';
import 'package:qr_stamp/core/qr/qr_reader.dart';
import 'package:qr_stamp/features/print/data/stamp_file_maker.dart';
import 'package:qr_stamp/features/print/domain/entities/print_job.dart';
import 'package:qr_stamp/features/print/domain/entities/print_settings.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_artwork.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';

import '../../helpers/stamp_kit.dart';

void main() {
  final kit = StampKit();
  late final StampFileMaker maker;
  setUpAll(() async {
    await kit.load();
    maker = StampFileMaker(renderer: kit.renderer, texture: PaperTexture());
  });

  Future<Uint8List> make(StampArtwork artwork, PrintSettings settings) =>
      maker.make(PrintJob(artwork: artwork, settings: settings, caption: ''));

  test('makes a PNG of every size that scans, with clear holes', () async {
    final artwork = await kit.draw(const StampSettings(link: 'hello'));
    for (final scale in PictureScale.values) {
      final png = images.decodePng(await make(artwork, PrintSettings(scale: scale)))!;
      expect(png.width, 600 * scale.factor);
      expect(png.height, (artwork.scene.height * scale.factor).round());
      expect(png.getPixel(0, 0).a, 0);
      final onWhite = images.Image(width: png.width, height: png.height)
        ..clear(images.ColorRgb8(255, 255, 255));
      images.compositeImage(onWhite, png);
      expect(_scan(onWhite), 'hello');
    }
  });

  group('SVG', () {
    Future<String> draw(StampSettings settings) async => utf8.decode(
      await make(await kit.draw(settings), const PrintSettings(format: PrintFormat.svg)),
    );

    test('escapes printed text, and keeps it on one line', () async {
      final svg = await draw(const StampSettings(caption: '<b>"Tom"\n& \'Jo\'</b>'));
      expect(svg, contains('&lt;b&gt;&quot;Tom&quot; &amp; &#39;Jo&#39;&lt;/b&gt;'));
      expect(svg, isNot(contains('<b>')));
    });

    test('only perforates the stamp frame', () async {
      expect(await draw(const StampSettings()), contains('<mask'));
      expect(await draw(const StampSettings(frame: FrameStyle.card)), isNot(contains('mask')));
    });

    test('carries its picture and only the fonts it uses', () async {
      final plain = await draw(const StampSettings(frame: FrameStyle.bare));
      expect(plain, contains('href="data:image/jpeg;base64,'));
      expect(plain, contains('href="data:image/png;base64,'));
      expect(plain, isNot(contains('@font-face')));
      final worded = await draw(const StampSettings(caption: 'Hi', price: r'$5', watermark: false));
      expect('@font-face'.allMatches(worded), hasLength(2));
      expect(RegExp('(href|url)="?http').hasMatch(worded), isFalse);
    });
  });

  test('makes a PDF page that holds the picture once and uses it for every piece', () async {
    final artwork = await kit.draw(const StampSettings(link: 'hello'));
    final pdf = await make(artwork, const PrintSettings(format: PrintFormat.sheet));
    final text = latin1.decode(pdf);
    expect(text, startsWith('%PDF-'));
    expect(text, endsWith('%%EOF\n'));
    expect(text, contains('/MediaBox [0 0 595.2756 841.8898]'));
    expect('/ColorSpace /DeviceRGB'.allMatches(text), hasLength(1));

    // The table at the end has to point at the start of every object.
    final table = int.parse(RegExp(r'startxref\n(\d+)').firstMatch(text)![1]!);
    expect(text.substring(table), startsWith('xref'));
    final starts = RegExp(r'(\d{10}) 00000 n').allMatches(text, table).toList();
    expect(starts, hasLength(6));
    for (final (index, start) in starts.indexed) {
      expect(text.substring(int.parse(start[1]!)), startsWith('${index + 1} 0 obj'));
    }

    final drawing = latin1.decode(_streamAfter(text, '4 0 obj'));
    expect('/Piece Do'.allMatches(drawing), hasLength(20));
    expect(' l S'.allMatches(drawing), hasLength(20 * 8));

    // Undo the row differences to get the picture back.
    final colors = _streamAfter(text, '5 0 obj');
    int size(String name) => int.parse(RegExp('/$name (\\d+)').firstMatch(text)![1]!);
    final (width, height) = (size('Width'), size('Height'));
    final row = width * 3;
    final pixels = Uint8List(row * height);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < row; x++) {
        final above = y == 0 ? 0 : pixels[(y - 1) * row + x];
        pixels[y * row + x] = colors[y * (row + 1) + 1 + x] + above;
      }
    }
    final picture = images.Image.fromBytes(width: width, height: height, bytes: pixels.buffer);
    expect(_scan(picture), 'hello');
  });
}

String? _scan(images.Image picture) =>
    readQr(picture.convert(numChannels: 4).getBytes(), picture.width, picture.height);

/// The unpacked content of one object in a PDF.
Uint8List _streamAfter(String pdf, String object) {
  final from = pdf.indexOf(object);
  final length = int.parse(RegExp(r'/Length (\d+)').allMatches(pdf, from).first[1]!);
  final start = pdf.indexOf('stream\n', from) + 'stream\n'.length;
  return Uint8List.fromList(zlib.decode(latin1.encode(pdf.substring(start, start + length))));
}
