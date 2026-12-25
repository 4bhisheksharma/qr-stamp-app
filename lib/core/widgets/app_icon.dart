import 'package:flutter/widgets.dart';
import 'package:qr_stamp/core/graphics/svg_path.dart';

/// The line icons of the website, on a 24 by 24 grid.
enum AppIcons {
  undo('M8 5 4 9l4 4M4 9h10a5.5 5.5 0 0 1 0 11h-3'),
  redo('m16 5 4 4-4 4M20 9H10a5.5 5.5 0 0 0 0 11h3'),
  shuffle(
    'M3 7h3.5c5 0 6 10 11 10H21M3 17h3.5c1.6 0 2.8-1 3.8-2.4'
    'M13.7 9.4C14.7 8 15.9 7 17.5 7H21M18 4l3 3-3 3M18 14l3 3-3 3',
  ),
  reset('M4 12a8 8 0 1 0 2.6-5.9L4 8.5M4 4v4.5h4.5'),
  soundOn('M4 9.5v5h3.5L12 18.5v-13L7.5 9.5ZM15.5 9a4 4 0 0 1 0 6M18 6.5a7.5 7.5 0 0 1 0 11'),
  soundOff('M4 9.5v5h3.5L12 18.5v-13L7.5 9.5ZM16 9.5l5 5M21 9.5l-5 5'),
  help('M8.5 9a3.5 3.5 0 1 1 5.2 3.1c-1.1.6-1.7 1.3-1.7 2.6M12 18.5v.01'),
  plus('M12 5v14M5 12h14'),
  close('m6 6 12 12M18 6 6 18'),
  qr('M4 4h6v6H4ZM14 4h6v6h-6ZM4 14h6v6H4ZM14 14h2v2M20 14v2M14 20h2M20 20h-2v-2');

  const AppIcons(this._data);

  final String _data;
}

/// Draws an icon in the colour of the text around it.
class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {this.size = 18, super.key});

  final AppIcons icon;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _IconPainter(icon, DefaultTextStyle.of(context).style.color!),
  );
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.icon, this.color);

  static const double _grid = 24;
  static final _paths = <AppIcons, Path>{};

  final AppIcons icon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..scale(size.width / _grid)
    ..drawPath(
      _paths[icon] ??= parseSvgPath(icon._data),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.75
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

  @override
  bool shouldRepaint(_IconPainter old) => old.icon != icon || old.color != color;
}
