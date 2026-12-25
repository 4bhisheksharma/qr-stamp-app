import 'package:qr_stamp/core/paper/paper_texture.dart';
import 'package:qr_stamp/features/stamp/data/print_text.dart';
import 'package:qr_stamp/features/stamp/domain/entities/dot_outline.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_scene.dart';
import 'package:qr_stamp/features/studio/domain/entities/stamp_options.dart';

/// Writes a stamp as an SVG drawing that needs no other files.
class SvgWriter {
  const SvgWriter({required this.pictureUrl, required this.grainUrl, required this.fontCss});

  /// The picture as it looks on the stamp, as a data URL.
  final String pictureUrl;

  /// One tile of paper grain, as a data URL.
  final String grainUrl;

  /// `@font-face` rules for the printed text, or nothing.
  final String fontCss;

  static const _entities = {'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'};

  String write(StampScene scene) {
    final width = _n(scene.width);
    final height = _n(scene.height);
    final svg = StringBuffer(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 $width $height" '
      'width="$width" height="$height">',
    );
    _writeDefinitions(svg, scene);
    svg.write(
      '<rect ${_box(_paperBox(scene))} fill="${_color(scene.paper.color)}"${_mask(scene)}/>',
    );
    for (final op in scene.ops) {
      svg.write(_element(op, scene));
    }
    svg.write('</svg>');
    return svg.toString();
  }

  void _writeDefinitions(StringBuffer svg, StampScene scene) {
    svg.write('<defs>');
    if (fontCss.isNotEmpty) svg.write('<style>$fontCss</style>');
    if (scene.paper.holes.isNotEmpty) {
      svg.write(
        '<mask id="perforation">'
        '<rect width="${_n(scene.width)}" height="${_n(scene.height)}" fill="#fff"/>',
      );
      for (final (:x, :y) in scene.paper.holes) {
        svg.write('<circle cx="${_n(x)}" cy="${_n(y)}" r="${_n(scene.paper.holeRadius)}"/>');
      }
      svg.write('</mask>');
    }
    final side = _n(PaperTexture.tileSide);
    svg.write(
      '<pattern id="grain" width="$side" height="$side" patternUnits="userSpaceOnUse">'
      '<image href="$grainUrl" width="$side" height="$side"/></pattern>',
    );
    for (final picture in scene.ops.whereType<DrawPicture>()) {
      svg.write('<clipPath id="picture"><rect ${_box(picture.box)}/></clipPath>');
    }
    svg.write('</defs>');
  }

  String _element(DrawOp op, StampScene scene) => switch (op) {
    DrawPicture(:final box) =>
      '<image href="$pictureUrl" x="${_n(box.x)}" y="${_n(box.y)}" width="${_n(box.width)}" '
          'height="${_n(box.height)}" preserveAspectRatio="none" clip-path="url(#picture)"/>',
    DrawFill(:final box, :final color) => '<rect ${_box(box)} fill="${_color(color)}"/>',
    DrawOutline(:final box, :final color, :final lineWidth) =>
      '<rect ${_box(box)} fill="none" stroke="${_color(color)}" stroke-width="${_n(lineWidth)}"/>',
    DrawDot() => _dot(op),
    DrawGrain(:final code) => _grain(scene, code),
    DrawIcon(:final path, :final at, :final scale, :final color) =>
      '<path d="$path" transform="translate(${_n(at.x)} ${_n(at.y)}) scale(${_n(scale)})" '
          'fill="${_color(color)}" fill-rule="evenodd"/>',
    DrawText() => _text(op),
  };

  static String _dot(DrawDot dot) {
    final outline = DotOutline(dot.shape, dot.size);
    final reach = outline.reach;
    final (:x, :y) = dot.center;
    final (left, right) = (_n(x - reach), _n(x + reach));
    final (top, bottom) = (_n(y - reach), _n(y + reach));
    final fill = 'fill="${_color(dot.color)}"';
    switch (dot.shape) {
      case DotShape.circle:
        return '<circle cx="${_n(x)}" cy="${_n(y)}" r="${_n(reach)}" $fill/>';
      case DotShape.square:
        final box = SceneBox(
          x - reach,
          y - reach,
          reach * 2,
          reach * 2,
          radius: outline.cornerRadius,
        );
        return '<rect ${_box(box)} $fill/>';
      case DotShape.diamond:
        return '<path d="M${_n(x)} ${top}L$right ${_n(y)}L${_n(x)} ${bottom}L$left ${_n(y)}Z" '
            '$fill/>';
      case DotShape.spark:
        final (west, east) = (_n(x - outline.waist), _n(x + outline.waist));
        final (north, south) = (_n(y - outline.waist), _n(y + outline.waist));
        return '<path d="M${_n(x)} ${top}Q$east $north $right ${_n(y)}'
            'Q$east $south ${_n(x)} ${bottom}Q$west $south $left ${_n(y)}'
            'Q$west $north ${_n(x)} ${top}Z" $fill/>';
    }
  }

  static String _grain(StampScene scene, SceneBox code) {
    final outlines = '${_roundedPath(_paperBox(scene))}${_roundedPath(code)}';
    return '<g${_mask(scene)}><path d="$outlines" fill="url(#grain)" fill-rule="evenodd"/>'
        '<rect ${_box(code)} fill="url(#grain)" opacity="${DrawGrain.codeStrength}"/></g>';
  }

  static String _text(DrawText text) {
    final anchor = switch (text.align) {
      PrintAlign.left => 'start',
      PrintAlign.center => 'middle',
      PrintAlign.right => 'end',
    };
    final (:family, :weight, file: _) = typefaceOf(text.font);
    final words = onOneLine(text.text)
        .replaceAllMapped(RegExp('[&<>"\']'), (match) => _entities[match[0]]!);
    return '<text xml:space="preserve" x="${_n(text.at.x)}" y="${_n(text.at.y)}" '
        'text-anchor="$anchor" font-family="&quot;$family&quot;, sans-serif" '
        'font-weight="${weight.value}" font-size="${_n(text.size)}" fill="${_color(text.color)}">'
        '$words</text>';
  }

  /// Keeps the holes and rounded corners of the paper clear.
  static String _mask(StampScene scene) =>
      scene.paper.holes.isEmpty ? '' : ' mask="url(#perforation)"';

  static SceneBox _paperBox(StampScene scene) =>
      SceneBox(0, 0, scene.width, scene.height, radius: scene.paper.radius);

  static String _roundedPath(SceneBox box) {
    final radius = box.radius;
    final across = _n(box.width - radius * 2);
    final down = _n(box.height - radius * 2);
    String corner(int dx, int dy) =>
        'a${_n(radius)} ${_n(radius)} 0 0 1 ${_n(dx * radius)} ${_n(dy * radius)}';
    return 'M${_n(box.x + radius)} ${_n(box.y)}h$across${corner(1, 1)}v$down${corner(-1, 1)}'
        'h-$across${corner(-1, -1)}v-$down${corner(1, -1)}Z';
  }

  static String _box(SceneBox box) =>
      'x="${_n(box.x)}" y="${_n(box.y)}" width="${_n(box.width)}" height="${_n(box.height)}" '
      'rx="${_n(box.radius)}"';

  static String _color(int argb) => '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  /// Two decimals are finer than anyone can see, and keep the file small.
  static String _n(double value) {
    final hundredths = (value * 100).round();
    return hundredths % 100 == 0 ? '${hundredths ~/ 100}' : '${hundredths / 100}';
  }
}
