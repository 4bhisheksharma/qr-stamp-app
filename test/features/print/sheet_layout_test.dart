import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/features/print/domain/entities/print_settings.dart';
import 'package:qr_stamp/features/print/domain/entities/sheet_layout.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_scene.dart';

void main() {
  const scene = StampScene(
    width: 600,
    height: 740,
    moduleSize: 11,
    modules: 41,
    paper: ScenePaper(color: 0xFFFFFFFF, radius: 0, holes: [], holeRadius: 0),
    ops: [],
  );

  for (final page in PageSize.values) {
    for (final width in PieceWidth.values) {
      for (final hasMarks in const [true, false]) {
        test('fits ${width.label} on ${page.label}, cut marks: $hasMarks', () {
          final layout = SheetLayout.of(
            SheetSettings(page: page, width: width, cutMarks: hasMarks),
            scene,
          );
          final SheetLayout(page: paper, :piece, :positions, :cutMarks) = layout;
          expect(positions.length, greaterThan(1));
          expect(cutMarks, hasLength(hasMarks ? positions.length * 8 : 0));
          for (final (:x, :y) in positions) {
            expect(x, greaterThanOrEqualTo(0));
            expect(y, greaterThanOrEqualTo(0));
            expect(x + piece.width, lessThanOrEqualTo(paper.width));
            expect(y + piece.height, lessThanOrEqualTo(paper.height));
          }
          for (final (:from, :to) in cutMarks) {
            for (final point in [from, to]) {
              expect(point.x, inExclusiveRange(0, paper.width));
              expect(point.y, inExclusiveRange(0, paper.height));
            }
          }
        });
      }
    }
  }

  test('makes the page the size of the piece when printing only one', () {
    final layout = SheetLayout.of(
      const SheetSettings(kind: SheetKind.single, width: PieceWidth.large),
      scene,
    );
    expect(layout.page, (width: 50.0, height: 50 * 740 / 600));
    expect(layout.positions, [(x: 0.0, y: 0.0)]);
    expect(layout.cutMarks, isEmpty);
  });

  test('warns about dots that phones may not read', () {
    bool isTooSmall(PieceWidth width) =>
        SheetLayout.of(SheetSettings(width: width), scene).isTooSmallToScan(scene);
    expect(isTooSmall(PieceWidth.small), isTrue);
    expect(isTooSmall(PieceWidth.medium), isFalse);
  });
}
