class PlatformBridge {
  static final Map<String, String> _mem = <String, String>{};

  static Future<void> preload() async {}

  static void init() {}

  static String storageGet(String key) => _mem[key] ?? '';

  static void storageSet(String key, String value) {
    _mem[key] = value;
  }

  static Future<String> httpJson({
    required String method,
    required String path,
    required String apiKey,
    String bodyJson = '',
  }) async {
    return '{"status":false,"offline":true}';
  }
}