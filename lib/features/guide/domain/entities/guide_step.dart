import 'package:qr_stamp/features/studio/domain/entities/studio_section.dart';

/// The stops of the guide, in order. Each one explains a part of the screen.
enum GuideStep {
  link(
    StudioSection.link,
    title: 'Add your link',
    body:
        'Type or paste a web address, or any text. Already have a QR code? Read QR copies the '
        'text from a picture of it.',
  ),
  picture(
    StudioSection.picture,
    title: 'Pick a picture',
    body: 'Use a sample or upload your own. Then zoom and move it into place.',
  ),
  dots(
    StudioSection.dots,
    title: 'Style the dots',
    body:
        'Choose a shape and an ink. If the code gets hard to scan, raise Dot size or Scan safety.',
  ),
  frame(
    StudioSection.frame,
    title: 'Frame it',
    body:
        'Make it a stamp, a card or just the code. Then choose a paper, write a caption, and '
        'switch the little watermark on or off.',
  ),
  preview(
    null,
    title: 'Check that it scans',
    body:
        'The label under your design tests it after every change. Aim for \u201CScans well\u201D.',
  ),
  print(
    StudioSection.print,
    title: 'Pull the lever',
    body:
        'Choose a format, pull the lever, then download your stamp. Try it with your phone before '
        'you print a lot of them.',
  );

  const GuideStep(this.section, {required this.title, required this.body});

  /// The controls it is about. Null for the stamp itself, which is always in view.
  final StudioSection? section;
  final String title;
  final String body;

  bool get isFirst => index == 0;
  bool get isLast => index == values.length - 1;
}
