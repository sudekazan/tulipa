import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Tulip petals that fall once over the screen.
class Celebration extends StatelessWidget {
  const Celebration({super.key, this.isGrand = false});

  /// Twice as many petals, half of them golden, after a hard level.
  final bool isGrand;

  static const duration = Duration(milliseconds: 1700);

  static const _colors = [
    Color(0xFFD63E28),
    Color(0xFF17A2A8),
    Color(0xFFFFFAEE),
    Color(0xFF2B8757),
    Color(0xFFDB9A2A),
  ];

  static const _gold = Color(0xFFFFC43D);

  static final _petals = _makePetals(46);
  static final _grandPetals = _makePetals(110, everySecond: _gold);

  static List<_Petal> _makePetals(int count, {Color? everySecond}) => [
    for (var i = 0, random = Random(7); i < count; i++)
      (
        x: random.nextDouble(),
        delay: random.nextDouble() * 0.35,
        drift: random.nextDouble() * 0.2 - 0.1,
        turns: random.nextDouble() * 3,
        size: 9 + random.nextDouble() * 9,
        color: everySecond != null && i.isOdd
            ? everySecond
            : _colors[i % _colors.length],
      ),
  ];

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return const SizedBox();
    return IgnorePointer(
      child: TweenAnimationBuilder(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: duration,
        builder: (context, value, _) => CustomPaint(
          size: Size.infinite,
          painter: _PetalPainter(value, isGrand ? _grandPetals : _petals),
        ),
      ),
    );
  }
}

typedef _Petal = ({
  double x,
  double delay,
  double drift,
  double turns,
  double size,
  Color color,
});

class _PetalPainter extends CustomPainter {
  const _PetalPainter(this.time, this.petals);

  final double time;
  final List<_Petal> petals;

  @override
  void paint(Canvas canvas, Size size) {
    for (final petal in petals) {
      final t = ((time - petal.delay) / 0.65).clamp(0.0, 1.0);
      if (t == 0 || t == 1) continue;
      final r = petal.size;
      canvas
        ..save()
        ..translate(
          (petal.x + petal.drift * t) * size.width,
          (t * 1.15 - 0.08) * size.height,
        )
        ..rotate(petal.turns * 2 * pi * t)
        ..drawPath(
          Path()
            ..moveTo(0, -r)
            ..quadraticBezierTo(r * 0.8, 0, 0, r)
            ..quadraticBezierTo(-r * 0.8, 0, 0, -r),
          Paint()..color = petal.color,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_PetalPainter oldDelegate) => oldDelegate.time != time;
}
