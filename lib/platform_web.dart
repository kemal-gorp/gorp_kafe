import 'dart:js_interop';

@JS('eval')
external JSAny? _jsEval(JSString code);

@JS('__gkfLsGet')
external JSString _gkfLsGet(JSString key);

@JS('__gkfLsSet')
external void _gkfLsSet(JSString key, JSString val);

@JS('__gkfHttpJson')
external JSPromise<JSString> _gkfHttpJson(
  JSString method,
  JSString path,
  JSString apiKey,
  JSString bodyJson,
);

class PlatformBridge {
  static bool _ready = false;

  static Future<void> preload() async => init();

  static void init() {
    if (_ready) return;
    try {
      _jsEval(_kBridgeJs.toJS);
      _ready = true;
    } catch (_) {}
  }

  static String storageGet(String key) {
    if (!_ready) init();
    try {
      return _gkfLsGet(key.toJS).toDart;
    } catch (_) {
      return '';
    }
  }

  static void storageSet(String key, String value) {
    if (!_ready) init();
    try {
      _gkfLsSet(key.toJS, value.toJS);
    } catch (_) {}
  }

  static Future<String> httpJson({
    required String method,
    required String path,
    required String apiKey,
    String bodyJson = '',
  }) async {
    if (!_ready) init();
    try {
      final JSString res = await _gkfHttpJson(
        method.toJS,
        path.toJS,
        apiKey.toJS,
        bodyJson.toJS,
      ).toDart;
      return res.toDart;
    } catch (_) {
      return '{"status":false,"offline":true}';
    }
  }
}

const String _kBridgeJs = r'''
(function(){
  if (window.__gkfHttpJson) return;

  window.__gkfLsGet = function(k) {
    try {
      var v = window.localStorage.getItem(k);
      return v === null || v === undefined ? '' : String(v);
    } catch (e) {
      return '';
    }
  };

  window.__gkfLsSet = function(k, v) {
    try {
      window.localStorage.setItem(k, String(v));
    } catch (e) {}
  };

  window.__gkfHttpJson = function(method, path, apiKey, bodyJson) {
    var host = (window.location && window.location.hostname) ? window.location.hostname : '';
    var base = (host === 'localhost' || host === '127.0.0.1') ? 'https://games.gorp.com.tr' : '';
    var opts = {
      method: method || 'GET',
      headers: {
        'Accept': 'application/json',
        'X-Gorp-Game-Key': apiKey
      }
    };
    if (method !== 'GET' && method !== 'HEAD' && bodyJson) {
      opts.headers['Content-Type'] = 'application/json';
      opts.body = bodyJson;
    }
    return fetch(base + path, opts)
      .then(function(r) { return r.text(); })
      .catch(function() { return '{"status":false,"offline":true}'; });
  };
})();
''';