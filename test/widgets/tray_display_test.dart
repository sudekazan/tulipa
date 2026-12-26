import 'package:flutter_test/flutter_test.dart';
import 'package:tulipa/game/game_state.dart';
import 'package:tulipa/game/motif.dart';
import 'package:tulipa/services/reminders.dart';
import 'package:tulipa/widgets/tray_display.dart';

import '../game/helpers.dart';

void main() {
  const a = Motif.tulip;
  const b = Motif.eye;

  test('üçüncü taş, silinmeden önce eşlerinin yanında görünür', () {
    var state = GameState.start(flatTiles([a, b, a, a, b, b]));
    final display = TrayDisplay(state);
    List<TrayEntry> pick(int id) {
      final before = state;
      state = state.pick(id);
      return display.update(before, state);
    }

    List<int> shown() => [for (final e in display.entries) e.tile.id];

    expect(pick(0), isEmpty);
    pick(1);
    pick(2);
    final match = pick(3);
    expect(shown(), [0, 2, 3, 1]);
    expect([for (final e in match) e.tile.id], [0, 2, 3]);

    // A fast tap before the match is gone.
    pick(4);
    expect(shown(), [0, 2, 3, 1, 4]);
    display.remove(match);
    expect(shown(), [1, 4]);
  });

  test('geri al ve devam et sonrası çubuk oyunla aynı olur', () {
    final lost = lostGame();
    final display = TrayDisplay(lost);
    final next = lost.continueGame();
    expect(display.update(lost, next), isEmpty);
    expect([for (final e in display.entries) e.tile.id], idsOf(next.tray));
  });

  group('Hatırlatma zamanları', () {
    test('günde en fazla bir, saat 19.00, bir hafta', () {
      final times = reminderTimes(DateTime(2027, 1, 28, 10), skipToday: false);
      expect(times, hasLength(7));
      expect(times.first, DateTime(2027, 1, 28, 19));
      expect(times.last, DateTime(2027, 2, 3, 19));
      expect({for (final t in times) t.day}, hasLength(7));
    });

    test('bugünün bulmacası bittiyse ya da saat geçtiyse yarından başlar', () {
      final done = reminderTimes(DateTime(2027, 1, 28, 10), skipToday: true);
      final late = reminderTimes(DateTime(2027, 1, 28, 20), skipToday: false);
      expect(done.first, DateTime(2027, 1, 29, 19));
      expect(late.first, DateTime(2027, 1, 29, 19));
    });
  });
}
