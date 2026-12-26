import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small values kept on the phone.
class Store {
  Store(this._prefs);

  static Future<Store> open() async =>
      Store(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  int? readInt(String key) => _prefs.getInt(key);
  bool? readBool(String key) => _prefs.getBool(key);
  String? readString(String key) => _prefs.getString(key);

  /// Reads an object, or null when there is none or it cannot be understood.
  /// A damaged save must never keep the game from opening.
  T? readObject<T>(String key, T? Function(Map<String, dynamic>) parse) {
    final source = _prefs.getString(key);
    if (source == null) return null;
    try {
      return parse(jsonDecode(source) as Map<String, dynamic>);
    } catch (error) {
      debugPrint('Ignoring damaged "$key": $error');
      return null;
    }
  }

  Future<void> write(String key, Object? value) => switch (value) {
    null => _prefs.remove(key),
    final int value => _prefs.setInt(key, value),
    final bool value => _prefs.setBool(key, value),
    final String value => _prefs.setString(key, value),
    _ => _prefs.setString(key, jsonEncode(value)),
  };
}
