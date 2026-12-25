/// Every choice in the editor. The controls list these directly, so a new option starts here.
library;

import 'package:qr_stamp/core/widgets/labelled_option.dart';

/// How many dots the code is made of.
enum CodeDetail implements LabelledOption {
  coarse('Coarse'),
  standard('Standard'),
  fine('Fine');

  const CodeDetail(this.label);

  @override
  final String label;
}

/// The pictures that come with the app.
enum SamplePicture implements LabelledOption {
  dunes('Dunes'),
  bloom('Bloom'),
  tide('Tide');

  const SamplePicture(this.label);

  @override
  final String label;
}

enum DotShape implements LabelledOption {
  circle('Round'),
  square('Square'),
  diamond('Diamond'),
  spark('Spark');

  const DotShape(this.label);

  @override
  final String label;
}

enum FrameStyle implements LabelledOption {
  stamp('Stamp'),
  card('Card'),
  bare('Code only');

  const FrameStyle(this.label);

  @override
  final String label;
}

enum InkColor implements LabelledOption {
  black('Black', 0xFF1B1A1F),
  navy('Navy', 0xFF1C2F7A),
  oxblood('Oxblood', 0xFF7D1128),
  forest('Forest', 0xFF12492F),
  plum('Plum', 0xFF4B1D5C);

  const InkColor(this.label, this.argb);

  @override
  final String label;
  final int argb;
}

enum PaperColor implements LabelledOption {
  white('White', 0xFFFFFFFF),
  vanilla('Vanilla', 0xFFFFF3CF),
  rose('Rose', 0xFFFFE1E6),
  ice('Ice', 0xFFDCF0F5),
  lime('Lime', 0xFFE7F5CF);

  const PaperColor(this.label, this.argb);

  @override
  final String label;
  final int argb;
}

/// Captions that Shuffle picks from. The first one is the default.
const stampCaptions = [
  'Dare you to scan',
  'Plot twist inside',
  'Not your average square',
  'Curiosity looks good on you',
  'Secrets between the dots',
  'Your camera will thank you',
  'Go on, make my day',
  'Small square, big energy',
];
