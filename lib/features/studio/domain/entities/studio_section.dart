import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';

/// The groups of controls. On small screens only one shows at a time, chosen by tab.
enum StudioSection {
  link('Link'),
  picture('Picture'),
  dots('Dots'),
  frame('Frame'),
  print('Print');

  const StudioSection(this.label);

  final String label;

  /// Whether there is anything for [reset] to put back.
  bool isChanged(StampSettings settings) => reset(settings) != settings;

  /// Puts this section's settings back to their defaults and leaves the others alone.
  StampSettings reset(StampSettings settings) {
    const defaults = StampSettings.defaults;
    return switch (this) {
      link => settings.copyWith(link: defaults.link, detail: defaults.detail),
      picture => settings.copyWith(
        picture: defaults.picture,
        zoom: defaults.zoom,
        panX: defaults.panX,
        panY: defaults.panY,
        brightness: defaults.brightness,
        contrast: defaults.contrast,
        saturation: defaults.saturation,
      ),
      dots => settings.copyWith(
        shape: defaults.shape,
        ink: defaults.ink,
        dotSize: defaults.dotSize,
        minDot: defaults.minDot,
        spotlight: defaults.spotlight,
        spotSize: defaults.spotSize,
        spotDots: defaults.spotDots,
      ),
      frame => settings.copyWith(
        frame: defaults.frame,
        paper: defaults.paper,
        perforation: defaults.perforation,
        caption: defaults.caption,
        price: defaults.price,
        watermark: defaults.watermark,
      ),
      print => settings,
    };
  }
}
