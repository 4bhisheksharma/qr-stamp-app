import 'package:equatable/equatable.dart';
import 'package:qr_stamp/core/widgets/labelled_option.dart';

enum PrintFormat implements LabelledOption {
  png('PNG'),
  svg('SVG'),

  /// A PDF page to print on paper.
  sheet('Sheet');

  const PrintFormat(this.label);

  @override
  final String label;
}

/// Pixels per scene unit in a PNG.
enum PictureScale implements LabelledOption {
  x1('1x', 1),
  x2('2x', 2),
  x4('4x', 4);

  const PictureScale(this.label, this.factor);

  @override
  final String label;
  final int factor;
}

enum SheetKind implements LabelledOption {
  /// As many pieces as fit on a page.
  full('Full sheet'),

  /// One piece, on a page of exactly its size.
  single('Single');

  const SheetKind(this.label);

  @override
  final String label;
}

/// Measured in millimetres.
enum PageSize implements LabelledOption {
  a4('A4', 210, 297),
  letter('US Letter', 215.9, 279.4);

  const PageSize(this.label, this.width, this.height);

  @override
  final String label;
  final num width;
  final num height;
}

/// Printed width of one piece.
enum PieceWidth implements LabelledOption {
  small('2.5 cm', 25),
  medium('3.5 cm', 35),
  large('5 cm', 50),
  huge('7 cm', 70);

  const PieceWidth(this.label, this.millimetres);

  @override
  final String label;
  final int millimetres;
}

class SheetSettings extends Equatable {
  const SheetSettings({
    this.kind = SheetKind.full,
    this.page = PageSize.a4,
    this.width = PieceWidth.medium,
    this.cutMarks = true,
  });

  final SheetKind kind;
  final PageSize page;
  final PieceWidth width;

  /// Whether a full sheet shows where to cut.
  final bool cutMarks;

  SheetSettings copyWith({SheetKind? kind, PageSize? page, PieceWidth? width, bool? cutMarks}) =>
      SheetSettings(
        kind: kind ?? this.kind,
        page: page ?? this.page,
        width: width ?? this.width,
        cutMarks: cutMarks ?? this.cutMarks,
      );

  @override
  List<Object?> get props => [kind, page, width, cutMarks];
}

/// What comes out of the printer. Kept apart from the design, so undo never changes it.
class PrintSettings extends Equatable {
  const PrintSettings({
    this.format = PrintFormat.png,
    this.scale = PictureScale.x2,
    this.sheet = const SheetSettings(),
  });

  final PrintFormat format;
  final PictureScale scale;
  final SheetSettings sheet;

  PrintSettings copyWith({PrintFormat? format, PictureScale? scale, SheetSettings? sheet}) =>
      PrintSettings(
        format: format ?? this.format,
        scale: scale ?? this.scale,
        sheet: sheet ?? this.sheet,
      );

  @override
  List<Object?> get props => [format, scale, sheet];
}
