import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dust_smoke_fx.dart';
import 'gorp_platform.dart';

class KafeMissionItem {
  final String id;
  final String title;
  final int target;
  final int scrolls;
  final IconData icon;
  final Color badgeColor;

  const KafeMissionItem({
    required this.id,
    required this.title,
    required this.target,
    required this.scrolls,
    required this.icon,
    required this.badgeColor,
  });
}

class KafeRacerEntry {
  final String name;
  final int points;
  final bool isMe;

  const KafeRacerEntry({
    required this.name,
    required this.points,
    required this.isMe,
  });
}

class KafeMergedHazardSummary {
  final int urgentCleared;
  final int frozenDirectCleared;

  const KafeMergedHazardSummary({
    required this.urgentCleared,
    required this.frozenDirectCleared,
  });
}

class KafeRoyalController {
  static const String _kPrefsKey = 'gkf_royal_meta_v1';

  static const int kUnlockMissions = 5;
  static const int kUnlockClimb = 10;
  static const int kUnlockRushAndIce = 12;
  static const int kUnlockUrgent = 15;
  static const int kUnlockRace = 18;
  static const int kUnlockStreak = 28;
  static const int kUnlockTreasure = 40;

  static const List<KafeMissionItem> kDailyMissions = <KafeMissionItem>[
    KafeMissionItem(
      id: 'login',
      title: 'Bug\u00fcn oyuna giri\u015f yap!',
      target: 1,
      scrolls: 65,
      icon: Icons.calendar_today_rounded,
      badgeColor: Color(0xFFEF4444),
    ),
    KafeMissionItem(
      id: 'stars',
      title: '12 Y\u0131ld\u0131zl\u0131 \u00dcr\u00fcn (\u2605) patlat!',
      target: 12,
      scrolls: 150,
      icon: Icons.auto_awesome_rounded,
      badgeColor: Color(0xFFF59E0B),
    ),
    KafeMissionItem(
      id: 'combos',
      title: '8 kez x3 ve \u00fczeri Kombo yap!',
      target: 8,
      scrolls: 210,
      icon: Icons.bolt_rounded,
      badgeColor: Color(0xFFEC4899),
    ),
    KafeMissionItem(
      id: 'clean_wins',
      title: '3 B\u00f6l\u00fcm\u00fc Geri Almadan kazan!',
      target: 3,
      scrolls: 260,
      icon: Icons.workspace_premium_rounded,
      badgeColor: Color(0xFF3B82F6),
    ),
    KafeMissionItem(
      id: 'score',
      title: '4.000 Y\u0131ld\u0131z Puan\u0131 kazan!',
      target: 4000,
      scrolls: 320,
      icon: Icons.stars_rounded,
      badgeColor: Color(0xFF8B5CF6),
    ),
  ];

  static const List<int> kWeeklyChestSteps = <int>[125, 300, 600, 1000];
  static const List<int> kClimbBaseSteps = <int>[60, 140, 240, 380, 550];
  static const List<int> kTreasureSteps = <int>[400, 800, 1200];

  final void Function(int gems, String message) onGrantGems;
  final VoidCallback onChanged;

  VoidCallback? onRushWaveDue;
  void Function(int tileId)? onUrgentExpired;

  bool isInitialized = false;
  int lastObservedLevel = 1;
  bool _suppressNext = false;
  bool _usedUndoInLevel = false;
  bool _isPaused = false;
  bool _appBackgrounded = false;
  final ValueNotifier<int> hudTick = ValueNotifier<int>(0);

  bool hapticsEnabled = true;
  bool showRecipeStrip = true;
  bool liveEventsEnabled = true;

  int winStreak = 0;
  int missionCycle = 1;
  int scrolls = 0;
  final Map<String, int> _missionValues = <String, int>{'login': 1};
  final Set<String> _claimedMissions = <String>{};
  final Set<int> _claimedWeeklyChests = <int>{};

  int climbTier = 1;
  int climbPoints = 0;
  final Set<int> _claimedClimbSteps = <int>{};

  int raceRound = 1;
  int raceMyPoints = 0;
  bool raceRewardClaimed = false;
  List<String> _rivalNames = <String>['Kaptan A4F2', 'Barista', 'Alfa 3', 'Cctv'];
  final List<int> _rivalPts = <int>[180, 140, 95, 60];

  int treasureRound = 1;
  int treasurePoints = 0;
  final Set<int> _claimedTreasureSteps = <int>{};
  final Set<int> _claimedRankTiers = <int>{};

  // Adim 2: Buzlu Kutular, Acil Siparis ve Yogun Servis Durumu
  final Set<int> frozenTileIds = <int>{};
  final Map<int, int> _urgentMsLeft = <int, int>{};
  int rushWavesLeft = 0;
  int emptySlidesUntilRush = 3;
  int _rushIntervalMs = 20000;
  int _rushElapsedMs = 0;
  bool isServiceLocked = false;
  String serviceLockReason = 'Açık koridor kalmadı, servis tıkandı!';
  Timer? _hazardTickTimer;

  List<LeaderboardRow> _leaderboardRivals = <LeaderboardRow>[];
  String? activeBannerText;
  Timer? _bannerTimer;
  Timer? _comboTickTimer;
  DateTime? _comboExpiresAt;
  double comboRatio = 0.0;

  KafeRoyalController({
    required this.onGrantGems,
    required this.onChanged,
  });

  static int levelScoreMultiplier(int level) {
    if (level >= 10 && level % 10 == 0) return 3;
    if (level >= 5 && level % 5 == 0) return 2;
    return 1;
  }

  static String levelDifficultyBadge(int level) {
    final int m = levelScoreMultiplier(level);
    if (m == 3) return 'S\u00dcPER 3X';
    if (m == 2) return 'ZOR 2X';
    return '';
  }

  static String chefTitleForLevel(int level) {
    if (level < 25) return '\u00c7\u0131rak Barista';
    if (level < 50) return 'Kafe Ustas\u0131';
    if (level < 100) return 'Ba\u015f \u015eef';
    if (level < 200) return 'Gurme Direkt\u00f6r';
    if (level < 350) return 'Kraliyet \u015eefi';
    if (level < 500) return 'Efsane Barista';
    return 'GORP \u0130mparatoru \u2605${level ~/ 100}';
  }

  static int chestGemScale(int level) => 1 + (level ~/ 25);
  int get raceTarget => 1600 + (raceRound - 1) * 650;
  List<int> get currentClimbSteps =>
      kClimbBaseSteps.map((int s) => s * climbTier).toList();

  double get rushProgress =>
      _rushIntervalMs <= 0 ? 0.0 : (_rushElapsedMs / _rushIntervalMs).clamp(0.0, 1.0);

  int get rushSecondsRemaining =>
      max(1, ((_rushIntervalMs - _rushElapsedMs) / 1000).ceil());

  int initialIceCountForLevel(int lvl) {
    if (lvl < kUnlockRushAndIce) return 0;
    if (lvl < 18) return 1;
    if (lvl < 28) return 2;
    if (lvl < 45) return 3;
    return 4;
  }

  int initialRushWavesForLevel(int lvl) {
    if (lvl < kUnlockRushAndIce) return 0;
    int waves = 1;
    if (lvl >= 18) waves = 2;
    if (lvl >= 30) waves = 3;
    if (lvl >= 50) waves = 4;
    if (levelScoreMultiplier(lvl) > 1) waves++;
    return waves;
  }

  int rushIntervalMsForLevel(int lvl) {
    final int sec = (21 - ((lvl - kUnlockRushAndIce) ~/ 6)).clamp(13, 21);
    return sec * 1000;
  }

  void syncPauseState(bool paused) {
    _isPaused = paused;
  }

  void setAppBackgrounded(bool bg) {
    _appBackgrounded = bg;
  }

  void resetBoardHazardsForLevel(int lvl) {
    frozenTileIds.clear();
    _urgentMsLeft.clear();
    isServiceLocked = false;
    emptySlidesUntilRush = 3;
    _rushElapsedMs = 0;
    _rushIntervalMs = rushIntervalMsForLevel(lvl);
    rushWavesLeft = initialRushWavesForLevel(lvl);
    _ensureHazardTicker();
  }

  void clearAllHazardsOnVictory() {
    frozenTileIds.clear();
    _urgentMsLeft.clear();
    rushWavesLeft = 0;
    _rushElapsedMs = 0;
    isServiceLocked = false;
    _hazardTickTimer?.cancel();
    _hazardTickTimer = null;
  }

  bool isTileFrozen(int tileId) => frozenTileIds.contains(tileId);

  void freezeTile(int tileId) {
    _urgentMsLeft.remove(tileId);
    frozenTileIds.add(tileId);
    onChanged();
  }

  bool unfreezeTile(int tileId) {
    final bool removed = frozenTileIds.remove(tileId);
    if (removed) onChanged();
    return removed;
  }

  void crackSomeIceOnShuffle(int maxCount) {
    if (frozenTileIds.isEmpty) return;
    final List<int> ids = frozenTileIds.take(maxCount).toList();
    for (final int id in ids) {
      frozenTileIds.remove(id);
    }
    onChanged();
  }

  void registerUrgentTile(int tileId, {int seconds = 15}) {
    if (frozenTileIds.contains(tileId)) return;
    _urgentMsLeft[tileId] = seconds * 1000;
    _ensureHazardTicker();
    onChanged();
  }

  void extendUrgentGrace(int tileId, int extraMs) {
    _urgentMsLeft[tileId] = max(extraMs, (_urgentMsLeft[tileId] ?? 0) + extraMs);
  }

  int? urgentSecondsLeft(int tileId) {
    final int? ms = _urgentMsLeft[tileId];
    if (ms == null || ms <= 0) return null;
    return (ms / 1000.0).ceil().clamp(1, 99);
  }

  void _ensureHazardTicker() {
    if (rushWavesLeft <= 0 && _urgentMsLeft.isEmpty) return;
    _hazardTickTimer ??= Timer.periodic(const Duration(milliseconds: 250), (Timer t) {
      if (rushWavesLeft <= 0 && _urgentMsLeft.isEmpty) {
        t.cancel();
        _hazardTickTimer = null;
        return;
      }
      if (_appBackgrounded || _isPaused || isServiceLocked) return;

      bool boardDirty = false;
      bool stripDirty = false;
      final List<int> expiredIds = <int>[];

      if (_urgentMsLeft.isNotEmpty) {
        final List<int> keys = _urgentMsLeft.keys.toList();
        for (final int k in keys) {
          final int prevSec = ((_urgentMsLeft[k] ?? 0) / 1000.0).ceil();
          final int nextMs = (_urgentMsLeft[k] ?? 0) - 250;
          if (nextMs <= 0) {
            _urgentMsLeft.remove(k);
            expiredIds.add(k);
            boardDirty = true;
          } else {
            _urgentMsLeft[k] = nextMs;
            final int nextSec = (nextMs / 1000.0).ceil();
            if (nextSec != prevSec) boardDirty = true;
          }
        }
      }

      bool triggerWave = false;
      if (rushWavesLeft > 0) {
        _rushElapsedMs += 250;
        if (_rushElapsedMs >= _rushIntervalMs) {
          _rushElapsedMs = 0;
          triggerWave = true;
        }
        stripDirty = true;
      }

      for (final int expId in expiredIds) {
        onUrgentExpired?.call(expId);
      }
      if (triggerWave) {
        onRushWaveDue?.call();
      } else {
        if (stripDirty) hudTick.value++;
        if (boardDirty) onChanged();
      }
    });
  }
  void deferRushWaveBriefly() {
    _rushElapsedMs = max(0, _rushIntervalMs - 750);
  }

  bool registerEmptySlide(int level) {
    if (level < kUnlockRushAndIce || rushWavesLeft <= 0 || isServiceLocked) {
      return false;
    }
    emptySlidesUntilRush--;
    if (emptySlidesUntilRush <= 0) {
      emptySlidesUntilRush = 3;
      _rushElapsedMs = 0;
      onRushWaveDue?.call();
      return true;
    }
    onChanged();
    return false;
  }

  void consumeRushWave(int droppedCount) {
    if (rushWavesLeft > 0) rushWavesLeft--;
    emptySlidesUntilRush = 3;
    _rushElapsedMs = 0;
    _showBanner('\u{1F6A8} YO\u011eUN SERV\u0130S! +$droppedCount Yeni Sipari\u015f Tezgaha \u0130ndi!');
    _ensureHazardTicker();
  }

  KafeMergedHazardSummary consumeCompletedHazards(Set<int> aliveBoardIds) {
    int urgentDone = 0;
    int frozenDone = 0;

    final List<int> uKeys = _urgentMsLeft.keys.toList();
    for (final int id in uKeys) {
      if (!aliveBoardIds.contains(id)) {
        _urgentMsLeft.remove(id);
        urgentDone++;
      }
    }

    final List<int> fKeys = frozenTileIds.toList();
    for (final int id in fKeys) {
      if (!aliveBoardIds.contains(id)) {
        frozenTileIds.remove(id);
        frozenDone++;
      }
    }

    // Basarili birlestirme servis suresini rahatlatir ve bos hamle sayacini sifirlar
    emptySlidesUntilRush = 3;
    _rushElapsedMs = max(0, _rushElapsedMs - 3200);

    return KafeMergedHazardSummary(
      urgentCleared: urgentDone,
      frozenDirectCleared: frozenDone,
    );
  }

  void lockService(String reason) {
    if (isServiceLocked) return;
    isServiceLocked = true;
    serviceLockReason = reason;
    onChanged();
  }

  void unlockAndClearCurrentHazards() {
    isServiceLocked = false;
    frozenTileIds.clear();
    _urgentMsLeft.clear();
    emptySlidesUntilRush = 3;
    _rushElapsedMs = 0;
    _showBanner('\u2744\uFE0F Buzlar K\u0131r\u0131ld\u0131 & Koridorlar A\u00e7\u0131ld\u0131! Serin Korundu!');
  }

  void resetStreakOnGiveUp() {
    isServiceLocked = false;
    if (winStreak > 0) {
      winStreak = 0;
      unawaited(_save());
    }
    onChanged();
  }

  void notifyBanner(String text) => _showBanner(text);

  Future<void> init({
    required int currentLevel,
    required int currentScore,
    required String playerNick,
  }) async {
    lastObservedLevel = currentLevel;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString(_kPrefsKey);
      if (raw != null && raw.isNotEmpty) {
        final Object? decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          hapticsEnabled = decoded['haptics'] != false;
          showRecipeStrip = decoded['recipe'] != false;
          liveEventsEnabled = decoded['events'] != false;
          winStreak = (int.tryParse('${decoded['streak'] ?? 0}') ?? 0).clamp(0, 3);
          missionCycle = max(1, int.tryParse('${decoded['mCycle'] ?? 1}') ?? 1);
          scrolls = max(0, int.tryParse('${decoded['scrolls'] ?? 0}') ?? 0);
          climbTier = max(1, int.tryParse('${decoded['cTier'] ?? 1}') ?? 1);
          climbPoints = max(0, int.tryParse('${decoded['cPts'] ?? 0}') ?? 0);
          raceRound = max(1, int.tryParse('${decoded['rRound'] ?? 1}') ?? 1);
          raceMyPoints = max(0, int.tryParse('${decoded['rMy'] ?? 0}') ?? 0);
          raceRewardClaimed = decoded['rClaimed'] == true;
          treasureRound = max(1, int.tryParse('${decoded['tRound'] ?? 1}') ?? 1);
          treasurePoints = max(0, int.tryParse('${decoded['tPts'] ?? 0}') ?? 0);

          final Object? mv = decoded['mVals'];
          if (mv is Map) {
            mv.forEach((Object? k, Object? v) {
              if (k != null) _missionValues['$k'] = max(0, int.tryParse('$v') ?? 0);
            });
          }
          final Object? cm = decoded['cMiss'];
          if (cm is List) {
            _claimedMissions
              ..clear()
              ..addAll(cm.map((Object? e) => '$e'));
          }
          _loadIntSet(decoded['cWChests'], _claimedWeeklyChests);
          _loadIntSet(decoded['cClimb'], _claimedClimbSteps);
          _loadIntSet(decoded['cTreas'], _claimedTreasureSteps);
          _loadIntSet(decoded['cRanks'], _claimedRankTiers);

          final Object? rp = decoded['rRivals'];
          if (rp is List && rp.length == 4) {
            for (int i = 0; i < 4; i++) {
              _rivalPts[i] = max(0, int.tryParse('${rp[i]}') ?? _rivalPts[i]);
            }
          }
        }
      }
    } catch (_) {}
    _missionValues['login'] = 1;
    isInitialized = true;
    onChanged();
  }

  void _loadIntSet(Object? raw, Set<int> target) {
    if (raw is List) {
      target.clear();
      for (final Object? item in raw) {
        final int? parsed = int.tryParse('$item');
        if (parsed != null) target.add(parsed);
      }
    }
  }

  Future<void> _save() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _kPrefsKey,
        jsonEncode(<String, dynamic>{
          'haptics': hapticsEnabled,
          'recipe': showRecipeStrip,
          'events': liveEventsEnabled,
          'streak': winStreak,
          'mCycle': missionCycle,
          'scrolls': scrolls,
          'mVals': _missionValues,
          'cMiss': _claimedMissions.toList(),
          'cWChests': _claimedWeeklyChests.toList(),
          'cTier': climbTier,
          'cPts': climbPoints,
          'cClimb': _claimedClimbSteps.toList(),
          'rRound': raceRound,
          'rMy': raceMyPoints,
          'rClaimed': raceRewardClaimed,
          'rRivals': _rivalPts,
          'tRound': treasureRound,
          'tPts': treasurePoints,
          'cTreas': _claimedTreasureSteps.toList(),
          'cRanks': _claimedRankTiers.toList(),
        }),
      );
    } catch (_) {}
  }

  void seedOpponentsFromLeaderboard(List<LeaderboardRow> rows, String myNick) {
    _leaderboardRivals = List<LeaderboardRow>.from(rows)
      ..sort((LeaderboardRow a, LeaderboardRow b) => b.score.compareTo(a.score));
    final List<String> names = <String>[];
    for (final LeaderboardRow r in rows) {
      if (r.nickname.trim().isNotEmpty &&
          r.nickname.toLowerCase() != myNick.toLowerCase() &&
          !names.contains(r.nickname)) {
        names.add(r.nickname);
      }
      if (names.length >= 4) break;
    }
    if (names.length >= 2) {
      while (names.length < 4) {
        names.add('\u015eef #${10 + names.length}');
      }
      _rivalNames = names;
    }
    onChanged();
  }

  void suppressNextTransition() => _suppressNext = true;
  void onUndoUsed() => _usedUndoInLevel = true;

  void onLevelTransition({required int targetLevel, required bool wasCleared}) {
    if (_suppressNext) {
      _suppressNext = false;
      lastObservedLevel = targetLevel;
      _usedUndoInLevel = false;
      return;
    }
    final bool genuineWin =
        isInitialized && (wasCleared || targetLevel > lastObservedLevel);
    if (genuineWin) {
      if (!_usedUndoInLevel) {
        _incMission('clean_wins', 1);
        if (targetLevel >= kUnlockStreak) winStreak = (winStreak + 1).clamp(0, 3);
      } else {
        winStreak = max(0, winStreak - 1);
      }
      final int streakBonus = winStreak * 8;
      if (targetLevel >= kUnlockClimb) climbPoints += 22 + streakBonus;
      if (targetLevel >= kUnlockRace) {
        raceMyPoints = min(raceTarget, raceMyPoints + 165 + streakBonus * 3);
        _advanceRivals(45);
      }
      if (targetLevel >= kUnlockTreasure) {
        treasurePoints = min(1200, treasurePoints + 55 + streakBonus);
      }
      final int tierBlock = targetLevel ~/ 25;
      if (tierBlock >= 1 && !_claimedRankTiers.contains(tierBlock)) {
        _claimedRankTiers.add(tierBlock);
        final int bonus = 25 + tierBlock * 15;
        onGrantGems(bonus, 'Terfi \u00d6d\u00fcl\u00fc: ${chefTitleForLevel(targetLevel)} (+$bonus Elmas)');
        _showBanner('\u{1F451} YEN\u0130 UNVAN: ${chefTitleForLevel(targetLevel)}! +$bonus \u{1F48E}');
      } else if (winStreak >= 2) {
        _showBanner('\u{1F525} \u015eefin Serisi x$winStreak \u2022 Ekstra Etkinlik Puan\u0131!');
      }
      unawaited(_save());
    }
    lastObservedLevel = targetLevel;
    _usedUndoInLevel = false;
  }

  void onTileMerged({
    required bool isStarPop,
    required int combo,
    required int newScore,
    required int level,
  }) {
    final int prevScore = max(0, newScore - (isStarPop ? 360 : 90));
    _checkRivalOvertake(prevScore, newScore);
    if (combo >= 2) _startComboCountdown();

    if (level >= kUnlockMissions) {
      if (isStarPop) _incMission('stars', 1);
      if (combo >= 3) _incMission('combos', 1);
      _incMission('score', isStarPop ? 260 : 75);
    }
    if (level >= kUnlockClimb) climbPoints += isStarPop ? (6 + winStreak * 2) : 2;
    if (level >= kUnlockRace) {
      final int addPts = (isStarPop ? 48 : 14) * max(1, min(combo, 4));
      raceMyPoints = min(raceTarget, raceMyPoints + addPts);
      _advanceRivals(isStarPop ? 18 : 7);
    }
    if (level >= kUnlockTreasure && isStarPop) {
      treasurePoints = min(1200, treasurePoints + 12 * (combo >= 2 ? 2 : 1));
    }
    unawaited(_save());
    onChanged();
  }

  void _incMission(String id, int delta) {
    _missionValues[id] = (_missionValues[id] ?? 0) + delta;
  }

  void _advanceRivals(int baseStep) {
    if (raceMyPoints >= raceTarget) return;
    final Random rng = Random();
    for (int i = 0; i < 4; i++) {
      final int step = (baseStep * (0.55 + rng.nextDouble() * 0.75)).round();
      _rivalPts[i] = min(raceTarget - 40 - i * 35, _rivalPts[i] + step);
    }
  }

  void _checkRivalOvertake(int oldScore, int newScore) {
    if (_leaderboardRivals.isEmpty || newScore <= oldScore) return;
    for (final LeaderboardRow r in _leaderboardRivals) {
      if (r.score > oldScore && r.score <= newScore && r.score > 0) {
        _showBanner('\u{1F451} SIRA GE\u00c7\u0130LD\u0130! #${r.rank} ${r.nickname} geride kald\u0131!');
        break;
      }
    }
  }

  LeaderboardRow? nextTargetRival(int myScore, String myNick) {
    LeaderboardRow? candidate;
    for (final LeaderboardRow r in _leaderboardRivals) {
      if (r.nickname.toLowerCase() == myNick.toLowerCase()) continue;
      if (r.score > myScore && (candidate == null || r.score < candidate.score)) {
        candidate = r;
      }
    }
    return candidate;
  }

  void _startComboCountdown() {
    _comboExpiresAt = DateTime.now().add(const Duration(milliseconds: 4000));
    comboRatio = 1.0;
    hudTick.value++;
    _comboTickTimer ??= Timer.periodic(const Duration(milliseconds: 100), (Timer t) {
      if (_appBackgrounded) return;
      final DateTime? exp = _comboExpiresAt;
      if (exp == null) {
        comboRatio = 0.0;
        t.cancel();
        _comboTickTimer = null;
        return;
      }
      final int msLeft = exp.difference(DateTime.now()).inMilliseconds;
      if (msLeft <= 0) {
        comboRatio = 0.0;
        _comboExpiresAt = null;
        t.cancel();
        _comboTickTimer = null;
        hudTick.value++;
        onChanged();
      } else {
        comboRatio = (msLeft / 4000.0).clamp(0.0, 1.0);
        hudTick.value++;
      }
    });
  }
  void _showBanner(String text) {
    activeBannerText = text;
    _bannerTimer?.cancel();
    _bannerTimer = Timer(const Duration(milliseconds: 3400), () {
      activeBannerText = null;
      onChanged();
    });
    onChanged();
  }

  int missionProgress(String id) => _missionValues[id] ?? 0;
  bool isMissionClaimed(String id) => _claimedMissions.contains(id);
  bool isWeeklyChestClaimed(int step) => _claimedWeeklyChests.contains(step);
  bool isClimbStepClaimed(int step) => _claimedClimbSteps.contains(step);
  bool isTreasureClaimed(int step) => _claimedTreasureSteps.contains(step);

  bool hasClaimableMission(int level) {
    if (level < kUnlockMissions) return false;
    for (final KafeMissionItem m in kDailyMissions) {
      if (!_claimedMissions.contains(m.id) && missionProgress(m.id) >= m.target) return true;
    }
    for (final int step in kWeeklyChestSteps) {
      if (!_claimedWeeklyChests.contains(step) && scrolls >= step) return true;
    }
    return false;
  }

  bool hasClaimableClimb(int level) =>
      level >= kUnlockClimb &&
      currentClimbSteps.any((int s) => !_claimedClimbSteps.contains(s) && climbPoints >= s);

  bool hasClaimableRace(int level) =>
      level >= kUnlockRace && raceMyPoints >= raceTarget && !raceRewardClaimed;

  bool hasClaimableTreasure(int level) =>
      level >= kUnlockTreasure &&
      kTreasureSteps.any((int s) => !_claimedTreasureSteps.contains(s) && treasurePoints >= s);

  int claimMission(KafeMissionItem m) {
    if (_claimedMissions.contains(m.id) || missionProgress(m.id) < m.target) return 0;
    _claimedMissions.add(m.id);
    scrolls += m.scrolls;
    unawaited(_save());
    onChanged();
    return m.scrolls;
  }

  int claimWeeklyChest(int step, int level) {
    if (_claimedWeeklyChests.contains(step) || scrolls < step) return 0;
    _claimedWeeklyChests.add(step);
    final int gems =
        (step == 125 ? 10 : (step == 300 ? 18 : (step == 600 ? 30 : 50))) * chestGemScale(level);
    onGrantGems(gems, 'Haftal\u0131k G\u00f6rev Sand\u0131\u011f\u0131: +$gems Elmas');
    if (_claimedWeeklyChests.length >= kWeeklyChestSteps.length) {
      missionCycle++;
      scrolls = max(0, scrolls - 1000);
      _claimedWeeklyChests.clear();
      _claimedMissions.clear();
      _missionValues
        ..clear()
        ..['login'] = 1;
    }
    unawaited(_save());
    onChanged();
    return gems;
  }

  int claimClimbStep(int step, int level) {
    if (_claimedClimbSteps.contains(step) || climbPoints < step) return 0;
    _claimedClimbSteps.add(step);
    final int idx = currentClimbSteps.indexOf(step);
    final int gems = (8 + max(0, idx) * 6) * chestGemScale(level);
    onGrantGems(gems, 'Zirve Servisi \u00d6d\u00fcl\u00fc: +$gems Elmas');
    if (_claimedClimbSteps.length >= currentClimbSteps.length) {
      climbTier++;
      climbPoints = 0;
      _claimedClimbSteps.clear();
      _showBanner('\u{1F388} Zirve Tamamland\u0131! Kule Kademe $climbTier A\u00e7\u0131ld\u0131!');
    }
    unawaited(_save());
    onChanged();
    return gems;
  }

  List<KafeRacerEntry> buildRaceStandings(String myNick) {
    final List<KafeRacerEntry> list = <KafeRacerEntry>[
      KafeRacerEntry(name: myNick.isEmpty ? 'Sen' : myNick, points: raceMyPoints, isMe: true),
      for (int i = 0; i < 4; i++)
        KafeRacerEntry(name: _rivalNames[i % _rivalNames.length], points: _rivalPts[i], isMe: false),
    ];
    list.sort((KafeRacerEntry a, KafeRacerEntry b) => b.points.compareTo(a.points));
    return list;
  }

  int currentRaceRank(String myNick) {
    final List<KafeRacerEntry> list = buildRaceStandings(myNick);
    for (int i = 0; i < list.length; i++) {
      if (list[i].isMe) return i + 1;
    }
    return 1;
  }

  int claimRaceGrandPrize(int level) {
    if (raceMyPoints < raceTarget || raceRewardClaimed) return 0;
    final int gems = (35 + (raceRound - 1) * 10) * chestGemScale(level);
    raceRound++;
    raceMyPoints = 0;
    raceRewardClaimed = false;
    for (int i = 0; i < 4; i++) {
      _rivalPts[i] = 60 + i * 45;
    }
    onGrantGems(gems, 'Barista Yar\u0131\u015f\u0131 B\u00fcy\u00fck \u00d6d\u00fcl\u00fc: +$gems Elmas');
    _showBanner('\u{1F3C6} YARI\u015e #1 TAMAMLANDI! Tur $raceRound Ba\u015flad\u0131!');
    unawaited(_save());
    onChanged();
    return gems;
  }

  int claimTreasureChest(int step, int level) {
    if (_claimedTreasureSteps.contains(step) || treasurePoints < step) return 0;
    _claimedTreasureSteps.add(step);
    final int gems = (step == 400 ? 15 : (step == 800 ? 30 : 60)) * chestGemScale(level);
    onGrantGems(gems, 'Kafe Hazinesi Sand\u0131\u011f\u0131: +$gems Elmas');
    if (_claimedTreasureSteps.length >= kTreasureSteps.length) {
      treasureRound++;
      treasurePoints = 0;
      _claimedTreasureSteps.clear();
    }
    unawaited(_save());
    onChanged();
    return gems;
  }

  void toggleHaptics() {
    hapticsEnabled = !hapticsEnabled;
    unawaited(_save());
    onChanged();
  }

  void toggleRecipeStrip() {
    showRecipeStrip = !showRecipeStrip;
    unawaited(_save());
    onChanged();
  }

  void toggleLiveEvents() {
    liveEventsEnabled = !liveEventsEnabled;
    unawaited(_save());
    onChanged();
  }

  void dispose() {
    _bannerTimer?.cancel();
    _comboTickTimer?.cancel();
    _hazardTickTimer?.cancel();
    hudTick.dispose();
  }

  static String dailyCountdownLabel() {
    final DateTime now = DateTime.now();
    DateTime nextReset = DateTime(now.year, now.month, now.day, 10);
    if (!now.isBefore(nextReset)) nextReset = nextReset.add(const Duration(days: 1));
    final Duration diff = nextReset.difference(now);
    final String hh = diff.inHours.toString().padLeft(2, '0');
    final String mm = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final String ss = (diff.inSeconds % 60).toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }

  static String weeklyCountdownLabel() {
    final DateTime now = DateTime.now();
    return '${(8 - now.weekday).clamp(1, 7)}g ${(23 - now.hour).clamp(0, 23)}s';
  }
}

// ============================================================================
// TAHTA ICI BUZ KAPLAMASI, ACIL SIPARIS ROZETI VE SERVIS TIKANDI EKRANI
// ============================================================================
class KafeIceGlazeOverlay extends StatelessWidget {
  const KafeIceGlazeOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: <Widget>[
          const Positioned.fill(
            child: CustomPaint(painter: _IceGlazePainter()),
          ),
          Positioned(
            top: 2,
            left: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1),
              decoration: BoxDecoration(
                color: const Color(0xFF0284C7),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE0F2FE), width: 0.9),
              ),
              child: const Text(
                '\u2744',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 8.5,
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IceGlazePainter extends CustomPainter {
  const _IceGlazePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final RRect rr = RRect.fromRectAndRadius(
      Rect.fromLTWH(0.5, 0.5, w - 1, h - 1),
      const Radius.circular(8.5),
    );

    canvas.drawRRect(
      rr,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0x66E0F2FE),
            Color(0x3838BDF8),
            Color(0x6EBAE6FD),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    final Paint shine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xB8FFFFFF);
    canvas.drawLine(Offset(w * 0.18, h * 0.72), Offset(w * 0.72, h * 0.18), shine);
    canvas.drawLine(Offset(w * 0.45, h * 0.80), Offset(w * 0.82, h * 0.43), shine..strokeWidth = 1.3);

    // Kose buz sarkit/kristal ucgenleri
    final Paint shard = Paint()..color = const Color(0x99E0F2FE);
    canvas.drawPath(
      Path()
        ..moveTo(w, 0)
        ..lineTo(w * 0.68, 0)
        ..lineTo(w * 0.84, h * 0.16)
        ..lineTo(w, h * 0.30)
        ..close(),
      shard,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, h)
        ..lineTo(w * 0.30, h)
        ..lineTo(w * 0.16, h * 0.82)
        ..lineTo(0, h * 0.70)
        ..close(),
      shard,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class KafeUrgentBadge extends StatelessWidget {
  final int seconds;
  const KafeUrgentBadge({super.key, required this.seconds});

  @override
  Widget build(BuildContext context) {
    final bool critical = seconds <= 5;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: critical
              ? const <Color>[Color(0xFFEF4444), Color(0xFFB91C1C)]
              : const <Color>[Color(0xFFF97316), Color(0xFFC2410C)],
        ),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: const Color(0xFFFEF08A), width: 1),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: Color(0x66000000), blurRadius: 3, offset: Offset(0, 1)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(Icons.timer_rounded, size: 9.5, color: Color(0xFFFEF08A)),
          const SizedBox(width: 2),
          Text(
            '${seconds}s',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 8.8,
              fontWeight: FontWeight.w900,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}

class KafeServiceLockOverlay extends StatelessWidget {
  final int winStreak;
  final int gems;
  final String reason;
  final VoidCallback onRescueWithGems;
  final VoidCallback onRestartLevel;

  const KafeServiceLockOverlay({
    super.key,
    required this.winStreak,
    required this.gems,
    required this.reason,
    required this.onRescueWithGems,
    required this.onRestartLevel,
  });

  @override
  Widget build(BuildContext context) {
    final bool canAfford = gems >= 3;
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xCC160B05),
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0xFF7F1D1D), Color(0xFF271309)],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFF59E0B), width: 2.8),
            boxShadow: const <BoxShadow>[
              BoxShadow(color: Color(0xAA000000), blurRadius: 20, offset: Offset(0, 8)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFDC2626),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: const Color(0xFFFDE047)),
                ),
                child: const Text(
                  '\u{1F6A8} SERV\u0130S TIKANDI!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                reason,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFFFFBEB),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (winStreak > 0) ...<Widget>[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFF451A03),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFBBF24)),
                  ),
                  child: Text(
                    '\u{1F525} Dikkat: Ba\u015ftan ba\u015flarsan \u015eefin Serisi (x$winStreak) s\u0131f\u0131rlan\u0131r!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFFDE047),
                      fontSize: 11.2,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        canAfford ? const Color(0xFF16A34A) : const Color(0xFF475569),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  onPressed: onRescueWithGems,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const Text(
                        '\u2744\uFE0F Buzlar\u0131 K\u0131r & Koridor A\u00e7  (3 ',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5),
                      ),
                      const KafeDiamondIcon(size: 13),
                      Text(
                        canAfford ? ')' : ' - Yetersiz)',
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFFECACA),
                    side: const BorderSide(color: Color(0xFFF87171)),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  onPressed: onRestartLevel,
                  child: const Text(
                    '\u{1F504} B\u00f6l\u00fcm\u00fc Ba\u015ftan Ba\u015flat',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void showKafeChestRewardDialog(
  BuildContext context, {
  required String title,
  required String subtitle,
  required int gems,
  Color chestColor = const Color(0xFFF59E0B),
}) {
  showDialog<void>(
    context: context,
    builder: (BuildContext ctx) => _ChestCelebrationDialog(
      title: title,
      subtitle: subtitle,
      gems: gems,
      chestColor: chestColor,
    ),
  );
}

class _ChestCelebrationDialog extends StatefulWidget {
  final String title;
  final String subtitle;
  final int gems;
  final Color chestColor;

  const _ChestCelebrationDialog({
    required this.title,
    required this.subtitle,
    required this.gems,
    required this.chestColor,
  });

  @override
  State<_ChestCelebrationDialog> createState() => _ChestCelebrationDialogState();
}

class _ChestCelebrationDialogState extends State<_ChestCelebrationDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 308),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0xFF1E3A8A), Color(0xFF0F172A)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFFBBF24), width: 3),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFFEF08A), fontSize: 17.5, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 5),
              Text(
                widget.subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 11.8, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: 116,
                height: 116,
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (BuildContext context, Widget? child) {
                    final double bounce = 1.0 + sin(_ctrl.value * pi * 2) * 0.07;
                    return Transform.scale(
                      scale: bounce,
                      child: Center(
                        child: KafeChestBoxIcon(size: 74, primary: widget.chestColor, unlocked: true),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFF0C4A6E),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: const Color(0xFF38BDF8), width: 1.5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const KafeDiamondIcon(size: 17),
                    const SizedBox(width: 6),
                    Text(
                      '+${widget.gems} Elmas',
                      style: const TextStyle(color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 13),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('HAR\u0130KA \u2022 TOPLA!', style: TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class KafeChestBoxIcon extends StatelessWidget {
  final double size;
  final Color primary;
  final bool unlocked;

  const KafeChestBoxIcon({
    super.key,
    required this.size,
    required this.primary,
    this.unlocked = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _ChestBoxPainter(primary: primary, unlocked: unlocked)),
    );
  }
}

class _ChestBoxPainter extends CustomPainter {
  final Color primary;
  final bool unlocked;
  const _ChestBoxPainter({required this.primary, required this.unlocked});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    const Color gold = Color(0xFFFBBF24);

    final RRect base = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.10, h * 0.42, w * 0.80, h * 0.46),
      Radius.circular(w * 0.12),
    );
    canvas.drawRRect(base, Paint()..color = primary);
    canvas.drawRRect(base, Paint()..style = PaintingStyle.stroke..strokeWidth = w * 0.06..color = gold);

    final RRect lid = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, h * (unlocked ? 0.11 : 0.18), w * 0.84, h * 0.28),
      Radius.circular(w * 0.14),
    );
    canvas.drawRRect(lid, Paint()..color = primary);
    canvas.drawRRect(lid, Paint()..style = PaintingStyle.stroke..strokeWidth = w * 0.06..color = gold);

    canvas.drawRect(
      Rect.fromCenter(center: Offset(w * 0.50, h * 0.55), width: w * 0.16, height: h * 0.58),
      Paint()..color = gold,
    );
    final RRect lock = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w * 0.50, h * 0.46), width: w * 0.22, height: h * 0.22),
      Radius.circular(w * 0.05),
    );
    canvas.drawRRect(lock, Paint()..color = unlocked ? const Color(0xFF38BDF8) : gold);
  }

  @override
  bool shouldRepaint(covariant _ChestBoxPainter oldDelegate) =>
      oldDelegate.primary != primary || oldDelegate.unlocked != unlocked;
}

class KafeRoyalLiveStrip extends StatelessWidget {
  final KafeRoyalController controller;
  final int level;
  final int score;
  final int combo;
  final String playerNick;
  final VoidCallback onOpenLeaderboard;
  final VoidCallback? onOpenDailyCup;
  final String dailyCupSummary;
  final bool dailyCupUnlocked;

  const KafeRoyalLiveStrip({
    super.key,
    required this.controller,
    required this.level,
    required this.score,
    required this.combo,
    required this.playerNick,
    required this.onOpenLeaderboard,
    this.onOpenDailyCup,
    this.dailyCupSummary = '',
    this.dailyCupUnlocked = false,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ValueListenableBuilder<int>(
        valueListenable: controller.hudTick,
        builder: (BuildContext context, int tick, Widget? child) =>
            _buildStripBody(context),
      ),
    );
  }

  Widget _buildStripBody(BuildContext context) {
    if (!controller.liveEventsEnabled) return const SizedBox.shrink();
    final LeaderboardRow? rival = controller.nextTargetRival(score, playerNick);
    final String diffBadge = KafeRoyalController.levelDifficultyBadge(level);
    final bool comboActive = combo >= 2 && controller.comboRatio > 0.02;
    final bool showRushBar =
        level >= KafeRoyalController.kUnlockRushAndIce && controller.rushWavesLeft > 0;

    return Container(
      margin: const EdgeInsets.fromLTRB(9, 5, 9, 0),
      padding: const EdgeInsets.fromLTRB(6, 5, 6, 5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF3B2110), Color(0xFF2B1609)],
        ),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFC8924F), width: 1.2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: _eventChip(
                  title: 'G\u00f6revler',
                  sub: level < KafeRoyalController.kUnlockMissions
                      ? 'SV ${KafeRoyalController.kUnlockMissions}'
                      : '${controller.scrolls}/1000',
                  icon: Icons.assignment_turned_in_rounded,
                  accent: const Color(0xFF0D9488),
                  locked: level < KafeRoyalController.kUnlockMissions,
                  alert: controller.hasClaimableMission(level),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (BuildContext ctx) =>
                        KafeWeeklyMissionsModal(controller: controller, level: level),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: _eventChip(
                  title: 'Zirve',
                  sub: level < KafeRoyalController.kUnlockClimb
                      ? 'SV ${KafeRoyalController.kUnlockClimb}'
                      : '${controller.climbPoints}p',
                  icon: Icons.flight_takeoff_rounded,
                  accent: const Color(0xFF0284C7),
                  locked: level < KafeRoyalController.kUnlockClimb,
                  alert: controller.hasClaimableClimb(level),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (BuildContext ctx) =>
                        KafeSkyClimbModal(controller: controller, level: level),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: _eventChip(
                  title: 'Yar\u0131\u015f',
                  sub: level < KafeRoyalController.kUnlockRace
                      ? 'SV ${KafeRoyalController.kUnlockRace}'
                      : '#${controller.currentRaceRank(playerNick)} S\u0131ra',
                  icon: Icons.flag_rounded,
                  accent: const Color(0xFF2563EB),
                  locked: level < KafeRoyalController.kUnlockRace,
                  alert: controller.hasClaimableRace(level),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (BuildContext ctx) => KafeBaristaRaceModal(
                      controller: controller,
                      level: level,
                      playerNick: playerNick,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: _eventChip(
                  title: 'Hazine',
                  sub: level < KafeRoyalController.kUnlockTreasure
                      ? 'SV ${KafeRoyalController.kUnlockTreasure}'
                      : '${controller.treasurePoints}/1200',
                  icon: Icons.explore_rounded,
                  accent: const Color(0xFF15803D),
                  locked: level < KafeRoyalController.kUnlockTreasure,
                  alert: controller.hasClaimableTreasure(level),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (BuildContext ctx) => KafeTeamTreasureModal(
                      controller: controller,
                      level: level,
                      playerNick: playerNick,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (comboActive)
            Container(
              height: 18,
              padding: const EdgeInsets.symmetric(horizontal: 7),
              decoration: BoxDecoration(
                color: const Color(0xFF1C0D06),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Row(
                children: <Widget>[
                  Text(
                    '\u26a1 KOMBO x$combo',
                    style: const TextStyle(
                      color: Color(0xFFFDE047),
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: controller.comboRatio,
                        minHeight: 7,
                        backgroundColor: const Color(0xFF3F2312),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFFFB7185),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            GestureDetector(
              onTap: onOpenLeaderboard,
              child: Container(
                height: 18,
                padding: const EdgeInsets.symmetric(horizontal: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFF1F1007),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  children: <Widget>[
                    if (diffBadge.isNotEmpty) ...<Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDC2626),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          diffBadge,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8.8,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                    ] else if (controller.winStreak > 0) ...<Widget>[
                      Text(
                        '\u{1F525} Seri x${controller.winStreak}',
                        style: const TextStyle(
                          color: Color(0xFFFBBF24),
                          fontSize: 9.8,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 6),
                    ] else ...<Widget>[
                      Text(
                        KafeRoyalController.chefTitleForLevel(level),
                        style: const TextStyle(
                          color: Color(0xFFFDE68A),
                          fontSize: 9.8,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: Text(
                        controller.activeBannerText ??
                            (rival != null
                                ? '\u{1F3AF} Hedef #${rival.rank} ${rival.nickname}: ${rival.score - score} puan'
                                : '\u{1F3C6} Haftal\u0131k Podyum Yar\u0131\u015f\u0131 \u2022 S\u0131ralamay\u0131 G\u00f6r'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: controller.activeBannerText != null
                              ? const Color(0xFF86EFAC)
                              : const Color(0xFFE2E8F0),
                          fontSize: 9.8,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (onOpenDailyCup != null) ...<Widget>[
            const SizedBox(height: 4),
            GestureDetector(
              onTap: onOpenDailyCup,
              child: Container(
                height: 21,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: dailyCupUnlocked
                        ? const <Color>[Color(0xFF1E3A8A), Color(0xFF0F766E)]
                        : const <Color>[Color(0xFF443327), Color(0xFF2E2118)],
                  ),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: dailyCupUnlocked
                        ? const Color(0xFFFBBF24)
                        : const Color(0xFF785A40),
                    width: 1.0,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      dailyCupUnlocked
                          ? Icons.emoji_events_rounded
                          : Icons.lock_rounded,
                      size: 12.5,
                      color: const Color(0xFFFDE047),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'G\u00fcn\u00fcn Turnuvas\u0131 (10:00)',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9.6,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        dailyCupSummary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: Color(0xFFFEF08A),
                          fontSize: 9.2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: dailyCupUnlocked
                            ? const Color(0xFF16A34A)
                            : const Color(0xFF57534E),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        dailyCupUnlocked ? 'OYNA \u25B8' : 'SV 10',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (showRushBar) ...<Widget>[
            const SizedBox(height: 4),
            Container(
              height: 18,
              padding: const EdgeInsets.symmetric(horizontal: 7),
              decoration: BoxDecoration(
                color: const Color(0xFF280D09),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: const Color(0xFF991B1B), width: 0.9),
              ),
              child: Row(
                children: <Widget>[
                  Text(
                    '\u{1F6A8} Servis (${controller.rushWavesLeft})',
                    style: const TextStyle(
                      color: Color(0xFFFCA5A5),
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: controller.rushProgress,
                        minHeight: 6,
                        backgroundColor: const Color(0xFF451A03),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          controller.rushProgress > 0.72
                              ? const Color(0xFFEF4444)
                              : const Color(0xFFF59E0B),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${controller.rushSecondsRemaining}sn \u2022 Bo\u015f:${controller.emptySlidesUntilRush}',
                    style: const TextStyle(
                      color: Color(0xFFFEF08A),
                      fontSize: 9.2,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _eventChip({
    required String title,
    required String sub,
    required IconData icon,
    required Color accent,
    required bool locked,
    required bool alert,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3.5),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: locked
                    ? const <Color>[Color(0xFF574538), Color(0xFF3E2F25)]
                    : <Color>[accent, Color.lerp(accent, Colors.black, 0.32)!],
              ),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: alert ? const Color(0xFFFEF08A) : const Color(0x55FFFFFF),
                width: alert ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  locked ? Icons.lock_rounded : icon,
                  size: 13,
                  color: const Color(0xFFFEF9C3),
                ),
                const SizedBox(width: 3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          height: 1.05,
                        ),
                      ),
                      Text(
                        alert ? '\u00d6D\u00dcL AL!' : sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: alert
                              ? const Color(0xFFFEF08A)
                              : const Color(0xFFE2E8F0),
                          fontSize: 8.6,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (alert)
            Positioned(
              top: -4,
              right: -3,
              child: Container(
                width: 13,
                height: 13,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFFEF4444),
                  shape: BoxShape.circle,
                ),
                child: const Text(
                  '!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    height: 1.0,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
Widget _royalModalHeader(
  BuildContext context, {
  required String title,
  required String timerText,
  required List<Color> bannerColors,
}) {
  return Stack(
    clipBehavior: Clip.none,
    alignment: Alignment.center,
    children: <Widget>[
      Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 32),
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: bannerColors),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFBBF24), width: 2.2),
            ),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 16.5, fontWeight: FontWeight.w900),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF991B1B),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: const Color(0xFFFDE68A), width: 1.2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(Icons.schedule_rounded, size: 12, color: Color(0xFFFDE047)),
                  const SizedBox(width: 4),
                  Text(timerText, style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w900)),
                ],
              ),
            ),
          ),
        ],
      ),
      Positioned(
        top: -4,
        right: -4,
        child: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: const Color(0xFFDC2626),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFFDE68A), width: 2),
            ),
            child: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
          ),
        ),
      ),
    ],
  );
}

class KafeWeeklyMissionsModal extends StatefulWidget {
  final KafeRoyalController controller;
  final int level;
  const KafeWeeklyMissionsModal({super.key, required this.controller, required this.level});

  @override
  State<KafeWeeklyMissionsModal> createState() => _KafeWeeklyMissionsModalState();
}

class _KafeWeeklyMissionsModalState extends State<KafeWeeklyMissionsModal> {
  int _selectedDay = DateTime.now().weekday.clamp(1, 7);

  @override
  Widget build(BuildContext context) {
    final KafeRoyalController c = widget.controller;
    final bool locked = widget.level < KafeRoyalController.kUnlockMissions;
    const List<Color> chestCols = <Color>[Color(0xFF94A3B8), Color(0xFF3B82F6), Color(0xFFA855F7), Color(0xFFF59E0B)];

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 348, maxHeight: 545),
        child: Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0xFF0F766E), Color(0xFF115E59)],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFFBBF24), width: 3),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _royalModalHeader(
                context,
                title: 'Haftal\u0131k G\u00f6revler',
                timerText: KafeRoyalController.weeklyCountdownLabel(),
                bannerColors: const <Color>[Color(0xFF14B8A6), Color(0xFF0F766E)],
              ),
              if (locked)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: const Color(0xFF78350F), borderRadius: BorderRadius.circular(10)),
                  child: const Text(
                    '\u{1F512} SV ${KafeRoyalController.kUnlockMissions} oldu\u011funda aktif olur (\u00d6nizleme)',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFFEF08A), fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF8C4316),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFF59E0B), width: 1.4),
                ),
                child: Column(
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: (c.scrolls / 1000.0).clamp(0.0, 1.0),
                        minHeight: 10,
                        backgroundColor: const Color(0xFF3E1D08),
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF22C55E)),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: const Color(0xFF0D9488), borderRadius: BorderRadius.circular(8)),
                          child: Text('\u{1F4DC} ${c.scrolls}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11.5)),
                        ),
                        for (int i = 0; i < KafeRoyalController.kWeeklyChestSteps.length; i++)
                          _buildChestStop(step: KafeRoyalController.kWeeklyChestSteps[i], color: chestCols[i], locked: locked),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: KafeRoyalController.kDailyMissions.length,
                  separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 6),
                  itemBuilder: (BuildContext context, int idx) {
                    final KafeMissionItem m = KafeRoyalController.kDailyMissions[idx];
                    final int cur = min(m.target, c.missionProgress(m.id));
                    final bool done = cur >= m.target;
                    final bool claimed = c.isMissionClaimed(m.id);

                    return Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8EB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFD6B88D)),
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(color: m.badgeColor, borderRadius: BorderRadius.circular(9)),
                            child: Icon(m.icon, color: Colors.white, size: 19),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(m.title, style: const TextStyle(color: Color(0xFF3E2210), fontSize: 11.6, fontWeight: FontWeight.w900)),
                                const SizedBox(height: 4),
                                Stack(
                                  alignment: Alignment.center,
                                  children: <Widget>[
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(99),
                                      child: LinearProgressIndicator(
                                        value: (cur / m.target).clamp(0.0, 1.0),
                                        minHeight: 13,
                                        backgroundColor: const Color(0xFF334155),
                                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF22C55E)),
                                      ),
                                    ),
                                    Text('$cur/${m.target}', style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w900)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: (!locked && done && !claimed)
                                ? () {
                                    c.claimMission(m);
                                    setState(() {});
                                  }
                                : null,
                            child: Container(
                              width: 52,
                              height: 38,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: claimed
                                    ? const Color(0xFFF59E0B)
                                    : (done && !locked ? const Color(0xFF16A34A) : const Color(0xFF0EA5E9)),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: claimed
                                  ? const Icon(Icons.check_rounded, color: Colors.white, size: 22)
                                  : Text(
                                      done && !locked ? 'AL' : '\u{1F4DC}\nx${m.scrolls}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(color: Colors.white, fontSize: 10.2, fontWeight: FontWeight.w900, height: 1.05),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  for (int d = 1; d <= 7; d++)
                    Expanded(
                      child: GestureDetector(
                        onTap: d <= DateTime.now().weekday ? () => setState(() => _selectedDay = d) : null,
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 1.5),
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          decoration: BoxDecoration(
                            color: _selectedDay == d ? const Color(0xFF22C55E) : const Color(0xFF0F766E),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: _selectedDay == d ? const Color(0xFFFDE047) : const Color(0xFF2DD4BF)),
                          ),
                          child: Column(
                            children: <Widget>[
                              const Text('G\u00fcn', style: TextStyle(color: Colors.white, fontSize: 8.8, fontWeight: FontWeight.w800)),
                              Text(
                                d <= DateTime.now().weekday ? '$d' : '\u{1F512}',
                                style: const TextStyle(color: Color(0xFFFEF08A), fontSize: 10.5, fontWeight: FontWeight.w900),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChestStop({required int step, required Color color, required bool locked}) {
    final KafeRoyalController c = widget.controller;
    final bool claimed = c.isWeeklyChestClaimed(step);
    final bool ready = !locked && !claimed && c.scrolls >= step;

    return GestureDetector(
      onTap: ready
          ? () {
              final int gems = c.claimWeeklyChest(step, widget.level);
              setState(() {});
              if (gems > 0) {
                showKafeChestRewardDialog(
                  context,
                  title: 'Haftal\u0131k Sand\u0131k A\u00e7\u0131ld\u0131!',
                  subtitle: '$step Par\u015f\u00f6men Hedefi Tamamland\u0131',
                  gems: gems,
                  chestColor: color,
                );
              }
            }
          : null,
      child: Column(
        children: <Widget>[
          KafeChestBoxIcon(size: 32, primary: color, unlocked: claimed || ready),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
            decoration: BoxDecoration(
              color: ready ? const Color(0xFF16A34A) : const Color(0xFF431407),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              claimed ? '\u2713' : (ready ? 'AL!' : '$step'),
              style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}

class KafeSkyClimbModal extends StatefulWidget {
  final KafeRoyalController controller;
  final int level;
  const KafeSkyClimbModal({super.key, required this.controller, required this.level});

  @override
  State<KafeSkyClimbModal> createState() => _KafeSkyClimbModalState();
}

class _KafeSkyClimbModalState extends State<KafeSkyClimbModal> {
  @override
  Widget build(BuildContext context) {
    final KafeRoyalController c = widget.controller;
    final bool locked = widget.level < KafeRoyalController.kUnlockClimb;
    final List<int> steps = c.currentClimbSteps.reversed.toList();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 336, maxHeight: 510),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0xFF0284C7), Color(0xFF38BDF8), Color(0xFFBAE6FD)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFF59E0B), width: 3),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _royalModalHeader(
                context,
                title: 'Zirve Servisi \u2022 Kule ${c.climbTier}',
                timerText: KafeRoyalController.dailyCountdownLabel(),
                bannerColors: const <Color>[Color(0xFF2563EB), Color(0xFF1D4ED8)],
              ),
              if (locked)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: const Color(0xCC1E293B), borderRadius: BorderRadius.circular(10)),
                  child: const Text(
                    '\u{1F512} SV ${KafeRoyalController.kUnlockClimb} oldu\u011funda Zirve t\u0131rman\u0131\u015f\u0131 ba\u015flar!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFFEF08A), fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(color: const Color(0xFF0F172A), borderRadius: BorderRadius.circular(99)),
                child: Text(
                  '\u{1F388} Kule Puan\u0131: ${c.climbPoints} / ${c.currentClimbSteps.last}',
                  style: const TextStyle(color: Color(0xFFFEF08A), fontSize: 12, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: steps.length,
                  separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 7),
                  itemBuilder: (BuildContext context, int idx) {
                    final int step = steps[idx];
                    final bool reached = c.climbPoints >= step;
                    final bool claimed = c.isClimbStepClaimed(step);
                    final bool canClaim = !locked && reached && !claimed;
                    final int rewardPreview =
                        (8 + c.currentClimbSteps.indexOf(step) * 6) * KafeRoyalController.chestGemScale(widget.level);

                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                      decoration: BoxDecoration(
                        color: reached ? const Color(0xFFECFDF5) : const Color(0xEFFFFFFF),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: reached ? const Color(0xFF16A34A) : const Color(0xFF93C5FD), width: 2),
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 40,
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: reached ? const Color(0xFF16A34A) : const Color(0xFFF59E0B),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Text('$step', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Row(
                              children: <Widget>[
                                KafeChestBoxIcon(
                                  size: 28,
                                  primary: idx == 0 ? const Color(0xFFF59E0B) : const Color(0xFF3B82F6),
                                  unlocked: reached,
                                ),
                                const SizedBox(width: 7),
                                Text('+$rewardPreview Elmas Paketi', style: const TextStyle(color: Color(0xFF1E293B), fontSize: 12, fontWeight: FontWeight.w900)),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: canClaim
                                ? () {
                                    final int gems = c.claimClimbStep(step, widget.level);
                                    setState(() {});
                                    if (gems > 0) {
                                      showKafeChestRewardDialog(
                                        context,
                                        title: 'Zirve Dura\u011f\u0131 \u00d6d\u00fcl\u00fc!',
                                        subtitle: '$step Puan Basama\u011f\u0131na Ula\u015ft\u0131n',
                                        gems: gems,
                                      );
                                    }
                                  }
                                : null,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
                              decoration: BoxDecoration(
                                color: claimed
                                    ? const Color(0xFF94A3B8)
                                    : (canClaim ? const Color(0xFF16A34A) : const Color(0xFFCBD5E1)),
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Text(claimed ? 'ALINDI' : 'AL', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11.5)),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class KafeBaristaRaceModal extends StatefulWidget {
  final KafeRoyalController controller;
  final int level;
  final String playerNick;

  const KafeBaristaRaceModal({
    super.key,
    required this.controller,
    required this.level,
    required this.playerNick,
  });

  @override
  State<KafeBaristaRaceModal> createState() => _KafeBaristaRaceModalState();
}

class _KafeBaristaRaceModalState extends State<KafeBaristaRaceModal> {
  @override
  Widget build(BuildContext context) {
    final KafeRoyalController c = widget.controller;
    final bool locked = widget.level < KafeRoyalController.kUnlockRace;
    final List<KafeRacerEntry> racers = c.buildRaceStandings(widget.playerNick);
    final bool canClaim = c.hasClaimableRace(widget.level);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 348),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0xFF38BDF8), Color(0xFF0284C7), Color(0xFF1E3A8A)],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFFBBF24), width: 3),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _royalModalHeader(
                context,
                title: 'Barista Yar\u0131\u015f\u0131 \u2022 Tur ${c.raceRound}',
                timerText: KafeRoyalController.dailyCountdownLabel(),
                bannerColors: const <Color>[Color(0xFF1E3A8A), Color(0xFF172554)],
              ),
              if (locked)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: const Color(0xCC0F172A), borderRadius: BorderRadius.circular(10)),
                  child: const Text(
                    '\u{1F512} SV ${KafeRoyalController.kUnlockRace} oldu\u011funda 5 ki\u015filik canl\u0131 yar\u0131\u015f a\u00e7\u0131l\u0131r!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFFEF08A), fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  for (int i = racers.length - 1; i >= 0; i--)
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 3),
                        decoration: BoxDecoration(
                          color: racers[i].isMe ? const Color(0xFF84CC16) : const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: i == 0 ? const Color(0xFFFBBF24) : const Color(0xFF475569),
                            width: i == 0 ? 2.2 : 1.2,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(Icons.person_pin_rounded, size: 22, color: Color(0xFF1E293B)),
                            const SizedBox(height: 2),
                            Text(
                              racers[i].name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 9.2, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                            ),
                            Text('${racers[i].points}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Color(0xFF1E293B))),
                            const SizedBox(height: 2),
                            CircleAvatar(
                              radius: 9,
                              backgroundColor: i == 0 ? const Color(0xFFD97706) : const Color(0xFF0284C7),
                              child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(width: 4),
                  Container(
                    width: 68,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFB91C1C),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFDE047), width: 2),
                    ),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          'B\u00fcy\u00fck \u00d6d\u00fcl',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xFFFEF08A), fontSize: 9.2, fontWeight: FontWeight.w900),
                        ),
                        SizedBox(height: 4),
                        KafeChestBoxIcon(size: 38, primary: Color(0xFF2563EB), unlocked: true),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF172554),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFBBF24)),
                ),
                child: Column(
                  children: <Widget>[
                    Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: (c.raceMyPoints / c.raceTarget).clamp(0.0, 1.0),
                            minHeight: 16,
                            backgroundColor: const Color(0xFF0F172A),
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF22C55E)),
                          ),
                        ),
                        Text(
                          '${c.raceMyPoints} / ${c.raceTarget}',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                    if (canClaim) ...<Widget>[
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
                          onPressed: () {
                            final int gems = c.claimRaceGrandPrize(widget.level);
                            setState(() {});
                            if (gems > 0) {
                              showKafeChestRewardDialog(
                                context,
                                title: '1. S\u0131ra B\u00fcy\u00fck \u00d6d\u00fcl\u00fc!',
                                subtitle: 'Barista Yar\u0131\u015f\u0131n\u0131 Lider Tamamlad\u0131n!',
                                gems: gems,
                                chestColor: const Color(0xFF2563EB),
                              );
                            }
                          },
                          child: const Text('B\u00dcY\u00dcK \u00d6D\u00dcL\u00dc AL!', style: TextStyle(fontWeight: FontWeight.w900)),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class KafeTeamTreasureModal extends StatefulWidget {
  final KafeRoyalController controller;
  final int level;
  final String playerNick;

  const KafeTeamTreasureModal({
    super.key,
    required this.controller,
    required this.level,
    required this.playerNick,
  });

  @override
  State<KafeTeamTreasureModal> createState() => _KafeTeamTreasureModalState();
}

class _KafeTeamTreasureModalState extends State<KafeTeamTreasureModal> {
  @override
  Widget build(BuildContext context) {
    final KafeRoyalController c = widget.controller;
    final bool locked = widget.level < KafeRoyalController.kUnlockTreasure;
    const List<Color> cols = <Color>[Color(0xFFB45309), Color(0xFF2563EB), Color(0xFF9333EA)];

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0xFF166534), Color(0xFF5C2D16)],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFFBBF24), width: 3),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _royalModalHeader(
                context,
                title: 'Kafe Hazinesi \u2022 Tur ${c.treasureRound}',
                timerText: KafeRoyalController.weeklyCountdownLabel(),
                bannerColors: const <Color>[Color(0xFF15803D), Color(0xFF14532D)],
              ),
              if (locked)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: const Color(0xCC1E293B), borderRadius: BorderRadius.circular(10)),
                  child: const Text(
                    '\u{1F512} SV ${KafeRoyalController.kUnlockTreasure} oldu\u011funda Kafe Hazinesi a\u00e7\u0131l\u0131r!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFFEF08A), fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFF14532D),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF4ADE80)),
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: const Color(0xFFDC2626), borderRadius: BorderRadius.circular(6)),
                      child: const Text('TR', style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w900)),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        widget.playerNick.isEmpty ? 'GORP Ekibi' : widget.playerNick,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
                      ),
                    ),
                    Text('\u2638 ${c.treasurePoints} / 1200', style: const TextStyle(color: Color(0xFFFDE047), fontWeight: FontWeight.w900, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF9A4E1C),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFF59E0B)),
                ),
                child: Column(
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: (c.treasurePoints / 1200.0).clamp(0.0, 1.0),
                        minHeight: 11,
                        backgroundColor: const Color(0xFF1E293B),
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF22C55E)),
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: <Widget>[
                        for (int i = 0; i < KafeRoyalController.kTreasureSteps.length; i++)
                          _treasureStop(step: KafeRoyalController.kTreasureSteps[i], color: cols[i], locked: locked),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _treasureStop({required int step, required Color color, required bool locked}) {
    final KafeRoyalController c = widget.controller;
    final bool claimed = c.isTreasureClaimed(step);
    final bool ready = !locked && !claimed && c.treasurePoints >= step;

    return GestureDetector(
      onTap: ready
          ? () {
              final int gems = c.claimTreasureChest(step, widget.level);
              setState(() {});
              if (gems > 0) {
                showKafeChestRewardDialog(
                  context,
                  title: 'Kafe Hazinesi A\u00e7\u0131ld\u0131!',
                  subtitle: '$step Hazine Puan\u0131 Tamamland\u0131',
                  gems: gems,
                  chestColor: color,
                );
              }
            }
          : null,
      child: Column(
        children: <Widget>[
          KafeChestBoxIcon(size: 40, primary: color, unlocked: claimed || ready),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
            decoration: BoxDecoration(
              color: ready ? const Color(0xFF16A34A) : const Color(0xFF5C2D16),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              claimed ? '\u2713' : (ready ? 'AL!' : '$step'),
              style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}

class KafeRoyalSettingsModal extends StatefulWidget {
  final KafeRoyalController controller;
  final int level;
  final bool soundMuted;
  final VoidCallback onToggleSound;
  final VoidCallback onOpenCloudSave;
  final VoidCallback onOpenLeaderboard;

  const KafeRoyalSettingsModal({
    super.key,
    required this.controller,
    required this.level,
    required this.soundMuted,
    required this.onToggleSound,
    required this.onOpenCloudSave,
    required this.onOpenLeaderboard,
  });

  @override
  State<KafeRoyalSettingsModal> createState() => _KafeRoyalSettingsModalState();
}

class _KafeRoyalSettingsModalState extends State<KafeRoyalSettingsModal> {
  late bool _muted;

  @override
  void initState() {
    super.initState();
    _muted = widget.soundMuted;
  }

  @override
  Widget build(BuildContext context) {
    final KafeRoyalController c = widget.controller;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 336),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0xFF0369A1), Color(0xFF1E293B)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFF59E0B), width: 3),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _royalModalHeader(
                context,
                title: 'Ayarlar',
                timerText: 'SV ${widget.level} \u2022 ${KafeRoyalController.chefTitleForLevel(widget.level)}',
                bannerColors: const <Color>[Color(0xFF0284C7), Color(0xFF1E3A8A)],
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF334155),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF64748B)),
                ),
                child: Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _glossyToggle(
                            label: 'Ses',
                            value: !_muted,
                            onTap: () {
                              widget.onToggleSound();
                              setState(() => _muted = !_muted);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _glossyToggle(
                            label: 'Titre\u015fim',
                            value: c.hapticsEnabled,
                            onTap: () {
                              c.toggleHaptics();
                              setState(() {});
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _glossyToggle(
                            label: 'Tarif \u015eeridi',
                            value: c.showRecipeStrip,
                            onTap: () {
                              c.toggleRecipeStrip();
                              setState(() {});
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _glossyToggle(
                            label: 'Canl\u0131 Etkinlikler',
                            value: c.liveEventsEnabled,
                            onTap: () {
                              c.toggleLiveEvents();
                              setState(() {});
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 11),
              _glossyBigBtn(
                label: '\u{1F4BE}  \u0130lerlemeni Kaydet',
                colors: const <Color>[Color(0xFF0EA5E9), Color(0xFF0369A1)],
                onTap: () {
                  Navigator.of(context).pop();
                  widget.onOpenCloudSave();
                },
              ),
              const SizedBox(height: 8),
              _glossyBigBtn(
                label: '\u{1F5FA}  Sonsuz Seviye & Kilit Haritas\u0131',
                colors: const <Color>[Color(0xFF22C55E), Color(0xFF15803D)],
                onTap: () => _showEndlessRoadmap(context),
              ),
              const SizedBox(height: 8),
              _glossyBigBtn(
                label: '\u{1F3C6}  Haftal\u0131k Podyum Panosu',
                colors: const <Color>[Color(0xFFF59E0B), Color(0xFFB45309)],
                onTap: () {
                  Navigator.of(context).pop();
                  widget.onOpenLeaderboard();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _glossyToggle({required String label, required bool value, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: <Widget>[
          Text(label, style: const TextStyle(color: Color(0xFFFEF3C7), fontSize: 11.2, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Container(
            height: 30,
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              color: value ? const Color(0xFF16A34A) : const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFF59E0B), width: 1.6),
            ),
            child: Row(
              children: <Widget>[
                if (value)
                  const Expanded(
                    child: Text('A\u00e7\u0131k', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w900)),
                  ),
                Container(
                  width: 34,
                  decoration: BoxDecoration(
                    color: value ? const Color(0xFF0284C7) : const Color(0xFF64748B),
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
                if (!value)
                  const Expanded(
                    child: Text('Kapal\u0131', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 10, fontWeight: FontWeight.w800)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _glossyBigBtn({required String label, required List<Color> colors, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: const Color(0x55FFFFFF), width: 1.4),
        ),
        child: Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w900)),
      ),
    );
  }

  void _showEndlessRoadmap(BuildContext context) {
    const List<List<String>> milestones = <List<String>>[
      <String>['SV 1-3', 'I\u015f\u0131kl\u0131 Koridor Rehberi (\u00d6\u011fretici)'],
      <String>['SV 4+', 'Canl\u0131 Rakip Radar\u0131 & Eriyen Kombo S\u00fcre Bar\u0131'],
      <String>['SV 5+', 'Haftal\u0131k G\u00f6revler (4 Sand\u0131k) + Her 5 SV Zor Servis (2X)'],
      <String>['SV 10+', 'G\u00fcn\u00fcn Ortak Turnuva Kupas\u0131 (10:00) + Zirve Kulesi + 3X'],
      <String>['SV 12+', 'Buzlu M\u00fch\u00fcrl\u00fc Kutular & Yo\u011fun Servis Dalgalar\u0131'],
      <String>['SV 15+', '15 Sn Acil Sipari\u015fler (+180 Puan & +2 Elmas)'],
      <String>['SV 18+', '5 Ki\u015filik Canl\u0131 Barista Yar\u0131\u015f\u0131 (B\u00fcy\u00fck \u00d6d\u00fcl)'],
      <String>['SV 28+', '\u015eefin Kazanma Serisi (\u00dcst \u00dcste Galibiyet Bonusu)'],
      <String>['SV 40+', 'Kafe Hazinesi (400 / 800 / 1200 Sand\u0131k D\u00f6ng\u00fcs\u00fc)'],
      <String>['SV 50..\u221e', 'Her 25 Seviyede Yeni Unvan & Katlanan Elmas \u00d6d\u00fcl\u00fc'],
    ];

    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => Dialog(
        backgroundColor: const Color(0xFFFDF8EE),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFD97706), width: 2.5),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 336, maxHeight: 470),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: Text(
                        '\u{1F5FA} Sonsuz Seviye Yol Haritas\u0131',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF3E2210)),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: milestones.length,
                    separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 6),
                    itemBuilder: (BuildContext context, int i) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: const Color(0xFFE5D3B8)),
                        ),
                        child: Row(
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(color: const Color(0xFFD97706), borderRadius: BorderRadius.circular(8)),
                              child: Text(milestones[i][0], style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w900)),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(milestones[i][1], style: const TextStyle(color: Color(0xFF3E2210), fontSize: 11.5, fontWeight: FontWeight.w800)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}