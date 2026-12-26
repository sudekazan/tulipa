import 'package:flutter/foundation.dart';

import 'store.dart';

/// What the player can switch on and off.
class Settings extends ChangeNotifier {
  Settings(this._store)
    : _music = _store.readBool(_musicKey) ?? true,
      _sound = _store.readBool(_soundKey) ?? true,
      _vibration = _store.readBool(_vibrationKey) ?? true,
      _reminder = _store.readBool(_reminderKey) ?? false,
      _languageCode = _store.readString(_languageKey);

  static const _musicKey = 'music';
  static const _soundKey = 'sound';
  static const _vibrationKey = 'vibration';
  static const _reminderKey = 'reminder';
  static const _languageKey = 'language';

  final Store _store;

  bool _music;
  bool get music => _music;
  set music(bool value) => _set(_musicKey, _music = value);

  bool _sound;
  bool get sound => _sound;
  set sound(bool value) => _set(_soundKey, _sound = value);

  bool _vibration;
  bool get vibration => _vibration;
  set vibration(bool value) => _set(_vibrationKey, _vibration = value);

  /// The daily reminder. Off until the player asks for it.
  bool _reminder;
  bool get reminder => _reminder;
  set reminder(bool value) => _set(_reminderKey, _reminder = value);

  /// `en`, `tr` or null to follow the phone.
  String? _languageCode;
  String? get languageCode => _languageCode;
  set languageCode(String? value) => _set(_languageKey, _languageCode = value);

  void _set(String key, Object? value) {
    _store.write(key, value);
    notifyListeners();
  }
}
