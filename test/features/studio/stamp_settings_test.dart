import 'package:flutter_test/flutter_test.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_fields.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_picture.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_settings.dart';
import 'package:qr_stamp/features/studio/domain/entities/studio_section.dart';

/// Differs from the defaults in every setting.
const changed = StampSettings(
  link: 'x',
  detail: CodeDetail.fine,
  picture: OwnStampPicture('1'),
  zoom: 2,
  panX: 0.5,
  panY: 0.5,
  brightness: 1.2,
  contrast: 1.3,
  saturation: 0.5,
  shape: DotShape.spark,
  ink: InkColor.plum,
  dotSize: 0.5,
  minDot: 0.3,
  spotlight: false,
  spotSize: 0.4,
  spotDots: 0.4,
  frame: FrameStyle.card,
  paper: PaperColor.ice,
  perforation: 12,
  caption: 'x',
  price: '5',
  watermark: false,
);

void main() {
  const defaults = StampSettings.defaults;

  test('a changed copy equals the original only when nothing differs', () {
    expect(changed.copyWith(), changed);
    for (var i = 0; i < changed.props.length; i++) {
      expect(changed.props[i], isNot(defaults.props[i]), reason: 'setting $i');
    }
  });

  test('reads and writes each number and text by its field', () {
    for (final field in NumberField.values) {
      final value = field.snap(field.max);
      expect(defaults.withNumber(field, value).number(field), value, reason: field.name);
      expect(defaults.number(field), inInclusiveRange(field.min, field.max), reason: field.name);
      expect(field.snap(defaults.number(field)), defaults.number(field), reason: field.name);
    }
    for (final field in WordField.values) {
      expect(defaults.withWords(field, 'hi').words(field), 'hi', reason: field.name);
    }
  });

  test('the section resets together cover every setting, and each only its own', () {
    var settings = changed;
    for (final section in StudioSection.values) {
      settings = section.reset(settings);
    }
    expect(settings, defaults);
    expect(
      StudioSection.link.reset(changed),
      changed.copyWith(link: defaults.link, detail: defaults.detail),
    );
  });

  test('shows numbers the way the website does', () {
    expect(NumberField.zoom.format(1), '1.0x');
    expect(NumberField.panX.format(0.2), '+20');
    expect(NumberField.panX.format(-0.2), '-20');
    expect(NumberField.panX.format(0), '0');
    expect(NumberField.contrast.format(1.1), '110%');
    expect(NumberField.perforation.format(9), '9');
  });

  test('every built-in caption fits its field, and the first is the default', () {
    expect(stampCaptions.first, defaults.caption);
    for (final caption in stampCaptions) {
      expect(caption.length, lessThanOrEqualTo(WordField.caption.maxLength!), reason: caption);
    }
  });
}
