import 'dart:math';
import 'dart:ui';

/// Where to put a card so that it covers as little of [target] as it can: to its right, to its
/// left, above it or below it. The card always stays [gap] away from the edges of [window].
Offset placeBeside(Rect target, Size card, Rect window, double gap) {
  final centerX = target.center.dx - card.width / 2;
  final centerY = target.center.dy - card.height / 2;
  final room = Rect.fromLTRB(
    window.left + gap,
    window.top + gap,
    window.right - gap - card.width,
    window.bottom - gap - card.height,
  );
  // Too large a card keeps its start in view.
  final spots =
      [
        Offset(target.right + gap, centerY),
        Offset(target.left - gap - card.width, centerY),
        Offset(centerX, target.top - gap - card.height),
        Offset(centerX, target.bottom + gap),
      ].map(
        (spot) => Offset(
          max(room.left, min(spot.dx, room.right)),
          max(room.top, min(spot.dy, room.bottom)),
        ),
      );

  double covered(Offset spot) {
    final shared = (spot & card).intersect(target);
    return max(0, shared.width) * max(0, shared.height);
  }

  return spots.reduce((best, spot) => covered(spot) < covered(best) ? spot : best);
}
