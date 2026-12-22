import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class PlatformBridge {
  static final Map<String, String> _mem = <String, String>{};
  static SharedPreferences? _prefs;
  static bool _ready = false;

  static bool get _isFlutterTest =>
      Platform.environment.containsKey('FLUTTER_TEST');

  static Future<void> preload() async {
    if (_ready) return;
    _ready = true;
    if (_isFlutterTest) return;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      _prefs = prefs;
      for (final String k in prefs.getKeys()) {
        final Object? v = prefs.get(k);
        if (v != null) {
          _mem[k] = v.toString();
        }
      }
    } catch (_) {}
  }

  static void init() {
    if (!_ready && !_isFlutterTest) {
      unawaited(preload());
    }
  }

  static String storageGet(String key) => _mem[key] ?? '';

  static void storageSet(String key, String value) {
    _mem[key] = value;
    final SharedPreferences? p = _prefs;
    if (p != null && !_isFlutterTest) {
      unawaited(p.setString(key, value));
    }
  }

  static Future<String> httpJson({
    required String method,
    required String path,
    required String apiKey,
    String bodyJson = '',
  }) async {
    if (_isFlutterTest) {
      return '{"status":false,"offline":true}';
    }
    final HttpClient client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final Uri uri = Uri.parse('https://games.gorp.com.tr$path');
      final String upper = method.toUpperCase();
      final HttpClientRequest req = await client.openUrl(upper, uri);
      req.headers.set('Accept', 'application/json');
      req.headers.set('X-Gorp-Game-Key', apiKey);
      if (upper != 'GET' && upper != 'HEAD' && bodyJson.isNotEmpty) {
        final List<int> bytes = utf8.encode(bodyJson);
        req.headers.contentType = ContentType.json;
        req.contentLength = bytes.length;
        req.add(bytes);
      }
      final HttpClientResponse resp =
          await req.close().timeout(const Duration(seconds: 12));
      return await resp.transform(utf8.decoder).join();
    } catch (_) {
      return '{"status":false,"offline":true}';
    } finally {
      client.close(force: false);
    }
  }
}