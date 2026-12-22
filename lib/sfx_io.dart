import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';

class GorpSfx {
  static bool muted = false;
  static bool _ready = false;
  static bool _initializing = false;
  static final Map<String, String> _wavPaths = <String, String>{};
  static final List<AudioPlayer> _pool = <AudioPlayer>[];
  static int _poolCursor = 0;

  static bool get _isFlutterTest =>
      Platform.environment.containsKey('FLUTTER_TEST');

  static void init() {
    if (_ready || _initializing || _isFlutterTest) return;
    _initializing = true;
    unawaited(_prepareNativeAudio());
  }

  static Future<void> _prepareNativeAudio() async {
    try {
      final Directory dir = Directory('${Directory.systemTemp.path}/gorp_kafe_sfx_v1');
      if (!dir.existsSync()) {
        dir.createSync(recursive: true);
      }
      final Map<String, Uint8List> clips = <String, Uint8List>{
        'pickup': _synthSweep(0.065, 410, 640, 0.34, noiseMix: 0.0),
        'drop': _synthSweep(0.060, 285, 170, 0.30, noiseMix: 0.0),
        'slide': _synthSweep(0.050, 340, 410, 0.24, noiseMix: 0.14),
        'bump': _synthSweep(0.095, 175, 56, 0.52, noiseMix: 0.22),
        'merge2': _synthNotes(<double>[523.25, 659.25], 0.085, 0.36),
        'merge3': _synthNotes(<double>[587.33, 739.99, 880.0], 0.085, 0.40),
        'pop': _synthDustPop(),
        'victory': _synthNotes(<double>[523.25, 659.25, 783.99, 987.77, 1046.5], 0.095, 0.40),
      };

      for (final MapEntry<String, Uint8List> e in clips.entries) {
        final File f = File('${dir.path}/${e.key}.wav');
        if (!f.existsSync() || f.lengthSync() < 60) {
          await f.writeAsBytes(e.value, flush: true);
        }
        _wavPaths[e.key] = f.path;
      }

      for (int i = 0; i < 4; i++) {
        final AudioPlayer p = AudioPlayer();
        await p.setReleaseMode(ReleaseMode.stop);
        _pool.add(p);
      }
      _ready = true;
    } catch (_) {
    } finally {
      _initializing = false;
    }
  }

  static void play(String kind, {double a = 0, double b = 0}) {
    if (muted || _isFlutterTest) return;
    if (!_ready) {
      init();
      return;
    }
    String key = kind;
    if (kind == 'merge') {
      key = (a >= 3) ? 'merge3' : 'merge2';
    }
    final String? path = _wavPaths[key];
    if (path == null || _pool.isEmpty) return;

    final AudioPlayer player = _pool[_poolCursor % _pool.length];
    _poolCursor = (_poolCursor + 1) % _pool.length;
    unawaited(_firePlayer(player, path));
  }

  static Future<void> _firePlayer(AudioPlayer p, String path) async {
    try {
      await p.stop();
      await p.play(DeviceFileSource(path), volume: 0.85);
    } catch (_) {}
  }

  static Uint8List _encodeWav(List<double> samples, int sampleRate) {
    final int n = samples.length;
    final ByteData bd = ByteData(44 + n * 2);
    const List<int> riff = <int>[0x52, 0x49, 0x46, 0x46];
    const List<int> wave = <int>[0x57, 0x41, 0x56, 0x45];
    const List<int> fmt  = <int>[0x66, 0x6D, 0x74, 0x20];
    const List<int> data = <int>[0x64, 0x61, 0x74, 0x61];
    for (int i = 0; i < 4; i++) {
      bd.setUint8(i, riff[i]);
      bd.setUint8(8 + i, wave[i]);
      bd.setUint8(12 + i, fmt[i]);
      bd.setUint8(36 + i, data[i]);
    }
    bd.setUint32(4, 36 + n * 2, Endian.little);
    bd.setUint32(16, 16, Endian.little);
    bd.setUint16(20, 1, Endian.little);
    bd.setUint16(22, 1, Endian.little);
    bd.setUint32(24, sampleRate, Endian.little);
    bd.setUint32(28, sampleRate * 2, Endian.little);
    bd.setUint16(32, 2, Endian.little);
    bd.setUint16(34, 16, Endian.little);
    bd.setUint32(40, n * 2, Endian.little);

    for (int i = 0; i < n; i++) {
      final int pcm = (samples[i].clamp(-1.0, 1.0) * 32000).round().clamp(-32767, 32767);
      bd.setInt16(44 + i * 2, pcm, Endian.little);
    }
    return bd.buffer.asUint8List();
  }

  static Uint8List _synthSweep(
    double durSec,
    double f0,
    double f1,
    double amp, {
    required double noiseMix,
  }) {
    const int sr = 22050;
    final int total = (sr * durSec).round();
    final List<double> out = List<double>.filled(total, 0.0);
    final Random rng = Random(42);
    double phase = 0.0;
    for (int i = 0; i < total; i++) {
      final double t = i / total;
      final double freq = f0 + (f1 - f0) * t;
      phase += 2 * pi * freq / sr;
      final double env = (t < 0.12 ? (t / 0.12) : pow(1.0 - t, 1.7).toDouble());
      final double wave = sin(phase) * (1.0 - noiseMix) +
          (rng.nextDouble() * 2 - 1) * noiseMix;
      out[i] = wave * amp * env;
    }
    return _encodeWav(out, sr);
  }

  static Uint8List _synthNotes(List<double> notes, double noteDur, double amp) {
    const int sr = 22050;
    final int perNote = (sr * noteDur).round();
    final int tail = (sr * 0.12).round();
    final int total = notes.length * perNote + tail;
    final List<double> out = List<double>.filled(total, 0.0);
    for (int n = 0; n < notes.length; n++) {
      final int start = n * perNote;
      final int len = perNote + tail;
      final double freq = notes[n];
      for (int i = 0; i < len && (start + i) < total; i++) {
        final double t = i / len;
        final double env = (t < 0.08 ? (t / 0.08) : pow(1.0 - t, 1.8).toDouble());
        out[start + i] += sin(2 * pi * freq * i / sr) * amp * env;
      }
    }
    return _encodeWav(out, sr);
  }

  static Uint8List _synthDustPop() {
    const int sr = 22050;
    final int total = (sr * 0.42).round();
    final List<double> out = List<double>.filled(total, 0.0);
    final Random rng = Random(77);
    double lp = 0.0;
    double thumpPhase = 0.0;
    const List<double> sparkle = <double>[523.25, 659.25, 783.99, 1046.5];

    for (int i = 0; i < total; i++) {
      final double t = i / total;
      final double thumpFreq = 165.0 * pow(0.24, t).toDouble();
      thumpPhase += 2 * pi * thumpFreq / sr;
      final double thumpEnv = t < 0.45 ? pow(1.0 - t / 0.45, 2.0).toDouble() : 0.0;

      final double white = rng.nextDouble() * 2 - 1;
      lp = lp * 0.82 + white * 0.18;
      final double whooshEnv =
          (t < 0.06 ? (t / 0.06) : pow(1.0 - t, 1.5).toDouble());

      double chime = 0.0;
      for (int k = 0; k < sparkle.length; k++) {
        final double delay = 0.05 + k * 0.06;
        if (t >= delay) {
          final double ct = ((t - delay) / (1.0 - delay)).clamp(0.0, 1.0);
          chime += sin(2 * pi * sparkle[k] * i / sr) *
              pow(1.0 - ct, 2.2).toDouble() *
              0.14;
        }
      }
      out[i] = sin(thumpPhase) * 0.42 * thumpEnv + lp * 0.65 * whooshEnv + chime;
    }
    return _encodeWav(out, sr);
  }
}