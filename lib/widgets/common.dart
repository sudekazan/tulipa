import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../app/backdrop.dart';
import '../app/theme.dart';
import '../game/motif.dart';
import '../l10n/app_localizations.dart';
import 'motif_info.dart';
import 'tile_view.dart';

/// The coloured background with faint eight-pointed stars.
class PatternBackground extends StatelessWidget {
  const PatternBackground({
    super.key,
    this.backdrop = Backdrop.blue,
    required this.child,
  });

  final Backdrop backdrop;
  final Widget child;

  @override
  Widget build(BuildContext context) => BackdropScope(
    backdrop: backdrop,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 600),
      color: backdrop.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const RepaintBoundary(child: CustomPaint(painter: _StarPainter())),
          child,
        ],
      ),
    ),
  );
}

class _StarPainter extends CustomPainter {
  const _StarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x1AB4DCE0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    const step = 64.0;
    var odd = false;
    for (var y = step / 4; y < size.height + step; y += step * 0.75) {
      for (var x = odd ? step / 2 : 0.0; x < size.width + step; x += step) {
        for (final angle in [0.0, pi / 4]) {
          canvas
            ..save()
            ..translate(x, y)
            ..rotate(angle)
            ..drawRect(
              Rect.fromCenter(center: Offset.zero, width: 22, height: 22),
              paint,
            )
            ..restore();
        }
      }
      odd = !odd;
    }
  }

  @override
  bool shouldRepaint(_StarPainter oldDelegate) => false;
}

/// A rounded button with an optional second line.
class GameButton extends StatelessWidget {
  const GameButton({
    super.key,
    required this.label,
    this.detail,
    required this.onPressed,
    this.color = AppColors.tileFace,
    this.textColor = AppColors.ink,
    this.fontSize = 17,
  }) : showsPlayIcon = false;

  /// The red button for the main thing to do on a screen.
  const GameButton.primary({
    super.key,
    required this.label,
    this.detail,
    required this.onPressed,
    this.fontSize = 19,
  }) : color = AppColors.brand,
       textColor = AppColors.tileFace,
       showsPlayIcon = false;

  /// The yellow button that opens a rewarded ad.
  const GameButton.reward({
    super.key,
    required this.label,
    required this.detail,
    required this.showsPlayIcon,
    required this.onPressed,
    this.fontSize = 17,
  }) : color = AppColors.reward,
       textColor = AppColors.ink;

  final String label;
  final String? detail;
  final VoidCallback? onPressed;
  final Color color;
  final Color textColor;
  final double fontSize;

  /// A small play sign before [detail]: pressing the button starts an ad.
  final bool showsPlayIcon;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: color,
      foregroundColor: textColor,
      disabledBackgroundColor: color.withValues(alpha: 0.45),
      disabledForegroundColor: textColor.withValues(alpha: 0.7),
      minimumSize: const Size(48, 56),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              height: 1.25,
            ),
          ),
        ),
        if (detail case final detail?)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                if (showsPlayIcon)
                  const Icon(Icons.play_arrow_rounded, size: 16),
                Text(
                  detail,
                  maxLines: 1,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

/// The ivory card used for results, the pause menu and new motifs.
class GameCard extends StatelessWidget {
  const GameCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Material(
          color: AppColors.tileFace,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    ),
  );
}

class CardTitle extends StatelessWidget {
  const CardTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: AppText.title.copyWith(fontSize: 28, color: AppColors.brand),
  );
}

class CardText extends StatelessWidget {
  const CardText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: const TextStyle(fontSize: 15, color: AppColors.inkSoft),
  );
}

/// A setting that can be switched on and off.
class SettingSwitch extends StatelessWidget {
  const SettingSwitch(
    this.label, {
    super.key,
    this.info,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String? info;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile.adaptive(
    title: Text(label),
    subtitle: info == null ? null : Text(info!),
    value: value,
    activeTrackColor: AppColors.background,
    onChanged: onChanged,
  );
}

/// The top bar of the collection, settings and privacy screens.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 4, 52, 8),
    child: Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          tooltip: AppLocalizations.of(context).back,
          iconSize: 26,
          color: Colors.white,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: AppText.title.copyWith(fontSize: 24, color: Colors.white),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Shows motifs the player has just unlocked, with their names and meanings.
Future<void> showNewMotifs(
  BuildContext context,
  List<Motif> motifs, {
  required String title,
}) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    final single = motifs.length == 1;
    return GameCard(
      children: [
        CardTitle(title),
        const SizedBox(height: 18),
        for (final motif in motifs)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: single
                ? Column(
                    children: [
                      SizedBox(width: 108, child: TileView(motif: motif)),
                      const SizedBox(height: 12),
                      _MotifText(motif, centered: true),
                    ],
                  )
                : Row(
                    children: [
                      SizedBox(width: 46, child: TileView(motif: motif)),
                      const SizedBox(width: 14),
                      Expanded(child: _MotifText(motif)),
                    ],
                  ),
          ),
        CardText(l10n.addedToCollection),
        const SizedBox(height: 16),
        GameButton.primary(
          label: l10n.goOn,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  },
);

class _MotifText extends StatelessWidget {
  const _MotifText(this.motif, {this.centered = false});

  final Motif motif;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final align = centered ? TextAlign.center : TextAlign.start;
    return Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          motif.title(l10n),
          textAlign: align,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
        Text(
          motif.meaning(l10n),
          textAlign: align,
          style: const TextStyle(fontSize: 13.5, color: AppColors.inkSoft),
        ),
      ],
    );
  }
}

/// Shows one motif of the collection with its story.
Future<void> showMotif(BuildContext context, Motif motif) => showDialog<void>(
  context: context,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    return GameCard(
      children: [
        Center(
          child: SizedBox(width: 140, child: TileView(motif: motif)),
        ),
        const SizedBox(height: 16),
        CardTitle(motif.title(l10n)),
        const SizedBox(height: 4),
        CardText(motif.meaning(l10n)),
        const SizedBox(height: 14),
        Text(
          motif.story(l10n),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: AppColors.ink),
        ),
        const SizedBox(height: 20),
        GameButton.primary(
          label: l10n.close,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  },
);
