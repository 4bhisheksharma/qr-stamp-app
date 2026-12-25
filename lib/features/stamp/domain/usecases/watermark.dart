import 'package:qr_stamp/core/constants/app_info.dart';
import 'package:qr_stamp/features/stamp/domain/entities/stamp_scene.dart';

/// A tiny smiling stamp in a 24 by 24 box. The face is cut out, so the paper shows through.
const _notch = 'a1.25 1.25 0 0 0 ';
const _smilingStamp =
    'M2 2h3.125${_notch}2.5 0h3.125${_notch}2.5 0h3.125${_notch}2.5 0h3.125'
    'v3.125${_notch}0 2.5v3.125${_notch}0 2.5v3.125${_notch}0 2.5v3.125'
    'h-3.125$_notch-2.5 0h-3.125$_notch-2.5 0h-3.125$_notch-2.5 0h-3.125'
    'v-3.125${_notch}0-2.5v-3.125${_notch}0-2.5v-3.125${_notch}0-2.5Z'
    'M6.4 9.8a1.8 1.8 0 1 0 3.6 0a1.8 1.8 0 1 0-3.6 0Z'
    'M14 9.8a1.8 1.8 0 1 0 3.6 0a1.8 1.8 0 1 0-3.6 0Z'
    'M7.4 13.4a4.6 4.6 0 0 0 9.2 0Z';

const double _iconBox = 24;
const double _iconSize = 30;
const double _textSize = 14;

/// The maker's mark, in the bottom left corner of the paper.
List<DrawOp> watermarkOps({
  required double paperHeight,
  required double inset,
  required int color,
}) {
  final top = paperHeight - inset - _iconSize;
  return [
    DrawIcon(_smilingStamp, (x: inset, y: top), _iconSize / _iconBox, color),
    DrawText(
      AppInfo.name,
      (x: inset + _iconSize + 5, y: top + _iconSize / 2 + _textSize * 0.36),
      align: PrintAlign.left,
      font: PrintFont.price,
      size: _textSize,
      color: color,
    ),
  ];
}
