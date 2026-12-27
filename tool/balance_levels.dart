import 'dart:io';
import 'dart:isolate';

import 'package:tulipa/game/game_state.dart';
import 'package:tulipa/game/level_generator.dart';
import 'package:tulipa/game/level_spec.dart';
import 'package:tulipa/game/seeded_random.dart';
import 'package:tulipa/game/tile.dart';

/// Chooses a variant for each of the first 100 levels, so that they get harder
/// step by step. Run from the project folder:
///
/// `dart run tool/balance_levels.dart` prints how hard the levels are now.
/// `dart run tool/balance_levels.dart --write` chooses again. Run
/// `tool/generate_levels.dart` after that. Never do this after the release.
///
/// Hardness is how often a simple bot wins. People win more often; the bot is
/// only good for comparing levels with each other.
Future<void> main(List<String> arguments) async {
  final isWriting = arguments.contains('--write');
  const workers = 5;
  final results = [
    for (final part in await Future.wait([
      for (var worker = 0; worker < workers; worker++)
        Isolate.run(
          () => [
            for (var level = 1 + worker; level <= 100; level += workers)
              isWriting ? _choose(level) : _measure(level),
          ],
        ),
    ]))
      ...part,
  ]..sort((a, b) => a.level.compareTo(b.level));

  for (var i = 0; i < 100; i += 10) {
    stdout.writeln(
      [
        for (final r in results.skip(i).take(10))
          '${r.level}:${r.wins}(${_target(r.level)})',
      ].join('  '),
    );
  }
  if (!isWriting) return;
  final file = File('lib/game/level_variants.dart');
  file.writeAsStringSync(
    file.readAsStringSync().replaceFirst(
      RegExp(r'<int>\[[^\]]*\]'),
      '<int>[${[for (final r in results) r.variant].join(', ')}]',
    ),
  );
  Process.runSync('dart', ['format', file.path]);
}

typedef _Result = ({int level, int variant, int wins});

/// How many of 100 games the bot should win.
int _target(int level) {
  const points = [(6, 80), (10, 70), (30, 55), (50, 45), (70, 35), (100, 22)];
  if (level < 6) return 95;
  final next = points.indexWhere((p) => p.$1 >= level);
  final (toLevel, to) = points[next];
  final (fromLevel, from) = points[next == 0 ? 0 : next - 1];
  final usual = toLevel == fromLevel
      ? to
      : from + (to - from) * (level - fromLevel) ~/ (toLevel - fromLevel);
  return isHardLevel(level) ? usual ~/ 2 : usual;
}

_Result _measure(int level) =>
    (level: level, variant: 0, wins: _wins(generateLevel(level), 400));

_Result _choose(int level) {
  // The first levels are easy as they are.
  if (level < 6) {
    final wins = _wins(generateLevel(level, variant: 0), 400);
    return (level: level, variant: 0, wins: wins);
  }
  final target = _target(level);
  _Result? best;
  for (var variant = 0; variant < 150; variant++) {
    final tiles = generateLevel(level, variant: variant);
    if ((_wins(tiles, 60) - target).abs() > 9) continue;
    final wins = _wins(tiles, 400);
    if (best == null || (wins - target).abs() < (best.wins - target).abs()) {
      best = (level: level, variant: variant, wins: wins);
    }
    if ((wins - target).abs() <= 1) break;
  }
  return best!;
}

/// How many of 100 games the bot wins, found by playing [rounds] games.
int _wins(List<Tile> tiles, int rounds) {
  final random = SeededRandom(9);
  final covers = [
    for (final tile in tiles)
      [
        for (final (i, other) in tiles.indexed)
          if (tile.covers(other)) i,
      ],
  ];
  final coveredBy = List.filled(tiles.length, 0);
  for (final below in covers.expand((below) => below)) {
    coveredBy[below]++;
  }
  var wins = 0;
  for (var i = 0; i < rounds; i++) {
    if (_play(tiles, covers, [...coveredBy], random)) wins++;
  }
  return (wins * 100 / rounds).round();
}

/// Completes a match when it can, starts one that lies open when it cannot,
/// and never looks at covered tiles.
bool _play(
  List<Tile> tiles,
  List<List<int>> covers,
  List<int> coveredBy,
  SeededRandom random,
) {
  final open = [
    for (var i = 0; i < tiles.length; i++)
      if (coveredBy[i] == 0) i,
  ];
  final inTray = List.filled(32, 0);
  final inOpen = List.filled(32, 0);
  for (final i in open) {
    inOpen[tiles[i].motif.index]++;
  }
  var tray = 0;
  while (open.isNotEmpty) {
    var bestScore = -1;
    var best = <int>[];
    for (final i in open) {
      final motif = tiles[i].motif.index;
      final held = inTray[motif];
      final score = held == GameState.matchSize - 1
          ? 100
          : held + inOpen[motif] >= GameState.matchSize
          ? 50 + held
          : held * 10;
      if (score > bestScore) {
        bestScore = score;
        best = [i];
      } else if (score == bestScore) {
        best.add(i);
      }
    }
    final pick = best[random.nextInt(best.length)];
    final motif = tiles[pick].motif.index;
    open.remove(pick);
    inOpen[motif]--;
    for (final below in covers[pick]) {
      if (--coveredBy[below] == 0) {
        open.add(below);
        inOpen[tiles[below].motif.index]++;
      }
    }
    tray++;
    if (++inTray[motif] == GameState.matchSize) {
      inTray[motif] = 0;
      tray -= GameState.matchSize;
    }
    if (tray == GameState.trayCapacity) return false;
  }
  return true;
}
