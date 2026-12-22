import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gorp_kafe/gorp_crypto.dart';
import 'package:gorp_kafe/main.dart';

void main() {
  test('HMAC-SHA256 ve UUID dogrulamasi', () {
    expect(
      GorpCrypto.hmacSha256Hex(
        'key',
        'The quick brown fox jumps over the lazy dog',
      ),
      'f7bc83f430538424b13298e6aa6fb143ef4d59a14946175997479dbc2d1a3cd8',
    );
    expect(GorpCrypto.isValidUuid(GorpCrypto.generateUuidV4()), isTrue);
  });

  testWidgets('GORP Kafe acilis testi', (WidgetTester tester) async {
    // Varsayilan 800x600 yerine telefon/dikey oraninda test et
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const GorpKafeApp());
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('SV 1'), findsWidgets);
  });
}