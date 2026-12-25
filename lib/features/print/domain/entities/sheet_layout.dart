import 'dart:math';

import 'package:qr_stamp/features/print/domain/entities/print_settings.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_scene.dart';

typedef PagePoint = ({double x, double y});
typedef PageSpan = ({double width, double height});
typedef PageLine = ({PagePoint from, PagePoint to});

/// Where everything goes on a printed page, in millimetres from its top left corner.
class SheetLayout {
  const SheetLayout._({
    required this.page,
    required this.piece,
    required this.positions,
    required this.cutMarks,
  });

  /// Fits as many copies of [scene] as possible on the page, centred.
  factory SheetLayout.of(SheetSettings settings, StampScene scene) {
    final width = settings.width.millimetres.toDouble();
    final PageSpan piece = (width: width, height: width * scene.height / scene.width);
    if (settings.kind == SheetKind.single) {
      return SheetLayout._(
        page: piece,
        piece: piece,
        positions: const [(x: 0, y: 0)],
        cutMarks: const [],
      );
    }

    final PageSpan page = (
      width: settings.page.width.toDouble(),
      height: settings.page.height.toDouble(),
    );
    final gap = settings.cutMarks ? _gapWithMarks : _gap;
    final lefts = _starts(page.width, piece.width, gap);
    final tops = _starts(page.height, piece.height, gap);
    final positions = [
      for (final top in tops)
        for (final left in lefts) (x: left, y: top),
    ];
    return SheetLayout._(
      page: page,
      piece: piece,
      positions: positions,
      cutMarks: [
        if (settings.cutMarks)
          for (final position in positions) ..._marksAround(position, piece),
      ],
    );
  }

  static const double _margin = 12;
  static const double _gap = 5;
  static const double _gapWithMarks = 8;
  static const double _markOffset = 1;
  static const double _markLength = 2.5;

  /// Below this printed size, phones start to struggle with individual modules.
  static const _leastModule = 0.5;

  final PageSpan page;
  final PageSpan piece;

  /// Top left corner of each piece.
  final List<PagePoint> positions;

  /// Two short lines outside each corner of every piece.
  final List<PageLine> cutMarks;

  /// Whether [scene] becomes so small on this page that phones may not read it.
  bool isTooSmallToScan(StampScene scene) =>
      scene.moduleSize * piece.width / scene.width < _leastModule;

  /// Where each piece starts along one side of the page.
  static List<double> _starts(double space, double size, double gap) {
    final count = max(1, ((space - _margin * 2 + gap) / (size + gap)).floor());
    final first = (space - (count * size + (count - 1) * gap)) / 2;
    return [for (var i = 0; i < count; i++) first + i * (size + gap)];
  }

  static Iterable<PageLine> _marksAround(PagePoint position, PageSpan piece) sync* {
    const near = _markOffset;
    const far = _markOffset + _markLength;
    for (final (y, down) in [(position.y, -1), (position.y + piece.height, 1)]) {
      for (final (x, across) in [(position.x, -1), (position.x + piece.width, 1)]) {
        yield (from: (x: x + across * near, y: y), to: (x: x + across * far, y: y));
        yield (from: (x: x, y: y + down * near), to: (x: x, y: y + down * far));
      }
    }
  }
}
