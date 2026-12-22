import 'dart:convert';
import 'gorp_crypto.dart';
import 'platform_stub.dart' if (dart.library.io) 'platform_io.dart' if (dart.library.js_interop) 'platform_web.dart';

typedef JsonMap = Map<String, dynamic>;

class LeaderboardRow {
  final int rank;
  final int playerId;
  final String nickname;
  final String stageLabel;
  final int crowns;
  final int score;
  final bool isVip;

  const LeaderboardRow({
    required this.rank,
    required this.playerId,
    required this.nickname,
    required this.stageLabel,
    required this.crowns,
    required this.score,
    required this.isVip,
  });
}

class CloudRestoreResult {
  final bool ok;
  final String message;
  final String playerUuid;
  final String recoveryCode;
  final String nickname;
  final int maxStage;
  final JsonMap? snapshot;

  const CloudRestoreResult({
    required this.ok,
    required this.message,
    this.playerUuid = '',
    this.recoveryCode = '',
    this.nickname = '',
    this.maxStage = 1,
    this.snapshot,
  });
}

class GorpKafePlatform {
  static Future<void> preloadStorage() => PlatformBridge.preload();
  static const String kGameCode = 'GORP-KAFE-01';
  static const String kApiKey = 'gorp_live_GKF7mP4vR9wQ2xL8tY5nC3jF6bD1sA0e';
  static const String kHmacSecret =
      'gkf9N4pR7tV1xZ5cB9fH2jL6mQ0sW3yA7eG1iK5oP9rT2vY6zC0dF4hJ8lN3qM5w';

  static const String _kUuidKey = 'gkf_player_uuid_v1';
  static const String _kNickKey = 'gkf_nickname_v1';
  static const String _kBestLvlKey = 'gkf_best_level_v1';
  static const String _kStateKey = 'gkf_save_state_v1';
  static const String _kPinHashKey = 'gkf_pin_hash_v1';

  String playerUuid = '';
  String nickname = '';
  String recoveryCode = '';
  String pinHash = '';
  int playerId = 0;
  int lastKnownRank = 0;

  static String _computePinDigest(String pin4) {
    return GorpCrypto.hmacSha256Hex('GORP-KAFE-PIN-V1', pin4.trim());
  }

  void initIdentity() {
    PlatformBridge.init();
    String savedUuid = PlatformBridge.storageGet(_kUuidKey).trim();
    if (!GorpCrypto.isValidUuid(savedUuid)) {
      savedUuid = GorpCrypto.generateUuidV4();
      PlatformBridge.storageSet(_kUuidKey, savedUuid);
    }
    playerUuid = savedUuid;
    pinHash = PlatformBridge.storageGet(_kPinHashKey).trim();

    String savedNick = PlatformBridge.storageGet(_kNickKey).trim();
    if (savedNick.isEmpty) {
      final String tag =
          playerUuid.replaceAll('-', '').substring(0, 4).toUpperCase();
      savedNick = 'Kaptan $tag';
      PlatformBridge.storageSet(_kNickKey, savedNick);
    }
    nickname = savedNick;
  }

  void setPin4Digit(String pin4) {
    final String clean = pin4.trim();
    if (!RegExp(r'^\d{4}$').hasMatch(clean)) return;
    pinHash = _computePinDigest(clean);
    PlatformBridge.storageSet(_kPinHashKey, pinHash);
  }

  void updateNicknameLocal(String newNick) {
    final String clean = newNick.trim();
    if (clean.isEmpty) return;
    nickname = clean.length > 28 ? clean.substring(0, 28) : clean;
    PlatformBridge.storageSet(_kNickKey, nickname);
  }

  void adoptRestoredIdentity({
    required String newUuid,
    required String newCode,
    required String newNick,
  }) {
    if (GorpCrypto.isValidUuid(newUuid)) {
      playerUuid = newUuid.trim();
      PlatformBridge.storageSet(_kUuidKey, playerUuid);
    }
    if (newCode.trim().isNotEmpty) {
      recoveryCode = newCode.trim().toUpperCase();
    }
    if (newNick.trim().isNotEmpty) {
      updateNicknameLocal(newNick);
    }
  }

  JsonMap? loadLocalState() {
    final String raw = PlatformBridge.storageGet(_kStateKey);
    if (raw.isEmpty) return null;
    try {
      final Object? dec = jsonDecode(raw);
      if (dec is JsonMap) {
        final String savedCode = (dec['recoveryCode'] ?? '').toString().trim();
        if (savedCode.isNotEmpty) recoveryCode = savedCode;
        final String savedPin = (dec['pin_hash'] ?? '').toString().trim();
        if (savedPin.isNotEmpty && pinHash.isEmpty) {
          pinHash = savedPin;
          PlatformBridge.storageSet(_kPinHashKey, pinHash);
        }
        final String savedNick = (dec['nickname'] ?? '').toString().trim();
        if (savedNick.isNotEmpty) {
          nickname = savedNick;
          PlatformBridge.storageSet(_kNickKey, nickname);
        }
        return dec;
      }
    } catch (_) {}
    return null;
  }

  String saveLocalState({
    required int level,
    required int bestLevel,
    required int score,
    required int bestScore,
    required int gems,
    required int moveCount,
    required bool soundMuted,
    required List<int> boardCodes,
  }) {
    final JsonMap snap = <String, dynamic>{
      'v': 3,
      'stage': bestLevel,
      'currentLevel': level,
      'bestLevel': bestLevel,
      'score': score,
      'best': bestScore,
      'stars': bestScore,
      'gems': gems,
      'credits': gems,
      'moveCount': moveCount,
      'soundMuted': soundMuted,
      'nickname': nickname,
      'recoveryCode': recoveryCode,
      'pin_hash': pinHash,
      'board': boardCodes,
      'savedAt': DateTime.now().millisecondsSinceEpoch,
    };
    final String encoded = jsonEncode(snap);
    PlatformBridge.storageSet(_kStateKey, encoded);
    PlatformBridge.storageSet(_kBestLvlKey, bestLevel.toString());
    return encoded;
  }

  Future<void> syncPlayerSession({required int maxStage}) async {
    if (playerUuid.isEmpty) initIdentity();
    final int crowns = (maxStage ~/ 5).clamp(0, 10);
    final String body = jsonEncode(<String, dynamic>{
      'player_uuid': playerUuid,
      'nickname': nickname,
      'locale': 'tr',
      'crown_tier': crowns,
      'max_stage': maxStage.clamp(1, 999),
      'is_vip': false,
    });
    final String raw = await PlatformBridge.httpJson(
      method: 'POST',
      path: '/api/v1/player/sync',
      apiKey: kApiKey,
      bodyJson: body,
    );
    try {
      final Object? dec = jsonDecode(raw);
      if (dec is JsonMap && dec['player_id'] is int) {
        playerId = dec['player_id'] as int;
      }
    } catch (_) {}
  }

  Future<int> submitScore({
    required int score,
    required int maxStage,
    required int moveCost,
    required int durationMs,
  }) async {
    if (score <= 0) return 0;
    if (playerUuid.isEmpty) initIdentity();

    const String boardKey = 'main';
    final int safeDuration = durationMs < 500 ? 1500 : durationMs;
    final int safeMoves = moveCost < 0 ? 0 : moveCost;
    final String sigRaw = '$playerUuid|$boardKey|$score|$safeDuration';
    final String signature = GorpCrypto.hmacSha256Hex(kHmacSecret, sigRaw);

    final String body = jsonEncode(<String, dynamic>{
      'player_uuid': playerUuid,
      'board_key': boardKey,
      'score': score,
      'move_cost': safeMoves,
      'duration_ms': safeDuration,
      'signature': signature,
      'replay_payload': <String, dynamic>{
        'stage_label': 'SV $maxStage',
        'max_stage': maxStage,
        'crowns': (maxStage ~/ 5).clamp(0, 5),
      },
    });

    final String raw = await PlatformBridge.httpJson(
      method: 'POST',
      path: '/api/v1/leaderboard/submit',
      apiKey: kApiKey,
      bodyJson: body,
    );
    try {
      final Object? dec = jsonDecode(raw);
      if (dec is JsonMap && dec['status'] == true) {
        final int r = int.tryParse('${dec['rank'] ?? 0}') ?? 0;
        if (r > 0) lastKnownRank = r;
        return r;
      }
    } catch (_) {}
    return 0;
  }

  Future<JsonMap> syncCloudSave({
    required int stage,
    required String snapshotRaw,
    bool forceOverwrite = false,
  }) async {
    if (playerUuid.isEmpty) initIdentity();
    const String provider = 'apple';
    const String email = 'device@passkey.local';
    final int safeStage = stage < 1 ? 1 : stage;
    final String sigRaw = '$playerUuid|$provider|$email|$safeStage';
    final String signature = GorpCrypto.hmacSha256Hex(kHmacSecret, sigRaw);

    final String body = jsonEncode(<String, dynamic>{
      'player_uuid': playerUuid,
      'provider': provider,
      'email': email,
      'stage': safeStage,
      'snapshot_raw': snapshotRaw,
      'signature': signature,
      'force_overwrite': forceOverwrite,
      'kvkk_approved': true,
      if (pinHash.isNotEmpty) 'pin_hash': pinHash,
    });

    final String raw = await PlatformBridge.httpJson(
      method: 'POST',
      path: '/api/v1/cloud/save',
      apiKey: kApiKey,
      bodyJson: body,
    );
    try {
      final Object? dec = jsonDecode(raw);
      if (dec is JsonMap) {
        final String rc = (dec['recovery_code'] ?? '').toString().trim();
        if (rc.isNotEmpty) recoveryCode = rc;
        return dec;
      }
    } catch (_) {}
    return <String, dynamic>{};
  }

  Future<CloudRestoreResult> recoverByCode(String codeInput) async {
    final String code = codeInput.trim().toUpperCase();
    if (code.length < 6) {
      return const CloudRestoreResult(
        ok: false,
        message: 'Geçerli bir PRZ kodu girin (örn. PRZ-E17A-F771).',
      );
    }
    final String body = jsonEncode(<String, dynamic>{'recovery_code': code});
    final String raw = await PlatformBridge.httpJson(
      method: 'POST',
      path: '/api/v1/cloud/recover-by-code',
      apiKey: kApiKey,
      bodyJson: body,
    );
    return _parseRestoreResponse(raw, 'Bu kodla kayıtlı hesap bulunamadı.');
  }

  Future<CloudRestoreResult> findAccountByNickPin({
    required String nickInput,
    required String pin4,
  }) async {
    final String nick = nickInput.trim();
    final String pin = pin4.trim();
    if (nick.length < 2) {
      return const CloudRestoreResult(
        ok: false,
        message: 'Takma ad en az 2 karakter olmalı.',
      );
    }
    final String digest =
        RegExp(r'^\d{4}$').hasMatch(pin) ? _computePinDigest(pin) : '';
    final String body = jsonEncode(<String, dynamic>{
      'nickname': nick,
      'pin_hash': digest,
    });
    final String raw = await PlatformBridge.httpJson(
      method: 'POST',
      path: '/api/v1/cloud/find-account',
      apiKey: kApiKey,
      bodyJson: body,
    );
    return _parseRestoreResponse(
      raw,
      'Bu takma adla eşleşen bulut kaydı bulunamadı.',
    );
  }

  CloudRestoreResult _parseRestoreResponse(String raw, String fallbackErr) {
    try {
      final Object? dec = jsonDecode(raw);
      if (dec is JsonMap) {
        if (dec['ok'] == true &&
            (dec['found'] == null || dec['found'] == true)) {
          JsonMap? snapMap;
          final String snapRaw = (dec['snapshot_raw'] ?? '').toString();
          if (snapRaw.isNotEmpty) {
            final Object? sDec = jsonDecode(snapRaw);
            if (sDec is JsonMap) snapMap = sDec;
          }
          final String rCode = (dec['recovery_code'] ?? '').toString().trim();
          final String rUuid =
              (dec['player_uuid'] ?? dec['cloud_uuid'] ?? '').toString().trim();
          final String rNick =
              (snapMap?['nickname'] ?? dec['nickname'] ?? '').toString().trim();
          final int rStage =
              int.tryParse('${dec['max_stage'] ?? snapMap?['stage'] ?? 1}') ??
                  1;
          return CloudRestoreResult(
            ok: true,
            message: 'Hesap yüklendi (SV $rStage).',
            playerUuid: rUuid,
            recoveryCode: rCode,
            nickname: rNick,
            maxStage: rStage,
            snapshot: snapMap,
          );
        }
        final String reason =
            (dec['message'] ?? dec['reason'] ?? fallbackErr).toString();
        return CloudRestoreResult(ok: false, message: reason);
      }
    } catch (_) {}
    return CloudRestoreResult(ok: false, message: fallbackErr);
  }

  Future<List<LeaderboardRow>> fetchLeaderboard(String boardMode) async {
    final String key = boardMode == 'daily' ? 'daily' : 'alltime';
    final String raw = await PlatformBridge.httpJson(
      method: 'GET',
      path: '/api/v1/leaderboard?board_key=$key',
      apiKey: kApiKey,
    );
    final List<LeaderboardRow> rows = <LeaderboardRow>[];
    try {
      final Object? dec = jsonDecode(raw);
      if (dec is JsonMap) {
        final Object? listObj = dec['entries'];
        if (listObj is List) {
          for (int i = 0; i < listObj.length; i++) {
            final Object? item = listObj[i];
            if (item is JsonMap) {
              rows.add(LeaderboardRow(
                rank: int.tryParse('${item['rank'] ?? (i + 1)}') ?? (i + 1),
                playerId: int.tryParse('${item['player_id'] ?? 0}') ?? 0,
                nickname: (item['nickname'] ?? 'Oyuncu').toString(),
                stageLabel: (item['stage_label'] ?? 'SV 1').toString(),
                crowns: int.tryParse('${item['crowns'] ?? 0}') ?? 0,
                score: int.tryParse('${item['score'] ?? 0}') ?? 0,
                isVip: item['is_vip'] == true,
              ));
            }
          }
        }
      }
    } catch (_) {}
    return rows;
  }
}