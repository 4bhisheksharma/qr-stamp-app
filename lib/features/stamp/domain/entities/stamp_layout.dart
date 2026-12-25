import 'dart:math';

import 'package:qr_stamp/features/stamp/domain/entities/stamp_scene.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';

/// The fixed measurements of one frame style, in scene units.
class FrameSpec {
  const FrameSpec._({
    this.edge = 0,
    this.border,
    this.paperRadius = 0,
    this.perforated = false,
    this.hasFooter = true,
    this.markInset = 0,
  });

  factory FrameSpec.of(FrameStyle style) => switch (style) {
    FrameStyle.stamp => _stamp,
    FrameStyle.card => _card,
    FrameStyle.bare => _bare,
  };

  static const _stamp = FrameSpec._(
    edge: 30,
    border: (inset: 28, lineWidth: 1.5, radius: 3),
    perforated: true,
    markInset: 38,
  );
  static const _card = FrameSpec._(
    edge: 6,
    border: (inset: 1.5, lineWidth: 3, radius: 34.5),
    paperRadius: 36,
    markInset: 24,
  );
  static const _bare = FrameSpec._(hasFooter: false);

  /// Distance from the paper edge to the inner side of the border line.
  final double edge;
  final ({double inset, double lineWidth, double radius})? border;
  final double paperRadius;
  final bool perforated;
  final bool hasFooter;

  /// Distance from the paper's left and bottom edges to the watermark.
  final double markInset;
}

/// What is printed under the code.
enum StampFooter {
  /// A caption or a price.
  text(740),

  /// Only the watermark.
  mark(650),
  none(StampLayout.width);

  const StampFooter(this.paperHeight);

  final double paperHeight;
}

/// Where the code goes on the paper.
class StampLayout {
  /// Sizes the code so that exactly four modules of clear paper always surround it.
  factory StampLayout(FrameSpec spec, {required int modules, required StampFooter footer}) {
    final module = (width - spec.edge * 2) / (modules + quietModules * 2);
    final inset = spec.edge + module * quietModules;
    final side = module * modules;
    return StampLayout._(
      height: (spec.hasFooter ? footer : StampFooter.none).paperHeight,
      module: module,
      code: SceneBox(inset, inset, side, side, radius: module),
    );
  }

  const StampLayout._({required this.height, required this.module, required this.code});

  static const double width = 600;

  /// Clear space a scanner needs around the code, in modules, per the QR specification.
  static const quietModules = 4;

  final double height;

  /// Size of one QR module.
  final double module;
  final SceneBox code;

  /// Evenly spaced perforation holes around the edge of the paper.
  List<ScenePoint> perforate(double radius) {
    final spacing = radius * 2.75;
    final across = max(4, (width / spacing).round());
    final down = max(4, (height / spacing).round());
    return [
      for (var i = 0; i <= across; i++) ...[
        (x: i * width / across, y: 0),
        (x: i * width / across, y: height),
      ],
      for (var i = 1; i < down; i++) ...[
        (x: 0, y: i * height / down),
        (x: width, y: i * height / down),
      ],
    ];
  }
}
