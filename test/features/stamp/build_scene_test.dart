import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/core/theme/app_fonts.dart';
import 'package:qr_stamp/features/stamp/data/package_qr_encoder.dart';
import 'package:qr_stamp/features/stamp/data/print_text.dart';
import 'package:qr_stamp/features/stamp/domain/entities/qr_matrix.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_scene.dart';
import 'package:qr_stamp/features/stamp/domain/usecases/build_scene.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';

import '../../helpers/print_fonts.dart';
import '../../helpers/web_scenes.dart';

void main() {
  setUpAll(loadPrintFonts);

  for (final (index, web) in webScenes.indexed) {
    final settings = webSettings(web);

    test('stamp $index has the same code as on the web', () {
      final minVersion = const {'coarse': 3, 'fine': 9}[settings.detail.name] ?? 6;
      final matrix = const PackageQrEncoder().encode(settings.link, minVersion: minVersion)!;
      expect(matrix.version, web['version']);
      expect(_perModule(matrix, (row, col) => matrix.isDark(row, col) ? 1 : 0), web['dark']);
      expect(_perModule(matrix, (row, col) => matrix.roleAt(row, col).index), web['roles']);
    });

    test('stamp $index is drawn in the same steps as on the web', () {
      final matrix = webMatrix(web);
      final scene = const BuildScene(PainterTextMeasurer())(
        matrix,
        webBrightness(matrix.size),
        settings,
      );

      expect(scene.width, web['width']);
      expect(scene.height, closeTo(web['height'] as num, 0.01));
      expect(scene.moduleSize, closeTo(web['moduleSize'] as num, 0.001));

      final paper = web['paper'] as Json;
      expect(scene.paper.color, webColor(paper['color'] as String));
      expect(scene.paper.radius, paper['radius']);
      expect(scene.paper.holeRadius, paper['holeRadius']);
      final holes = (paper['holes'] as List).cast<List<dynamic>>();
      expect(scene.paper.holes, hasLength(holes.length));
      for (final (i, hole) in scene.paper.holes.indexed) {
        expect(hole.x, closeTo(holes[i][0] as num, 0.01));
        expect(hole.y, closeTo(holes[i][1] as num, 0.01));
      }

      final dots = scene.ops.whereType<DrawDot>().toList();
      final sizes = base64.decode(web['dots'] as String).buffer.asUint16List();
      final kinds = base64.decode(web['dotKinds'] as String);
      expect(dots, hasLength(sizes.length));
      for (final (i, dot) in dots.indexed) {
        expect(dot.size * 1000, closeTo(sizes[i], 1.01));
        expect(dot.color == settings.ink.argb, kinds[i].isOdd);
        expect(dot.shape == DotShape.circle, kinds[i] >= 2);
      }
      final ends = (web['dotEnds'] as List).cast<Json>();
      _expectPoint(dots.first.center, ends.first);
      _expectPoint(dots.last.center, ends.last);

      final rest = scene.ops.where((op) => op is! DrawDot).toList();
      final webRest = (web['ops'] as List).cast<Json>();
      expect(rest.map(_kind), webRest.map((op) => op['kind']));
      for (final (i, op) in rest.indexed) {
        _expectOp(op, webRest[i]);
      }
    });
  }
}

String _perModule(QrMatrix matrix, int Function(int row, int col) value) => base64.encode([
  for (var row = 0; row < matrix.size; row++)
    for (var col = 0; col < matrix.size; col++) value(row, col),
]);

String _kind(DrawOp op) => switch (op) {
  DrawPicture() => 'art',
  DrawFill() => 'fill',
  DrawOutline() => 'outline',
  DrawDot() => 'dot',
  DrawGrain() => 'grain',
  DrawIcon() => 'icon',
  DrawText() => 'text',
};

void _expectOp(DrawOp op, Json web) {
  int color() => webColor(web['color'] as String);
  switch (op) {
    case DrawPicture(:final box):
      _expectBox(box, web['box'] as Json);
    case DrawFill(:final box):
      _expectBox(box, web['box'] as Json);
      expect(op.color, color());
    case DrawOutline(:final box):
      _expectBox(box, web['box'] as Json);
      expect(op.color, color());
      expect(op.lineWidth, web['lineWidth']);
    case DrawGrain(:final code):
      _expectBox(code, web['code'] as Json);
    case DrawIcon():
      expect(op.path, web['path']);
      _expectPoint(op.at, web['at'] as Json);
      expect(op.scale, closeTo(web['scale'] as num, 0.001));
      expect(op.color, color());
    case DrawText():
      expect(op.text, web['text']);
      expect(op.align.name, web['align']);
      expect(switch (op.font) {
        PrintFont.price => AppFonts.sign,
        PrintFont.caption => AppFonts.body,
      }, web['font']);
      // Text is measured by a different engine, so allow a hair of difference.
      expect(op.size, closeTo(web['size'] as num, 0.1));
      _expectPoint(op.at, web['at'] as Json, within: 0.1);
      expect(op.color, color());
    case DrawDot():
      fail('Dots are compared separately.');
  }
}

void _expectPoint(ScenePoint point, Json web, {double within = 0.01}) {
  expect(point.x, closeTo(web['x'] as num, within));
  expect(point.y, closeTo(web['y'] as num, within));
}

void _expectBox(SceneBox box, Json web) {
  _expectPoint((x: box.x, y: box.y), web);
  expect(box.width, closeTo(web['width'] as num, 0.01));
  expect(box.height, closeTo(web['height'] as num, 0.01));
  expect(box.radius, closeTo(web['radius'] as num, 0.01));
}
