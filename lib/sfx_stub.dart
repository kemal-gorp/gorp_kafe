import 'package:flutter/services.dart';

class GorpSfx {
  static bool muted = false;

  static void init() {}

  static void play(String kind, {double a = 0, double b = 0}) {
    if (muted) return;
    if (kind == 'pickup' || kind == 'slide') {
      SystemSound.play(SystemSoundType.click);
    }
  }
}