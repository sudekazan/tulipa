import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Moves one tile through a shuffle: it swirls into a pile in the middle, turns
/// over there and swirls back out to its place.
///
/// When the phone asks for less motion the tile only fades out and in.
class ShuffleMotion extends StatelessWidget {
  const ShuffleMotion({
    super.key,
    required this.animation,
    required this.seed,
    required this.toCenter,
    required this.builder,
  });

  static const duration = Duration(milliseconds: 1100);

  final Animation<double> animation;

  /// Makes each tile start and tilt a little differently.
  final int seed;

  /// The way from the tile's place to the middle of the board.
  final Offset toCenter;

  /// Builds the tile. It has been turned over when `turned` is true.
  final Widget Function(BuildContext context, bool turned) builder;

  static const _latestStart = 0.12;
  static const _gathered = 0.42;
  static const _leaving = 0.58;

  /// The swirl ends before the tiles are far apart again, so that a tall board
  /// does not swing over the sides of the screen.
  static const _swirl = Interval(0.15, 0.78, curve: Curves.easeInOutCubic);

  /// How much of the distance to the middle a tile covers.
  static const _pull = 0.78;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final start = _latestStart * (seed * 37 % 10) / 9;
    final tilt = (seed * 53 % 11) / 10 - 0.5;
    // Built once each, so that only the movement is worked out every frame.
    final before = RepaintBoundary(child: builder(context, false));
    final after = RepaintBoundary(child: builder(context, true));

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final value = animation.value;
        if (still) {
          return Opacity(
            opacity: (2 * value - 1).abs(),
            child: value < 0.5 ? before : after,
          );
        }
        final t = ((value - start) / (1 - _latestStart)).clamp(0.0, 1.0);
        final gather = t < _gathered
            ? Curves.easeInOutCubic.transform(t / _gathered)
            : t < _leaving
            ? 1.0
            : 1 -
                  Curves.easeInOutCubic.transform(
                    (t - _leaving) / (1 - _leaving),
                  );
        final turn = ((t - _gathered) / (_leaving - _gathered)).clamp(0.0, 1.0);
        final angle = 2 * pi * _swirl.transform(t);

        final home = -toCenter;
        final swirled = Offset(
          home.dx * cos(angle) - home.dy * sin(angle),
          home.dx * sin(angle) + home.dy * cos(angle),
        );
        final offset = toCenter + swirled * (1 - _pull * gather);
        final scale = 1 - 0.08 * gather;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.translationValues(offset.dx, offset.dy, 0)
            ..rotateZ(tilt * gather)
            ..scaleByDouble(scale * cos(pi * turn).abs(), scale, 1, 1),
          child: turn < 0.5 ? before : after,
        );
      },
    );
  }
}
