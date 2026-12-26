import 'dart:convert';

import 'level_generator.dart';
import 'motif.dart';
import 'tile.dart';

/// The levels that ship with the app. Later ones are generated when needed.
class LevelPack {
  LevelPack(List<List<Tile>> levels) : _levels = List.unmodifiable(levels);

  /// Reads the text made by [encode].
  factory LevelPack.decode(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final motifs = [
      for (final name in json['motifs'] as List)
        Motif.values.byName(name as String),
    ];
    return LevelPack([
      for (final level in json['levels'] as List)
        [
          for (final (id, tile) in (level as List).indexed)
            if (tile case [
              final int layer,
              final int x,
              final int y,
              final int motif,
            ])
              Tile(id: id, layer: layer, x: x, y: y, motif: motifs[motif])
            else
              throw FormatException('Bad tile', tile),
        ],
    ]);
  }

  final List<List<Tile>> _levels;

  int get length => _levels.length;

  /// The tiles of [level], counted from 1.
  List<Tile> tilesFor(int level) =>
      level <= length ? _levels[level - 1] : generateLevel(level);

  /// One line per level. A tile is `[layer, x, y, motif]`, its id is its place
  /// in the list and its motif is an index into `motifs`.
  String encode() {
    final names = jsonEncode([for (final motif in Motif.values) motif.name]);
    final levels = [
      for (final level in _levels)
        jsonEncode([
          for (final tile in level)
            [tile.layer, tile.x, tile.y, tile.motif.index],
        ]),
    ];
    return '{"motifs":$names,\n"levels":[\n${levels.join(',\n')}\n]}\n';
  }
}
