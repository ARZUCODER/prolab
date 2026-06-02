import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

enum SoundEffect {
  buttonClick,
  optionSelect,
  testStart,
  testComplete,
}

class AudioService {
  static final AudioPlayer _player = AudioPlayer();
  static bool _isSoundEnabled = true;

  static const String _clickPath = 'sounds/answer_click.mp3';

  static Future<void> init() async {
    await _player.setReleaseMode(ReleaseMode.stop);
    try {
      final cache = AudioCache(prefix: 'assets/');
      await cache.load(_clickPath);
    } catch (e) {
      debugPrint("Audio Keshlanmadi: $e");
    }
  }

  static void toggleSound(bool isEnabled) {
    _isSoundEnabled = isEnabled;
  }

  static bool get isSoundEnabled => _isSoundEnabled;

  static Future<void> play(SoundEffect effect) async {
    if (!_isSoundEnabled) return;

    String soundPath = _clickPath;

    try {
      if (_player.state == PlayerState.playing) {
        await _player.stop();
      }

      await _player.play(
        AssetSource(soundPath),
        mode: PlayerMode.lowLatency,
      );
    } catch (e) {
      if (kDebugMode) {
        print("Ovoz chiqarishda xato: $e");
      }
    }
  }
}