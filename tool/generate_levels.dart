import 'dart:io';

import 'package:tulipa/game/level_generator.dart';
import 'package:tulipa/game/level_pack.dart';

/// Writes the levels that ship with the app. Run from the project folder:
/// `dart run tool/generate_levels.dart`
void main() {
  final pack = LevelPack([
    for (var level = 1; level <= 100; level++) generateLevel(level),
  ]);
  File('assets/levels/levels.json').writeAsStringSync(pack.encode());
  stdout.writeln('${pack.length} levels written.');
}
