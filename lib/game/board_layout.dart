import 'seeded_random.dart';
import 'tile.dart';

/// The widest and tallest a board can be, in half-tile steps: 7 × 8 tiles.
/// Tiles stay big enough to tap on a small phone.
const maxBoardWidth = 14;
const maxBoardHeight = 16;

/// A place for a tile. Same units as [Tile].
typedef Spot = ({int layer, int x, int y});

/// Outlines a board can have.
///
/// [contains] gets a point with both coordinates from -1 to 1, where y grows
/// downwards. It only uses exact arithmetic, so every phone agrees.
enum BoardShape {
  rectangle(_rectangle),
  ellipse(_ellipse),
  diamond(_diamond),
  hexagon(_hexagon),
  cross(_cross),
  hourglass(_hourglass),
  butterfly(_butterfly),
  frame(_frame),
  mountain(_mountain),
  tulip(_tulip),
  heart(_heart),
  gate(_gate),
  xShape(_xShape),
  arch(_arch);

  const BoardShape(this.contains);

  final bool Function(double x, double y) contains;
}

bool _rectangle(double x, double y) => true;
bool _ellipse(double x, double y) => x * x + y * y <= 1.05;
bool _diamond(double x, double y) => x.abs() + y.abs() <= 1.1;
bool _hexagon(double x, double y) => x.abs() * 0.6 + y.abs() <= 1.05;
bool _cross(double x, double y) => x.abs() <= 0.45 || y.abs() <= 0.45;
bool _hourglass(double x, double y) => x.abs() <= 0.35 + 0.65 * y.abs();
bool _butterfly(double x, double y) => y.abs() <= 0.35 + 0.65 * x.abs();
bool _frame(double x, double y) => x.abs() >= 0.35 || y.abs() >= 0.35;
bool _mountain(double x, double y) => x.abs() <= 0.3 + 0.4 * (y + 1);
bool _tulip(double x, double y) => y < -0.3
    ? x.abs() <= 0.2 || x.abs() >= 0.5
    : x.abs() <= 1.2 - 0.75 * (y < 0 ? 0 : y);
bool _heart(double x, double y) =>
    y < -0.6 ? x.abs() >= 0.2 && x.abs() <= 0.8 : x.abs() + 0.9 * y <= 0.95;
bool _gate(double x, double y) => x.abs() >= 0.35 || y.abs() <= 0.35;
bool _xShape(double x, double y) => (x.abs() - y.abs()).abs() <= 0.5;
bool _arch(double x, double y) => y <= 0 || x.abs() >= 0.35;

/// Which places the upper layers fill first.
enum _Pile { middle, edges, scattered }

/// Lays out [count] tiles in exactly [layers] layers, mirrored left to right.
///
/// The bottom layer shows the whole [shape]. Layers above are shifted by half
/// a tile in turn, and each of their tiles rests on one below.
List<Spot> buildLayout(
  BoardShape shape,
  int count,
  int layers,
  SeededRandom random,
) {
  final pile = _Pile.values[random.nextInt(_Pile.values.length)];

  // Aim for a bottom layer that is a bit bigger than an even share.
  final wanted = count * 13 ~/ (layers * 10);
  final grids = [
    for (var columns = 3; columns * 2 <= maxBoardWidth; columns++)
      for (var rows = columns; rows <= columns + 1; rows++)
        if (rows * 2 <= maxBoardHeight)
          _spotsOn(shape, columns, rows, layer: 0),
  ];
  final order = [for (var i = 0; i < grids.length; i++) i]
    ..sort((a, b) {
      final byFit = (grids[a].length - wanted).abs().compareTo(
        (grids[b].length - wanted).abs(),
      );
      return byFit != 0 ? byFit : a.compareTo(b);
    });

  for (final i in order) {
    final columns = 3 + i ~/ 2;
    final rows = columns + i % 2;
    final spots = _stack(
      shape,
      columns,
      rows,
      base: grids[i],
      count: count,
      layers: layers,
      pile: pile,
      random: random,
    );
    if (spots != null) return spots;
  }
  throw StateError('${shape.name} has no room for $count tiles.');
}

/// Fills the layers from the bottom up, or returns null if they do not fit.
List<Spot>? _stack(
  BoardShape shape,
  int columns,
  int rows, {
  required List<Spot> base,
  required int count,
  required int layers,
  required _Pile pile,
  required SeededRandom random,
}) {
  final spots = [...base];
  var below = base;
  for (var layer = 1; layer < layers; layer++) {
    final left = count - spots.length;
    final layersLeft = layers - layer;
    if (left < layersLeft) return null;

    // Shares shrink towards the top: 4, 3, 2, 1 parts for four layers.
    final parts = layersLeft * (layersLeft + 1) ~/ 2;
    final share = layersLeft == 1
        ? left
        : (left * layersLeft / parts).round().clamp(1, left - layersLeft + 1);
    final supported = [
      for (final spot in _spotsOn(shape, columns, rows, layer: layer))
        if (below.any((other) => _overlap(spot, other))) spot,
    ];
    below = _choose(supported, share, columns * 2, rows * 2, pile, random);
    spots.addAll(below);
  }
  return spots.length == count ? spots : null;
}

/// Up to [count] of [spots], taken in mirrored pairs where possible.
List<Spot> _choose(
  List<Spot> spots,
  int count,
  int width,
  int height,
  _Pile pile,
  SeededRandom random,
) {
  Spot mirrored(Spot spot) =>
      (layer: spot.layer, x: width - Tile.size - spot.x, y: spot.y);
  // One side can lack support where the layer below is not symmetric.
  final available = spots.toSet();

  final ranked = <(int, Spot)>[];
  for (final spot in spots) {
    final twin = mirrored(spot);
    if (spot.x > twin.x && available.contains(twin)) continue;
    final dx = 2 * (spot.x + 1) - width;
    final dy = 2 * (spot.y + 1) - height;
    final distance = dx * dx + dy * dy;
    ranked.add((
      switch (pile) {
        _Pile.middle => distance + random.nextInt(40),
        _Pile.edges => -distance + random.nextInt(40),
        _Pile.scattered => random.nextInt(1000),
      },
      spot,
    ));
  }
  ranked.sort((a, b) {
    final byRank = a.$1.compareTo(b.$1);
    if (byRank != 0) return byRank;
    final byRow = a.$2.y.compareTo(b.$2.y);
    return byRow != 0 ? byRow : a.$2.x.compareTo(b.$2.x);
  });

  final chosen = <Spot>[];
  final skipped = <Spot>[];
  for (final (_, spot) in ranked) {
    final twin = mirrored(spot);
    final group = {spot, if (available.contains(twin)) twin};
    if (chosen.length + group.length <= count) {
      chosen.addAll(group);
    } else {
      skipped.addAll(group);
    }
  }
  // An odd tile that has no place on the middle line breaks the symmetry.
  chosen.addAll(skipped.take(count - chosen.length));
  return chosen;
}

/// Places on one layer of a [columns] × [rows] grid that lie in [shape].
List<Spot> _spotsOn(
  BoardShape shape,
  int columns,
  int rows, {
  required int layer,
}) {
  final shift = layer.isOdd ? 1 : 0;
  return [
    for (var y = shift; y + Tile.size <= rows * 2; y += Tile.size)
      for (var x = shift; x + Tile.size <= columns * 2; x += Tile.size)
        if (shape.contains((x + 1 - columns) / columns, (y + 1 - rows) / rows))
          (layer: layer, x: x, y: y),
  ];
}

bool _overlap(Spot a, Spot b) =>
    (a.x - b.x).abs() < Tile.size && (a.y - b.y).abs() < Tile.size;
