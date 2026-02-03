import 'package:flutter/services.dart';

class SoundService {
  static Future<void> playBeep() async {
    await SystemSound.play(SystemSoundType.click);
  }
}
