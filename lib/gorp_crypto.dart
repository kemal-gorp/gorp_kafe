import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

class GorpCrypto {
  static const List<int> _k = [
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5,
    0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
    0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc,
    0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7,
    0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
    0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3,
    0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5,
    0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
    0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
  ];

  static int _rotr32(int x, int n) {
    final int u = x & 0xFFFFFFFF;
    final int lowMask = (1 << n) - 1;
    return ((u >>> n) | ((u & lowMask) << (32 - n))) & 0xFFFFFFFF;
  }

  static Uint8List sha256Bytes(List<int> input) {
    final int len = input.length;
    final int rem = (len + 9) % 64;
    final int paddedLen = (rem == 0) ? (len + 9) : (len + 9 + (64 - rem));

    final Uint8List buf = Uint8List(paddedLen);
    buf.setRange(0, len, input);
    buf[len] = 0x80;

    final ByteData bd = ByteData.sublistView(buf);
    final int bitLen = len * 8;
    bd.setUint32(paddedLen - 8, (bitLen ~/ 0x100000000) & 0xFFFFFFFF, Endian.big);
    bd.setUint32(paddedLen - 4, bitLen & 0xFFFFFFFF, Endian.big);

    int h0 = 0x6a09e667;
    int h1 = 0xbb67ae85;
    int h2 = 0x3c6ef372;
    int h3 = 0xa54ff53a;
    int h4 = 0x510e527f;
    int h5 = 0x9b05688c;
    int h6 = 0x1f83d9ab;
    int h7 = 0x5be0cd19;

    final List<int> w = List<int>.filled(64, 0);

    for (int offset = 0; offset < paddedLen; offset += 64) {
      for (int i = 0; i < 16; i++) {
        w[i] = bd.getUint32(offset + i * 4, Endian.big);
      }
      for (int i = 16; i < 64; i++) {
        final int w15 = w[i - 15] & 0xFFFFFFFF;
        final int w2 = w[i - 2] & 0xFFFFFFFF;
        final int s0 = _rotr32(w15, 7) ^ _rotr32(w15, 18) ^ (w15 >>> 3);
        final int s1 = _rotr32(w2, 17) ^ _rotr32(w2, 19) ^ (w2 >>> 10);
        w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xFFFFFFFF;
      }

      int a = h0;
      int b = h1;
      int c = h2;
      int d = h3;
      int e = h4;
      int f = h5;
      int g = h6;
      int h = h7;

      for (int i = 0; i < 64; i++) {
        final int s1 = _rotr32(e, 6) ^ _rotr32(e, 11) ^ _rotr32(e, 25);
        final int ch = (e & f) ^ (((~e) & 0xFFFFFFFF) & g);
        final int temp1 = (h + s1 + ch + _k[i] + w[i]) & 0xFFFFFFFF;
        final int s0 = _rotr32(a, 2) ^ _rotr32(a, 13) ^ _rotr32(a, 22);
        final int maj = (a & b) ^ (a & c) ^ (b & c);
        final int temp2 = (s0 + maj) & 0xFFFFFFFF;

        h = g;
        g = f;
        f = e;
        e = (d + temp1) & 0xFFFFFFFF;
        d = c;
        c = b;
        b = a;
        a = (temp1 + temp2) & 0xFFFFFFFF;
      }

      h0 = (h0 + a) & 0xFFFFFFFF;
      h1 = (h1 + b) & 0xFFFFFFFF;
      h2 = (h2 + c) & 0xFFFFFFFF;
      h3 = (h3 + d) & 0xFFFFFFFF;
      h4 = (h4 + e) & 0xFFFFFFFF;
      h5 = (h5 + f) & 0xFFFFFFFF;
      h6 = (h6 + g) & 0xFFFFFFFF;
      h7 = (h7 + h) & 0xFFFFFFFF;
    }

    final Uint8List out = Uint8List(32);
    final ByteData outBd = ByteData.sublistView(out);
    outBd.setUint32(0, h0, Endian.big);
    outBd.setUint32(4, h1, Endian.big);
    outBd.setUint32(8, h2, Endian.big);
    outBd.setUint32(12, h3, Endian.big);
    outBd.setUint32(16, h4, Endian.big);
    outBd.setUint32(20, h5, Endian.big);
    outBd.setUint32(24, h6, Endian.big);
    outBd.setUint32(28, h7, Endian.big);
    return out;
  }

  static String hmacSha256BytesHex(List<int> keyInput, List<int> msgBytes) {
    List<int> keyBytes = keyInput;
    if (keyBytes.length > 64) {
      keyBytes = sha256Bytes(keyBytes);
    }
    final Uint8List keyBlock = Uint8List(64);
    keyBlock.setRange(0, keyBytes.length, keyBytes);

    final Uint8List inner = Uint8List(64 + msgBytes.length);
    for (int i = 0; i < 64; i++) {
      inner[i] = keyBlock[i] ^ 0x36;
    }
    inner.setRange(64, 64 + msgBytes.length, msgBytes);
    final Uint8List innerHash = sha256Bytes(inner);

    final Uint8List outer = Uint8List(64 + 32);
    for (int i = 0; i < 64; i++) {
      outer[i] = keyBlock[i] ^ 0x5c;
    }
    outer.setRange(64, 96, innerHash);
    final Uint8List digest = sha256Bytes(outer);

    final StringBuffer sb = StringBuffer();
    for (final int b in digest) {
      sb.write(b.toRadixString(16).padLeft(2, '0'));
    }
    return sb.toString();
  }

  static String hmacSha256Hex(String key, String message) {
    return hmacSha256BytesHex(utf8.encode(key), utf8.encode(message));
  }

  static String generateUuidV4([Random? rng]) {
    final Random r = rng ?? Random();
    final Uint8List b = Uint8List(16);
    for (int i = 0; i < 16; i++) {
      b[i] = r.nextInt(256);
    }
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;

    String hex(int start, int end) {
      final StringBuffer s = StringBuffer();
      for (int i = start; i < end; i++) {
        s.write(b[i].toRadixString(16).padLeft(2, '0'));
      }
      return s.toString();
    }

    return '${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-${hex(10, 16)}';
  }

  static bool isValidUuid(String s) {
    final RegExp rx = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
    );
    return rx.hasMatch(s.trim());
  }
}