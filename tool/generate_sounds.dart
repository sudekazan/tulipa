import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

/// Makes every sound of the game from scratch, so no outside recording and no
/// licence is involved. Run on a Mac from the project folder:
/// `dart run tool/generate_sounds.dart`
///
/// The notes are plucked strings (Karplus–Strong) that sound like a kanun. The
/// music moves in the Uşşak makam, whose second step lies between two piano
/// keys.
const rate = 44100;
final random = Random(3);

/// Uşşak in cents above the tonic, one octave.
const scale = [0, 150, 300, 500, 700, 820, 1000];
const tonic = 220.0; // A3

double pitch(int step) {
  final octave = (step / scale.length).floor();
  final cents = scale[step - octave * scale.length] + 1200 * octave;
  return tonic * pow(2, cents / 1200);
}

class Track {
  Track(double seconds) : samples = Float64List((seconds * rate).round());

  final Float64List samples;

  void _add(int at, double value) {
    if (at < samples.length) samples[at] += value;
  }

  /// A plucked string. Higher [brightness] keeps more of the metal sound.
  void pluck(
    double at,
    double frequency, {
    double volume = 0.5,
    double seconds = 3,
    double brightness = 0.5,
  }) {
    // Each round averages neighbours, which softens the sound as it fades. It
    // also delays the wave a little, so the string is made shorter to match.
    final keep = 0.5 + brightness * 0.4;
    final delay = rate / frequency - (1 - keep);
    final length = delay.floor();
    final fraction = delay - length;
    final string = Float64List(length + 1);
    var smooth = 0.0;
    for (var i = 0; i < string.length; i++) {
      smooth +=
          (random.nextDouble() * 2 - 1 - smooth) * (0.25 + brightness * 0.6);
      string[i] = smooth;
    }
    final damping = pow(0.001, 1 / (frequency * seconds)).toDouble();
    final start = (at * rate).round();
    final total = (seconds * 1.1 * rate).round();
    var position = 0;
    var last = 0.0;
    for (var i = 0; i < total; i++) {
      final next = (position + 1) % string.length;
      final value = string[next] * (1 - fraction) + string[position] * fraction;
      string[position] = damping * (keep * value + (1 - keep) * last);
      last = value;
      position = next;
      final fadeOut = min(1.0, (total - i) / (0.1 * rate));
      _add(start + i, value * volume * fadeOut);
    }
  }

  /// A soft breath-like tone, for the ground under the melody.
  void breath(double at, double frequency, double seconds, double volume) {
    final start = (at * rate).round();
    final total = (seconds * rate).round();
    var phase = 0.0;
    var air = 0.0;
    for (var i = 0; i < total; i++) {
      final t = i / rate;
      final vibrato = 1 + 0.0025 * sin(2 * pi * 4.6 * t);
      phase += 2 * pi * frequency * vibrato / rate;
      air += (random.nextDouble() * 2 - 1 - air) * 0.08;
      final envelope = sin(pi * i / total);
      final tone = sin(phase) + 0.28 * sin(2 * phase) + 0.1 * sin(3 * phase);
      _add(start + i, (tone + air * 0.35) * envelope * volume);
    }
  }

  /// A short wooden knock.
  void knock(double frequency, double volume, {double at = 0}) {
    final start = (at * rate).round();
    for (var i = 0; i < 0.09 * rate; i++) {
      final t = i / rate;
      final attack = min(1.0, t / 0.001);
      _add(
        start + i,
        volume *
            attack *
            (sin(2 * pi * frequency * t) * exp(-t * 70) +
                0.5 * sin(2 * pi * frequency * 2.7 * t) * exp(-t * 130)),
      );
    }
  }

  /// A few quiet echoes, like a small stone room.
  void addRoom(double amount) {
    for (final (delay, gain) in [(0.043, 0.5), (0.071, 0.4), (0.113, 0.3)]) {
      final offset = (delay * rate).round();
      for (var i = offset; i < samples.length; i++) {
        samples[i] += samples[i - offset] * gain * amount;
      }
    }
  }

  void save(String path, {double peak = 0.8}) {
    final loudest = samples.fold(0.0, (m, s) => max(m, s.abs()));
    final data = ByteData(44 + samples.length * 2);
    void text(int at, String value) {
      for (var i = 0; i < value.length; i++) {
        data.setUint8(at + i, value.codeUnitAt(i));
      }
    }

    text(0, 'RIFF');
    data.setUint32(4, 36 + samples.length * 2, Endian.little);
    text(8, 'WAVEfmt ');
    data
      ..setUint32(16, 16, Endian.little)
      ..setUint16(20, 1, Endian.little)
      ..setUint16(22, 1, Endian.little)
      ..setUint32(24, rate, Endian.little)
      ..setUint32(28, rate * 2, Endian.little)
      ..setUint16(32, 2, Endian.little)
      ..setUint16(34, 16, Endian.little);
    text(36, 'data');
    data.setUint32(40, samples.length * 2, Endian.little);
    for (var i = 0; i < samples.length; i++) {
      final value = (samples[i] / loudest * peak * 32767).round();
      data.setInt16(44 + i * 2, value, Endian.little);
    }
    File(path).writeAsBytesSync(data.buffer.asUint8List());
  }
}

void main() {
  Track(0.12)
    ..knock(1150, 1)
    ..save('assets/audio/tile.wav', peak: 0.45);

  Track(1.1)
    ..pluck(0, pitch(7), seconds: 0.9, brightness: 0.8)
    ..pluck(0.07, pitch(9), seconds: 0.9, brightness: 0.8)
    ..pluck(0.14, pitch(11), seconds: 0.95, brightness: 0.8)
    ..addRoom(0.35)
    ..save('assets/audio/match.wav', peak: 0.6);

  // Tiles rattle into a pile and out again, as long as the shuffle on screen.
  // Its own random numbers leave the music as it is.
  final rattle = Random(8);
  final shuffle = Track(1.25);
  for (final (from, to, knocks) in [(0.05, 0.5, 15), (0.62, 1.08, 13)]) {
    for (var i = 0; i < knocks; i++) {
      shuffle.knock(
        850 + 750 * rattle.nextDouble(),
        0.35 + 0.65 * rattle.nextDouble(),
        at: from + (to - from) * (i + rattle.nextDouble()) / knocks,
      );
    }
  }
  shuffle
    ..addRoom(0.25)
    ..save('assets/audio/shuffle.wav', peak: 0.45);

  final win = Track(3.2);
  for (final (i, step) in [4, 7, 9, 11, 14, 16, 18].indexed) {
    win.pluck(i * 0.11, pitch(step), seconds: 1.8, brightness: 0.7);
  }
  win
    ..pluck(0.8, pitch(7), seconds: 2.2, volume: 0.6)
    ..pluck(0.8, pitch(14), seconds: 2.2, volume: 0.5)
    ..addRoom(0.45)
    ..save('assets/audio/win.wav', peak: 0.7);

  Track(1.8)
    ..pluck(0, pitch(3), seconds: 1.3, brightness: 0.25)
    ..pluck(0.22, pitch(1), seconds: 1.3, brightness: 0.25)
    ..pluck(0.46, pitch(0), seconds: 1.3, brightness: 0.2)
    ..addRoom(0.4)
    ..save('assets/audio/lose.wav', peak: 0.55);

  _music();
}

void _music() {
  // Each phrase is 8 beats: (beat, step). Rests leave room to breathe.
  const phrases = [
    [(0.0, 4), (1.5, 3), (2.0, 2), (3.0, 1), (4.0, 0)],
    [(0.0, 2), (1.0, 3), (2.0, 4), (3.5, 5), (4.0, 4)],
    [(0.0, 7), (1.0, 6), (1.5, 5), (2.0, 4), (3.5, 3), (4.0, 4)],
    [(0.0, 3), (1.0, 2), (2.0, 1), (2.5, 2), (3.0, 1), (4.0, 0)],
    [(0.0, 4), (1.0, 5), (1.5, 6), (2.0, 7), (4.0, 7), (5.5, 6)],
    [(0.0, 5), (1.0, 4), (2.0, 3), (3.0, 4), (4.0, 2), (5.5, 3)],
    [(0.0, 4), (1.5, 3), (2.0, 2), (3.0, 3), (3.5, 2), (4.0, 1)],
    [(0.0, 2), (1.0, 1), (2.0, 0), (4.0, 0)],
  ];
  const order = [0, 1, 2, 3, 4, 5, 6, 7, 0, 2, 5, 3];
  const ground = [0, 3, 0, 0, 3, 2, 4, 0, 0, 3, 2, 0];
  const beat = 0.92;
  const lead = 1.0;

  final track = Track(lead + order.length * 8 * beat + 4);
  for (final (i, phrase) in order.indexed) {
    final start = lead + i * 8 * beat;
    final base = pitch(ground[i]) / 2;
    track
      ..breath(start - 0.4, base, 8 * beat + 0.8, 0.05)
      ..pluck(start, base / 2, seconds: 5, volume: 0.4, brightness: 0.1)
      ..pluck(start + 4 * beat, base, seconds: 4, volume: 0.25, brightness: 0.2)
      ..pluck(start + 6 * beat, base * 1.5, seconds: 3, volume: 0.16);
    for (final (time, step) in phrases[phrase]) {
      final human = random.nextDouble() * 0.025;
      track.pluck(
        start + time * beat + human,
        pitch(step + 7),
        seconds: 3.2,
        volume: 0.36 + random.nextDouble() * 0.08,
        brightness: 0.45,
      );
    }
  }
  track.addRoom(0.5);

  final folder = Directory.systemTemp.createTempSync('tulipa');
  final wav = '${folder.path}/music.wav';
  track.save(wav, peak: 0.7);
  final result = Process.runSync('afconvert', [
    ...['-f', 'm4af', '-d', 'aac', '-b', '96000'],
    ...[wav, 'assets/audio/music.m4a'],
  ]);
  folder.deleteSync(recursive: true);
  if (result.exitCode != 0) throw StateError('${result.stderr}');
}
