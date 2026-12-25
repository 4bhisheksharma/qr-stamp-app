import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:qr_stamp/features/stamp/domain/entities/qr_matrix.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_picture.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';

typedef Json = Map<String, dynamic>;

/// Stamps that the web version drew. The app has to come to the same result.
final webScenes = (jsonDecode(File('test/fixtures/web_scenes.json').readAsStringSync()) as List)
    .cast<Json>();

QrMatrix webMatrix(Json scene) =>
    QrMatrix(version: scene['version'] as int, dark: base64.decode(scene['dark'] as String));

/// The brightness every web scene was built with, one value per module.
Float32List webBrightness(int size) => Float32List.fromList([
  for (var row = 0; row < size; row++)
    for (var col = 0; col < size; col++) ((row * 7 + col * 13) % 17) / 16,
]);

/// Turns the web's name for each setting into the app's.
StampSettings webSettings(Json scene) {
  final json = scene['settings'] as Json;
  T? option<T extends Enum>(String key, List<T> values) =>
      json.containsKey(key) ? values.byName(json[key] as String) : null;
  int? color(String key) => json.containsKey(key) ? webColor(json[key] as String) : null;
  double? number(String key) => (json[key] as num?)?.toDouble();
  final sample = option('art', SamplePicture.values);
  final ink = color('ink');
  final paper = color('paper');
  return const StampSettings().copyWith(
    link: json['text'] as String?,
    detail: option('detail', CodeDetail.values),
    picture: sample == null ? null : SampleStampPicture(sample),
    zoom: number('zoom'),
    panX: number('panX'),
    panY: number('panY'),
    brightness: number('brightness'),
    contrast: number('contrast'),
    saturation: number('saturation'),
    shape: option('shape', DotShape.values),
    ink: ink == null ? null : InkColor.values.firstWhere((choice) => choice.argb == ink),
    dotSize: number('dotSize'),
    minDot: number('minDot'),
    spotlight: json['spotlight'] as bool?,
    spotSize: number('spotSize'),
    spotDots: number('spotDots'),
    frame: option('frame', FrameStyle.values),
    paper: paper == null ? null : PaperColor.values.firstWhere((choice) => choice.argb == paper),
    perforation: number('perforation'),
    caption: json['caption'] as String?,
    price: json['price'] as String?,
    watermark: json['watermark'] as bool?,
  );
}

int webColor(String hex) => 0xFF000000 | int.parse(hex.substring(1), radix: 16);
