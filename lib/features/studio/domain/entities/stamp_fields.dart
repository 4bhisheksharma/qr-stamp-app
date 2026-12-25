/// A setting that changes gradually, by dragging or typing. One whole edit is one undo step.
sealed class StampField {}

/// The settings with a slider.
enum NumberField implements StampField {
  zoom('Zoom', min: 1, max: 3, step: 0.02, format: _times),
  panX('Horizontal', min: -1, max: 1, step: 0.02, format: _signed),
  panY('Vertical', min: -1, max: 1, step: 0.02, format: _signed),
  brightness('Brightness', min: 0.5, max: 1.6),
  contrast('Contrast', min: 0.5, max: 2),
  saturation('Colour', min: 0, max: 2),
  dotSize('Dot size', min: 0.3, max: 1),
  minDot('Scan safety', min: 0.15, max: 0.85),
  spotSize('Spot size', min: 0.2, max: 1),
  spotDots('Spot dots', min: 0.2, max: 1),
  perforation('Perforation', min: 5, max: 14, step: 1, format: _whole);

  const NumberField(
    this.label, {
    required this.min,
    required this.max,
    this.step = 0.01,
    this.format = _percent,
  });

  final String label;
  final double min;
  final double max;
  final double step;

  /// How a value reads on the slider's display.
  final String Function(double value) format;

  /// How far along its slider a value is, from 0 to 1.
  double positionOf(double value) => (value - min) / (max - min);

  double valueAt(double position) => min + position * (max - min);

  /// The nearest value the slider can stop at.
  double snap(double value) {
    final steps = ((value.clamp(min, max) - min) / step).round();
    // Adding up steps leaves tiny errors, which would make equal values look different.
    return double.parse((min + steps * step).clamp(min, max).toStringAsFixed(4));
  }
}

/// The settings with a text field.
enum WordField implements StampField {
  link('Web address or text'),
  caption('Caption', maxLength: 28),
  price('Price', maxLength: 6);

  const WordField(this.label, {this.maxLength});

  final String label;
  final int? maxLength;
}

String _percent(double value) => '${(value * 100).round()}%';
String _times(double value) => '${value.toStringAsFixed(1)}x';
String _whole(double value) => '${value.round()}';
String _signed(double value) {
  final rounded = (value * 100).round();
  return rounded > 0 ? '+$rounded' : '$rounded';
}
