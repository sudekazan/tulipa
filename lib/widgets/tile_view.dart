import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../game/motif.dart';
import 'motif_info.dart';

/// An ivory tile with a motif. Always laid out at [baseWidth] and scaled to the
/// space it gets, so it can change size smoothly while it moves.
class TileView extends StatelessWidget {
  const TileView({
    super.key,
    required this.motif,
    this.covered = false,
    this.glowing = false,
    this.asShadow = false,
  });

  static const baseWidth = 60.0;

  /// Height, with the visible lower edge, for a width of 1.
  static const aspect = 1.24;

  static const _lip = 4.0;
  static const _radius = BorderRadius.all(Radius.circular(9));

  final Motif motif;

  /// Another tile lies on top, so this one is darker.
  final bool covered;
  final bool glowing;

  /// Shows only the outline of the motif, for the collection.
  final bool asShadow;

  @override
  Widget build(BuildContext context) => FittedBox(
    child: SizedBox(
      width: baseWidth,
      height: baseWidth * aspect,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0.75, 0.75, 0.75, _lip),
        child: _Glow(
          active: glowing,
          radius: _radius,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: AppColors.tileFace,
              borderRadius: _radius,
              border: Border.all(color: AppColors.tileEdge),
              boxShadow: const [
                BoxShadow(color: AppColors.tileEdge, offset: Offset(0, 3)),
              ],
            ),
            foregroundDecoration: BoxDecoration(
              color: covered ? const Color(0x80262F33) : Colors.transparent,
              borderRadius: _radius,
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Image.asset(
                  motif.asset,
                  key: ValueKey(motif),
                  width: 50,
                  height: 50,
                  color: asShadow ? AppColors.tileEdge : null,
                  filterQuality: FilterQuality.medium,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Makes a tile stand out with a thick golden frame while it swells gently. It
/// stays still when the phone asks for less motion.
class _Glow extends StatefulWidget {
  const _Glow({
    required this.active,
    required this.radius,
    required this.child,
  });

  final bool active;
  final BorderRadius radius;
  final Widget child;

  @override
  State<_Glow> createState() => _GlowState();
}

class _GlowState extends State<_Glow> with SingleTickerProviderStateMixin {
  static const _gold = Color(0xFFFFB31A);

  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(_Glow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) _update();
  }

  void _update() {
    if (widget.active && !MediaQuery.disableAnimationsOf(context)) {
      _pulse.repeat(reverse: true, min: 0, max: 1);
    } else {
      _pulse.value = 1;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _pulse,
    child: widget.child,
    builder: (context, child) => Transform.scale(
      scale: widget.active ? 1.04 + 0.08 * _pulse.value : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: widget.radius,
          boxShadow: [
            if (widget.active)
              BoxShadow(
                color: _gold.withValues(alpha: 0.5 + 0.5 * _pulse.value),
                blurRadius: 12,
                spreadRadius: 3,
              ),
          ],
        ),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: widget.radius,
            border: widget.active ? Border.all(color: _gold, width: 4) : null,
          ),
          child: child,
        ),
      ),
    ),
  );
}
