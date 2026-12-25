import 'package:equatable/equatable.dart';
import 'package:qr_stamp/core/constants/app_info.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_fields.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_picture.dart';

/// Everything that affects the drawing. This is what undo and redo step through.
class StampSettings extends Equatable {
  /// Without arguments, this is the design the app starts with.
  const StampSettings({
    this.link = AppInfo.authorUrl,
    this.detail = CodeDetail.standard,
    this.picture = const SampleStampPicture(SamplePicture.dunes),
    this.zoom = 1,
    this.panX = 0,
    this.panY = 0,
    this.brightness = 1,
    this.contrast = 1.1,
    this.saturation = 1.1,
    this.shape = DotShape.circle,
    this.ink = InkColor.black,
    this.dotSize = 0.82,
    this.minDot = 0.46,
    this.spotlight = true,
    this.spotSize = 0.6,
    this.spotDots = 0.7,
    this.frame = FrameStyle.stamp,
    this.paper = PaperColor.white,
    this.perforation = 9,
    this.caption = 'Dare you to scan',
    this.price = '',
    this.watermark = true,
  });

  static const defaults = StampSettings();

  /// The web address or text in the code.
  final String link;
  final CodeDetail detail;

  final StampPicture picture;
  final double zoom;
  final double panX;
  final double panY;
  final double brightness;
  final double contrast;
  final double saturation;

  final DotShape shape;
  final InkColor ink;
  final double dotSize;

  /// The smallest a dot may get, however well the picture matches it.
  final double minDot;

  /// Shrinks the dots in the middle, so more of the picture shows there.
  final bool spotlight;
  final double spotSize;
  final double spotDots;

  final FrameStyle frame;
  final PaperColor paper;
  final double perforation;
  final String caption;
  final String price;

  /// The small maker's mark in the corner of the paper.
  final bool watermark;

  double number(NumberField field) => switch (field) {
    NumberField.zoom => zoom,
    NumberField.panX => panX,
    NumberField.panY => panY,
    NumberField.brightness => brightness,
    NumberField.contrast => contrast,
    NumberField.saturation => saturation,
    NumberField.dotSize => dotSize,
    NumberField.minDot => minDot,
    NumberField.spotSize => spotSize,
    NumberField.spotDots => spotDots,
    NumberField.perforation => perforation,
  };

  StampSettings withNumber(NumberField field, double value) => switch (field) {
    NumberField.zoom => copyWith(zoom: value),
    NumberField.panX => copyWith(panX: value),
    NumberField.panY => copyWith(panY: value),
    NumberField.brightness => copyWith(brightness: value),
    NumberField.contrast => copyWith(contrast: value),
    NumberField.saturation => copyWith(saturation: value),
    NumberField.dotSize => copyWith(dotSize: value),
    NumberField.minDot => copyWith(minDot: value),
    NumberField.spotSize => copyWith(spotSize: value),
    NumberField.spotDots => copyWith(spotDots: value),
    NumberField.perforation => copyWith(perforation: value),
  };

  String words(WordField field) => switch (field) {
    WordField.link => link,
    WordField.caption => caption,
    WordField.price => price,
  };

  StampSettings withWords(WordField field, String value) => switch (field) {
    WordField.link => copyWith(link: value),
    WordField.caption => copyWith(caption: value),
    WordField.price => copyWith(price: value),
  };

  StampSettings copyWith({
    String? link,
    CodeDetail? detail,
    StampPicture? picture,
    double? zoom,
    double? panX,
    double? panY,
    double? brightness,
    double? contrast,
    double? saturation,
    DotShape? shape,
    InkColor? ink,
    double? dotSize,
    double? minDot,
    bool? spotlight,
    double? spotSize,
    double? spotDots,
    FrameStyle? frame,
    PaperColor? paper,
    double? perforation,
    String? caption,
    String? price,
    bool? watermark,
  }) => StampSettings(
    link: link ?? this.link,
    detail: detail ?? this.detail,
    picture: picture ?? this.picture,
    zoom: zoom ?? this.zoom,
    panX: panX ?? this.panX,
    panY: panY ?? this.panY,
    brightness: brightness ?? this.brightness,
    contrast: contrast ?? this.contrast,
    saturation: saturation ?? this.saturation,
    shape: shape ?? this.shape,
    ink: ink ?? this.ink,
    dotSize: dotSize ?? this.dotSize,
    minDot: minDot ?? this.minDot,
    spotlight: spotlight ?? this.spotlight,
    spotSize: spotSize ?? this.spotSize,
    spotDots: spotDots ?? this.spotDots,
    frame: frame ?? this.frame,
    paper: paper ?? this.paper,
    perforation: perforation ?? this.perforation,
    caption: caption ?? this.caption,
    price: price ?? this.price,
    watermark: watermark ?? this.watermark,
  );

  @override
  List<Object?> get props => [
    link,
    detail,
    picture,
    zoom,
    panX,
    panY,
    brightness,
    contrast,
    saturation,
    shape,
    ink,
    dotSize,
    minDot,
    spotlight,
    spotSize,
    spotDots,
    frame,
    paper,
    perforation,
    caption,
    price,
    watermark,
  ];
}
