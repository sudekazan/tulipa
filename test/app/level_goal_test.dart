import 'package:flutter_test/flutter_test.dart';
import 'package:tulipa/app/backdrop.dart';
import 'package:tulipa/app/level_goal.dart';
import 'package:tulipa/game/motif.dart';

void main() {
  test('sıradaki motife kalan bölüm sayılır', () {
    expect(LevelGoal.at(1).levelsLeft, 5);
    expect(LevelGoal.at(1).fraction, 0);
    expect(LevelGoal.at(5).levelsLeft, 1);
    expect(LevelGoal.at(6).levelsLeft, 10);
    expect(LevelGoal.at(54).motifs, [Motif.burr]);
  });

  test('kazanınca hedef yaklaşır, son bölümde tamamlanır', () {
    expect(LevelGoal.afterWinning(1).levelsLeft, 4);
    expect(LevelGoal.afterWinning(5).levelsLeft, 0);
    expect(LevelGoal.afterWinning(5).fraction, 1);
    expect(LevelGoal.afterWinning(5).motifs, contains(Motif.carnation));
  });

  test('bütün motifler açılınca hedef yeni renktir', () {
    expect(LevelGoal.at(55).motifs, isEmpty);
    expect(LevelGoal.at(55).levelsLeft, 6);
    expect(LevelGoal.afterWinning(60).levelsLeft, 0);
    expect(Backdrop.forLevel(60), isNot(Backdrop.forLevel(61)));
    expect(Backdrop.forLevel(61), Backdrop.forLevel(70));
  });
}
