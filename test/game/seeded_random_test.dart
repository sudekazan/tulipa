import 'package:flutter_test/flutter_test.dart';
import 'package:tulipa/game/seeded_random.dart';

void main() {
  List<int> draw(int seed) {
    final random = SeededRandom(seed);
    return List.generate(5, (_) => random.nextInt(1000));
  }

  test('aynı tohum hep aynı sayıları verir', () {
    expect(draw(42), draw(42));
    expect(draw(42), isNot(draw(43)));
  });

  test('sayılar sınırın içinde kalır ve hepsi çıkabilir', () {
    final random = SeededRandom(7);
    final seen = {for (var i = 0; i < 500; i++) random.nextInt(6)};
    expect(seen, {0, 1, 2, 3, 4, 5});
  });

  // Published levels depend on this sequence. If this test breaks, every
  // generated level and daily puzzle changes for existing players.
  test('sayı dizisi sürümler arasında değişmez', () {
    expect(draw(1), [627, 2, 527, 981, 968]);
  });
}
