import 'motif.dart';

/// A tile and its place on the board.
///
/// [x] and [y] are the top left corner in half-tile steps. A tile takes up
/// [size] × [size] of these units. Higher [layer]s lie on top of lower ones.
class Tile {
  const Tile({
    required this.id,
    required this.layer,
    required this.x,
    required this.y,
    required this.motif,
  });

  factory Tile.fromJson(Map<String, dynamic> json) => Tile(
    id: json['id'] as int,
    layer: json['layer'] as int,
    x: json['x'] as int,
    y: json['y'] as int,
    motif: Motif.values.byName(json['motif'] as String),
  );

  static const size = 2;

  final int id;
  final int layer;
  final int x;
  final int y;
  final Motif motif;

  bool overlaps(Tile other) =>
      (x - other.x).abs() < size && (y - other.y).abs() < size;

  bool covers(Tile other) => layer > other.layer && overlaps(other);

  Tile copyWith({int? id, int? layer, int? x, int? y, Motif? motif}) => Tile(
    id: id ?? this.id,
    layer: layer ?? this.layer,
    x: x ?? this.x,
    y: y ?? this.y,
    motif: motif ?? this.motif,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'layer': layer,
    'x': x,
    'y': y,
    'motif': motif.name,
  };

  @override
  String toString() => 'Tile($id, ${motif.name}, layer $layer, $x, $y)';
}
