/// A small random number generator (mulberry32) that gives the same numbers
/// for the same seed on every phone and in every app version.
///
/// `dart:math` does not promise that, and levels depend on it.
class SeededRandom {
  SeededRandom(int seed) : _state = seed & _mask;

  static const _mask = 0xFFFFFFFF;

  int _state;

  /// A whole number from 0 up to, but not including, [max].
  int nextInt(int max) {
    RangeError.checkValueInInterval(max, 1, _mask, 'max');
    return _next() * max >> 32;
  }

  int _next() {
    _state = (_state + 0x6D2B79F5) & _mask;
    var t = _state;
    t = ((t ^ (t >> 15)) * (t | 1)) & _mask;
    t ^= (t + (((t ^ (t >> 7)) * (t | 61)) & _mask)) & _mask;
    return (t ^ (t >> 14)) & _mask;
  }
}
