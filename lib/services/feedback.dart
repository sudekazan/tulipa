import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../app/settings.dart';

enum GameEvent { tile, match, shuffle, win, lose }

/// Sound, music and vibration, as far as the settings allow them.
abstract class GameFeedback {
  void play(GameEvent event);

  /// Silences the music while an ad plays its own sound.
  void setAdVisible(bool visible);
}

class DeviceFeedback implements GameFeedback {
  DeviceFeedback(this._settings);

  static const _musicVolume = 0.35;

  final Settings _settings;
  final _music = AudioPlayer(playerId: 'music');
  final _effects = <GameEvent, AudioPool>{};
  late final AppLifecycleListener _lifecycle;
  bool _adVisible = false;
  bool _inForeground = true;

  /// The game stays playable when the phone cannot play sounds.
  Future<void> start() async {
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _inForeground = state == AppLifecycleState.resumed;
        _updateMusic();
      },
    );
    try {
      // Respect the silent switch and leave the player's own music on.
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
          android: const AudioContextAndroid(
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.none,
          ),
        ),
      );
      for (final event in GameEvent.values) {
        _effects[event] = await AudioPool.createFromAsset(
          path: 'audio/${event.name}.wav',
          maxPlayers: event == GameEvent.tile ? 4 : 2,
        );
      }
      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.setVolume(_musicVolume);
      await _music.setSource(AssetSource('audio/music.m4a'));
    } catch (error) {
      debugPrint('Sound is not available: $error');
    }
    _settings.addListener(_updateMusic);
    _updateMusic();
  }

  @override
  void play(GameEvent event) {
    if (_settings.sound) {
      _effects[event]?.start().ignore();
    }
    if (_settings.vibration) {
      switch (event) {
        case GameEvent.tile:
          HapticFeedback.selectionClick();
        case GameEvent.match || GameEvent.shuffle:
          HapticFeedback.mediumImpact();
        case GameEvent.win:
          HapticFeedback.heavyImpact();
        case GameEvent.lose:
          HapticFeedback.lightImpact();
      }
    }
  }

  @override
  void setAdVisible(bool visible) {
    _adVisible = visible;
    _updateMusic();
  }

  void _updateMusic() {
    final on = _settings.music && _inForeground && !_adVisible;
    (on ? _music.resume() : _music.pause()).ignore();
  }

  void dispose() {
    _lifecycle.dispose();
    _settings.removeListener(_updateMusic);
    _music.dispose();
  }
}
