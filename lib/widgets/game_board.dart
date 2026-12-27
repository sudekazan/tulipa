import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../app/backdrop.dart';
import '../app/game_controller.dart';
import '../game/game_state.dart';
import '../game/motif.dart';
import '../game/tile.dart';
import '../l10n/app_localizations.dart';
import 'motif_info.dart';
import 'shuffle_motion.dart';
import 'tile_view.dart';
import 'tray_display.dart';

/// The board, the tiles set aside and the tray.
///
/// All tiles live in one stack, so each one slides wherever it goes next.
class GameBoard extends StatefulWidget {
  const GameBoard({
    super.key,
    required this.controller,
    required this.onPick,
    this.onCoveredTap,
    this.onMatchLanded,
  });

  static const flyTime = Duration(milliseconds: 240);
  static const clearTime = Duration(milliseconds: 440);

  final GameController controller;
  final ValueChanged<int> onPick;

  /// Called when the player taps a tile that lies under another one.
  final VoidCallback? onCoveredTap;

  /// Called when the third tile of a match reaches the tray.
  final VoidCallback? onMatchLanded;

  @override
  State<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends State<GameBoard>
    with SingleTickerProviderStateMixin {
  late GameState _shown = widget.controller.state;
  late TrayDisplay _tray = TrayDisplay(_shown);
  final _timers = <Timer>{};

  /// How often each covered tile was tapped. Each tap shakes it once.
  final _coveredTaps = <int, int>{};

  late final _shuffle = AnimationController(
    vsync: this,
    duration: ShuffleMotion.duration,
    // The board stays readable for people who turned animations off.
    animationBehavior: AnimationBehavior.preserve,
  );
  int _shufflesShown = 0;

  /// The motifs from before the shuffle that is on the screen right now.
  Map<int, Motif> _motifsBefore = const {};

  @override
  void initState() {
    super.initState();
    _shufflesShown = widget.controller.shuffles;
    widget.controller.addListener(_update);
  }

  @override
  void didUpdateWidget(GameBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.removeListener(_update);
    widget.controller.addListener(_update);
    _cancelTimers();
    _endShuffle();
    _shufflesShown = widget.controller.shuffles;
    _shown = widget.controller.state;
    _tray = TrayDisplay(_shown);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_update);
    _cancelTimers();
    _shuffle.dispose();
    super.dispose();
  }

  void _cancelTimers() {
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
  }

  void _update() {
    final next = widget.controller.state;
    setState(() {
      if (identical(next, _shown)) return;
      if (widget.controller.shuffles != _shufflesShown) {
        _shufflesShown = widget.controller.shuffles;
        _startShuffle();
      }
      final match = _tray.update(_shown, next);
      _shown = next;
      if (match.isEmpty) return;
      _after(GameBoard.flyTime, () => widget.onMatchLanded?.call());
      _after(GameBoard.clearTime, () => setState(() => _tray.remove(match)));
    });
  }

  void _startShuffle() {
    _motifsBefore = {for (final tile in _shown.board) tile.id: tile.motif};
    _shuffle.forward(from: 0).whenComplete(() {
      if (mounted) setState(_endShuffle);
    });
  }

  void _endShuffle() {
    _motifsBefore = const {};
    _shuffle.reset();
  }

  void _tapCovered(int tileId) {
    setState(
      () => _coveredTaps.update(tileId, (n) => n + 1, ifAbsent: () => 1),
    );
    widget.onCoveredTap?.call();
  }

  void _after(Duration delay, VoidCallback action) {
    late final Timer timer;
    timer = Timer(delay, () {
      _timers.remove(timer);
      action();
    });
    _timers.add(timer);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final layout = _Layout(
        constraints.biggest,
        widget.controller.tiles,
        hasHold: _shown.hold.isNotEmpty,
      );
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fromRect(rect: layout.trayBox, child: const _TrayBox()),
          ..._tiles(context, layout),
        ],
      );
    },
  );

  List<Widget> _tiles(BuildContext context, _Layout layout) {
    final l10n = AppLocalizations.of(context);
    final glowing = widget.controller.glowingTileIds;
    final shuffling = _motifsBefore.isNotEmpty;
    final playing = _shown.status == GameStatus.playing;
    // Lower layers first, so that higher tiles are drawn over them. Nothing
    // lies on a glowing tile, so it can go last and show its whole frame.
    final board = [..._shown.board]
      ..sort((a, b) {
        final aGlows = glowing.contains(a.id);
        if (aGlows != glowing.contains(b.id)) return aGlows ? 1 : -1;
        final byLayer = a.layer.compareTo(b.layer);
        if (byLayer != 0) return byLayer;
        final byRow = a.y.compareTo(b.y);
        return byRow != 0 ? byRow : a.x.compareTo(b.x);
      });

    Widget place(
      Tile tile,
      Rect rect, {
      bool open = false,
      bool covered = false,
      bool clearing = false,
      bool inTray = false,
    }) {
      final before = _motifsBefore[tile.id];
      Widget face(Motif motif) => TileView(
        motif: motif,
        covered: covered,
        glowing: open && glowing.contains(tile.id),
      );
      return AnimatedPositioned.fromRect(
        key: ValueKey('tile-${tile.id}'),
        rect: rect,
        duration: GameBoard.flyTime,
        curve: Curves.easeOutCubic,
        // A tile on its way to the tray must not catch taps for those below it.
        child: IgnorePointer(
          // Nobody can aim at a tile that is being shuffled.
          ignoring: inTray || shuffling,
          child: Semantics(
            button: open,
            enabled: open,
            label: covered
                ? l10n.coveredTile(tile.motif.title(l10n))
                : tile.motif.title(l10n),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: open
                  ? () => widget.onPick(tile.id)
                  : covered && playing
                  ? () => _tapCovered(tile.id)
                  : null,
              child: _Shake(
                count: _coveredTaps[tile.id] ?? 0,
                child: _Vanish(
                  active: clearing,
                  child: before == null || inTray
                      ? face(tile.motif)
                      : ShuffleMotion(
                          animation: _shuffle,
                          seed: tile.id,
                          toCenter: layout.boardCenter - rect.center,
                          builder: (context, turned) =>
                              face(turned ? tile.motif : before),
                        ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return [
      for (final tile in board)
        if (_shown.isOpen(tile) case final open)
          place(
            tile,
            layout.onBoard(tile),
            open: open && playing,
            covered: !open,
          ),
      for (final (i, tile) in _shown.hold.indexed)
        place(tile, layout.inHold(i, _shown.hold.length), open: playing),
      for (final (i, entry) in _tray.entries.indexed)
        place(
          entry.tile,
          layout.inTray(i),
          clearing: entry.clearing,
          inTray: true,
        ),
    ];
  }
}

/// Where everything goes in the space there is.
class _Layout {
  _Layout(Size size, List<Tile> tiles, {required bool hasHold}) {
    const slots = GameState.trayCapacity;
    final trayWidth = min(size.width - 2 * _margin, 440.0);
    _slotWidth = (trayWidth - 2 * _trayPadding - (slots - 1) * _gap) / slots;
    final slotHeight = _slotWidth * TileView.aspect;
    trayBox = Rect.fromLTWH(
      (size.width - trayWidth) / 2,
      size.height - slotHeight - 2 * _trayPadding,
      trayWidth,
      slotHeight + 2 * _trayPadding,
    );
    _holdTop = trayBox.top - slotHeight - _gap * 2;
    _center = size.width / 2;

    final boardBottom = (hasHold ? _holdTop : trayBox.top) - _margin;
    final left = tiles.map((t) => t.x).reduce(min);
    final right = tiles.map((t) => t.x).reduce(max) + Tile.size;
    final top = tiles.map((t) => t.y).reduce(min);
    final bottom = tiles.map((t) => t.y).reduce(max) + Tile.size;
    final layers = tiles.map((t) => t.layer).reduce(max);
    final columns = (right - left) / Tile.size;
    final rows = (bottom - top) / Tile.size;
    _tileWidth = [
      _maxTileWidth,
      (size.width - 2 * _margin) / columns,
      (boardBottom - _margin) / (rows * TileView.aspect + layers * _lift),
    ].reduce(min);

    final height = _tileWidth * rows * TileView.aspect;
    final boardTop =
        (boardBottom + _margin - height + layers * _lift * _tileWidth) / 2;
    _origin = Offset(
      (size.width - _tileWidth * columns) / 2 - left * _tileWidth / Tile.size,
      boardTop - top * _tileWidth * TileView.aspect / Tile.size,
    );
    boardCenter = Offset(_center, boardTop + height / 2);
  }

  static const _margin = 10.0;
  static const _trayPadding = 7.0;
  static const _gap = 4.0;
  static const _maxTileWidth = 64.0;

  /// How much higher each layer is drawn, so that piles look like piles.
  static const _lift = 0.05;

  late final Rect trayBox;
  late final Offset boardCenter;
  late final double _slotWidth;
  late final double _holdTop;
  late final double _center;
  late final double _tileWidth;
  late final Offset _origin;

  Rect onBoard(Tile tile) => Rect.fromLTWH(
    _origin.dx + tile.x * _tileWidth / Tile.size,
    _origin.dy +
        tile.y * _tileWidth * TileView.aspect / Tile.size -
        tile.layer * _lift * _tileWidth,
    _tileWidth,
    _tileWidth * TileView.aspect,
  );

  Rect inTray(int index) => Rect.fromLTWH(
    trayBox.left +
        _trayPadding +
        // Fast taps can show more tiles than there are places for a moment.
        min(index, GameState.trayCapacity - 1) * (_slotWidth + _gap),
    trayBox.top + _trayPadding,
    _slotWidth,
    _slotWidth * TileView.aspect,
  );

  Rect inHold(int index, int count) => Rect.fromLTWH(
    _center + (index - count / 2) * (_slotWidth + _gap) + _gap / 2,
    _holdTop,
    _slotWidth,
    _slotWidth * TileView.aspect,
  );
}

class _TrayBox extends StatelessWidget {
  const _TrayBox();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Backdrop.of(context).tray,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Padding(
      padding: const EdgeInsets.all(_Layout._trayPadding),
      child: Row(
        spacing: _Layout._gap,
        children: [
          for (var i = 0; i < GameState.trayCapacity; i++)
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Backdrop.of(context).traySlot,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const SizedBox.expand(),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Shakes its child sideways each time [count] goes up.
class _Shake extends StatefulWidget {
  const _Shake({required this.count, required this.child});

  final int count;
  final Widget child;

  @override
  State<_Shake> createState() => _ShakeState();
}

class _ShakeState extends State<_Shake> with SingleTickerProviderStateMixin {
  late final _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
  );

  @override
  void didUpdateWidget(_Shake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.count > oldWidget.count) _shake.forward(from: 0);
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _shake,
    child: widget.child,
    builder: (context, child) => Transform.translate(
      offset: Offset(sin(_shake.value * 6 * pi) * 5 * (1 - _shake.value), 0),
      child: child,
    ),
  );
}

/// Lets a matched tile land, then swells and shrinks it away.
class _Vanish extends StatelessWidget {
  const _Vanish({required this.active, required this.child});

  final bool active;
  final Widget child;

  static final _scale = TweenSequence([
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 55),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.14), weight: 15),
    TweenSequenceItem(tween: Tween(begin: 1.14, end: 0.0), weight: 30),
  ]);

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(begin: 0.0, end: active ? 1.0 : 0.0),
    duration: active ? GameBoard.clearTime : Duration.zero,
    child: child,
    builder: (context, value, child) =>
        Transform.scale(scale: _scale.transform(value), child: child),
  );
}
