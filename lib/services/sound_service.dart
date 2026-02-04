import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';

class SoundService {
  static final AudioPlayer _player = AudioPlayer();

  static Future<void> playBeep() async {
    try {
      await _player.play(AssetSource('beep.mp3'));
    } catch (e) {
      print("Error play sound: $e");
    }
  }
}
