import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';

class AudioService {
  AudioService._privateConstructor();

  static final AudioService instance = AudioService._privateConstructor();

  bool _initialized = false;
  double bgmVolume = 0.3;

  Future<void> init() async {
    if (_initialized) return;

    try {
      // Preload bgm and sfx to reduce latency on first play
      await FlameAudio.audioCache.loadAll([
        'bgm.mp3',
        'correct.wav',
        'wrong.mp3',
        'game_over.wav',
        'level-completed.mp3',
      ]);
    } catch (e) {
      debugPrint('AudioService.init preload error: $e');
    }

    _initialized = true;
  }

  void playBgm() {
    try {
      FlameAudio.bgm.play('bgm.mp3');
      FlameAudio.bgm.audioPlayer.setVolume(bgmVolume);
    } catch (e) {
      debugPrint('AudioService.playBgm error: $e');
    }
  }

  void stopBgm() {
    try {
      FlameAudio.bgm.stop();
    } catch (e) {
      debugPrint('AudioService.stopBgm error: $e');
    }
  }

  void setBgmVolume(double volume) {
    bgmVolume = volume;
    if (FlameAudio.bgm.isPlaying) {
      FlameAudio.bgm.audioPlayer.setVolume(volume);
    }
  }

  void playCorrect({double volume = 1.0}) {
    try {
      FlameAudio.play('correct.wav', volume: volume);
    } catch (e) {
      debugPrint('AudioService.playCorrect error: $e');
    }
  }

  void playWrong({double volume = 1.0}) {
    try {
      FlameAudio.play('wrong.mp3', volume: volume);
    } catch (e) {
      debugPrint('AudioService.playWrong error: $e');
    }
  }

  void playGameOver({double volume = 1.0}) {
    try {
      FlameAudio.play('game_over.wav', volume: volume);
    } catch (e) {
      debugPrint('AudioService.playGameOver error: $e');
    }
  }

  void playLevelCompleted({double volume = 1.0}) {
    try {
      FlameAudio.play('level-completed.mp3', volume: volume);
    } catch (e) {
      debugPrint('AudioService.playLevelCompleted error: $e');
    }
  }
}
