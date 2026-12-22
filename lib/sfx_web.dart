import 'dart:js_interop';

@JS('eval')
external JSAny? _jsEval(JSString code);

@JS('__gkfPlay')
external void _gkfPlay(JSString kind, JSNumber a, JSNumber b);

class GorpSfx {
  static bool muted = false;
  static bool _ready = false;

  static void init() {
    if (_ready) return;
    try {
      _jsEval(_kWebAudioJs.toJS);
      _ready = true;
    } catch (_) {}
  }

  static void play(String kind, {double a = 0, double b = 0}) {
    if (muted) return;
    if (!_ready) init();
    try {
      _gkfPlay(kind.toJS, a.toJS, b.toJS);
    } catch (_) {}
  }
}

const String _kWebAudioJs = r'''
(function(){
  if (window.__gkfPlay) return;
  var ctx = null;
  var noiseBuf = null;

  function ensureCtx() {
    if (!ctx) {
      var AC = window.AudioContext || window.webkitAudioContext;
      if (!AC) return null;
      ctx = new AC();
      var len = Math.floor(ctx.sampleRate * 0.55);
      noiseBuf = ctx.createBuffer(1, len, ctx.sampleRate);
      var data = noiseBuf.getChannelData(0);
      for (var i = 0; i < len; i++) {
        data[i] = Math.random() * 2 - 1;
      }
    }
    if (ctx.state === 'suspended') {
      ctx.resume().catch(function(){});
    }
    return ctx;
  }

  function unlock() { ensureCtx(); }
  window.addEventListener('pointerdown', unlock, { passive: true });
  window.addEventListener('touchstart', unlock, { passive: true });
  window.addEventListener('mousedown', unlock, { passive: true });

  function tone(c, type, f0, f1, start, dur, peak) {
    var o = c.createOscillator();
    var g = c.createGain();
    o.type = type;
    o.frequency.setValueAtTime(Math.max(20, f0), start);
    if (f1 && f1 !== f0) {
      o.frequency.exponentialRampToValueAtTime(Math.max(20, f1), start + dur);
    }
    g.gain.setValueAtTime(0.0008, start);
    g.gain.linearRampToValueAtTime(peak, start + Math.min(0.012, dur * 0.25));
    g.gain.exponentialRampToValueAtTime(0.0008, start + dur);
    o.connect(g);
    g.connect(c.destination);
    o.start(start);
    o.stop(start + dur + 0.01);
  }

  function noiseBurst(c, freq, endFreq, q, start, dur, peak) {
    if (!noiseBuf) return;
    var src = c.createBufferSource();
    src.buffer = noiseBuf;
    var flt = c.createBiquadFilter();
    flt.type = 'bandpass';
    flt.frequency.setValueAtTime(freq, start);
    flt.frequency.exponentialRampToValueAtTime(Math.max(80, endFreq), start + dur);
    flt.Q.setValueAtTime(q, start);
    var g = c.createGain();
    g.gain.setValueAtTime(0.0008, start);
    g.gain.linearRampToValueAtTime(peak, start + 0.018);
    g.gain.exponentialRampToValueAtTime(0.0008, start + dur);
    src.connect(flt);
    flt.connect(g);
    g.connect(c.destination);
    src.start(start);
    src.stop(start + dur + 0.01);
  }

  window.__gkfPlay = function(kind, a, b) {
    try {
      var c = ensureCtx();
      if (!c) return;
      var t = c.currentTime;

      if (kind === 'pickup') {
        tone(c, 'sine', 410, 630, t, 0.055, 0.13);
        tone(c, 'triangle', 260, 380, t, 0.04, 0.07);
      } else if (kind === 'drop') {
        tone(c, 'triangle', 280, 175, t, 0.05, 0.10);
      } else if (kind === 'slide') {
        var stepPitch = 300 + Math.min(a || 0, 9) * 26;
        tone(c, 'triangle', stepPitch, stepPitch * 1.14, t, 0.042, 0.085);
        noiseBurst(c, 1550, 900, 2.6, t, 0.036, 0.045);
      } else if (kind === 'bump') {
        tone(c, 'triangle', 175, 58, t, 0.085, 0.22);
        tone(c, 'sine', 330, 105, t, 0.035, 0.13);
        noiseBurst(c, 520, 260, 1.8, t, 0.04, 0.07);
        if ((a || 0) >= 2) {
          tone(c, 'triangle', 155, 52, t + 0.078, 0.085, 0.20);
          tone(c, 'sine', 290, 95, t + 0.078, 0.035, 0.11);
        }
      } else if (kind === 'merge') {
        var mult = 1 + Math.min(b || 0, 7) * 0.035;
        tone(c, 'triangle', 250, 520, t, 0.038, 0.13);
        noiseBurst(c, 950, 480, 1.4, t, 0.11, 0.07);
        if ((a || 2) >= 3) {
          tone(c, 'sine', 587.33 * mult, 587.33 * mult, t + 0.015, 0.16, 0.15);
          tone(c, 'sine', 739.99 * mult, 739.99 * mult, t + 0.055, 0.18, 0.15);
          tone(c, 'sine', 880.00 * mult, 880.00 * mult, t + 0.095, 0.24, 0.17);
        } else {
          tone(c, 'sine', 523.25 * mult, 523.25 * mult, t + 0.015, 0.14, 0.14);
          tone(c, 'sine', 659.25 * mult, 659.25 * mult, t + 0.06, 0.19, 0.15);
        }
      } else if (kind === 'pop') {
        var cm = 1 + Math.min(a || 0, 7) * 0.04;
        // Derin patlama + yogun toz-duman firtinasi ugultusu + parilti
        tone(c, 'sine', 175, 38, t, 0.20, 0.28);
        tone(c, 'triangle', 130, 42, t + 0.01, 0.18, 0.18);
        noiseBurst(c, 380, 110, 0.65, t, 0.44, 0.26);
        noiseBurst(c, 1150, 320, 0.85, t + 0.02, 0.38, 0.20);
        noiseBurst(c, 680, 190, 0.75, t + 0.09, 0.36, 0.16);
        var notes = [523.25, 659.25, 783.99, 1046.50];
        for (var i = 0; i < notes.length; i++) {
          tone(c, 'sine', notes[i] * cm, notes[i] * cm, t + 0.03 + i * 0.028, 0.22, 0.095);
        }
      } else if (kind === 'victory') {
        var arp = [523.25, 659.25, 783.99, 987.77, 1046.50];
        for (var j = 0; j < arp.length; j++) {
          tone(c, 'sine', arp[j], arp[j], t + j * 0.075, 0.28, 0.16);
          tone(c, 'triangle', arp[j] * 2, arp[j] * 2, t + j * 0.075, 0.20, 0.05);
        }
      }
    } catch (e) {}
  };
})();
''';