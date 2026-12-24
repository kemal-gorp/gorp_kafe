import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dust_smoke_fx.dart';
import 'gorp_platform.dart';

class KafeCupTileSpec {
  final int cellIndex;
  final int familyId;
  final int stage;
  final bool frozen;

  const KafeCupTileSpec({
    required this.cellIndex,
    required this.familyId,
    required this.stage,
    this.frozen = false,
  });
}

class KafeCupStandingRow {
  final int rank;
  final String nickname;
  final int score;
  final double seconds;
  final int moves;
  final bool isMe;

  const KafeCupStandingRow({
    required this.rank,
    required this.nickname,
    required this.score,
    required this.seconds,
    required this.moves,
    required this.isMe,
  });
}

class KafeCupFinishReport {
  final int baseScore;
  final int timeBonus;
  final double moveMultiplier;
  final int finalScore;
  final double elapsedSeconds;
  final int totalMoves;
  final int rank;
  final int totalPlayers;
  final String leaderName;
  final int leaderScore;
  final double secondsToLeader;
  final int movesToLeader;
  final double leadSecondsOverSecond;
  final String runnerUpName;
  final int netCareerGain;
  final int gemsAwarded;
  final bool isNewPersonalBest;

  const KafeCupFinishReport({
    required this.baseScore,
    required this.timeBonus,
    required this.moveMultiplier,
    required this.finalScore,
    required this.elapsedSeconds,
    required this.totalMoves,
    required this.rank,
    required this.totalPlayers,
    required this.leaderName,
    required this.leaderScore,
    required this.secondsToLeader,
    required this.movesToLeader,
    required this.leadSecondsOverSecond,
    required this.runnerUpName,
    required this.netCareerGain,
    required this.gemsAwarded,
    required this.isNewPersonalBest,
  });
}

class _CupDeterministicRng {
  int _state;

  _CupDeterministicRng(int seed)
      : _state = ((seed & 0x7fffffff) % 2147483646) + 1;

  int nextInt(int maxExclusive) {
    _state = (_state * 48271) % 2147483647;
    return _state % maxExclusive;
  }

  void shuffleList<T>(List<T> list) {
    for (int i = list.length - 1; i > 0; i--) {
      final int j = nextInt(i + 1);
      final T tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
  }
}

class KafeDailyCupController {
  static const String _kPrefsPrefix = 'gkf_daily_cup_v1_';
  static const int kUnlockLevel = 10;
  static const int kParMoves = 44;
  static const double kTimeBudgetSec = 150.0;

  final VoidCallback onChanged;

  int currentStage = 1;
  int runMoves = 0;
  int runBaseScore = 0;
  int penaltySeconds = 0;
  int _elapsedTenths = 0;
  Timer? _runTicker;
  bool isPaused = false;
  final ValueNotifier<int> clockTick = ValueNotifier<int>(0);

  int bestScoreToday = 0;
  double bestSecondsToday = 0.0;
  int bestMovesToday = 0;
  int attemptsToday = 0;
  bool participationGemClaimed = false;
  bool firstPlaceGemClaimed = false;
  String _loadedDayKey = '';

  String? cupBannerText;
  Timer? _bannerTimer;
  List<LeaderboardRow> _cachedDailyServer = <LeaderboardRow>[];
  List<LeaderboardRow> _cachedAlltimeServer = <LeaderboardRow>[];

  KafeDailyCupController({required this.onChanged});

  static DateTime _operationalDayNow() {
    final DateTime now = DateTime.now();
    if (now.hour < 10) {
      return DateTime(now.year, now.month, now.day)
          .subtract(const Duration(days: 1));
    }
    return DateTime(now.year, now.month, now.day);
  }

  static String currentDayKey() {
    final DateTime d = _operationalDayNow();
    final String mm = d.month.toString().padLeft(2, '0');
    final String dd = d.day.toString().padLeft(2, '0');
    return '${d.year}$mm$dd';
  }

  static int currentDaySeed() {
    final DateTime d = _operationalDayNow();
    return d.year * 10000 + d.month * 100 + d.day;
  }

  static String currentCupTitleCode() {
    final DateTime d = _operationalDayNow();
    final String dd = d.day.toString().padLeft(2, '0');
    final String mm = d.month.toString().padLeft(2, '0');
    return '$dd.$mm \u2022 Sabah 10:00 Ortak Tahta';
  }

  static String resetCountdownLabel() {
    final DateTime now = DateTime.now();
    DateTime next10 = DateTime(now.year, now.month, now.day, 10);
    if (!now.isBefore(next10)) {
      next10 = next10.add(const Duration(days: 1));
    }
    final Duration diff = next10.difference(now);
    final String hh = diff.inHours.toString().padLeft(2, '0');
    final String mm = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final String ss = (diff.inSeconds % 60).toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }

  double get liveElapsedSeconds => (_elapsedTenths / 10.0) + penaltySeconds;

  String get liveClockLabel {
    final double total = liveElapsedSeconds;
    final int mins = total ~/ 60;
    final double rem = total - (mins * 60);
    final String mm = mins.toString().padLeft(2, '0');
    final String ss = rem.toStringAsFixed(1).padLeft(4, '0');
    return '$mm:$ss';
  }

  Future<void> init(GorpKafePlatform platform) async {
    await _ensureDayLoaded();
    unawaited(refreshServerBoards(platform));
  }

  Future<void> refreshServerBoards(GorpKafePlatform platform) async {
    await _ensureDayLoaded();
    try {
      final List<LeaderboardRow> daily = await platform.fetchLeaderboard('daily');
      final List<LeaderboardRow> all = await platform.fetchLeaderboard('alltime');
      _cachedDailyServer = daily;
      _cachedAlltimeServer = all;
      onChanged();
    } catch (_) {}
  }

  Future<void> _ensureDayLoaded() async {
    final String key = currentDayKey();
    if (_loadedDayKey == key) return;
    _loadedDayKey = key;
    bestScoreToday = 0;
    bestSecondsToday = 0.0;
    bestMovesToday = 0;
    attemptsToday = 0;
    participationGemClaimed = false;
    firstPlaceGemClaimed = false;

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString('$_kPrefsPrefix$key');
      if (raw != null && raw.isNotEmpty) {
        final Object? decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          bestScoreToday = max(0, int.tryParse('${decoded['best'] ?? 0}') ?? 0);
          bestSecondsToday =
              max(0.0, double.tryParse('${decoded['sec'] ?? 0}') ?? 0.0);
          bestMovesToday = max(0, int.tryParse('${decoded['mov'] ?? 0}') ?? 0);
          attemptsToday = max(0, int.tryParse('${decoded['att'] ?? 0}') ?? 0);
          participationGemClaimed = decoded['pGem'] == true;
          firstPlaceGemClaimed = decoded['fGem'] == true;
        }
      }
    } catch (_) {}
  }

  Future<void> _saveToday() async {
    final String key = currentDayKey();
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        '$_kPrefsPrefix$key',
        jsonEncode(<String, dynamic>{
          'best': bestScoreToday,
          'sec': bestSecondsToday,
          'mov': bestMovesToday,
          'att': attemptsToday,
          'pGem': participationGemClaimed,
          'fGem': firstPlaceGemClaimed,
        }),
      );
    } catch (_) {}
  }

  void beginRun() {
    _ensureDayLoaded();
    currentStage = 1;
    runMoves = 0;
    runBaseScore = 0;
    penaltySeconds = 0;
    _elapsedTenths = 0;
    _runTicker?.cancel();
    _runTicker = Timer.periodic(const Duration(milliseconds: 100), (Timer t) {
      if (isPaused) return;
      _elapsedTenths++;
      if (_elapsedTenths % 2 == 0) {
        clockTick.value++;
      }
    });
    notifyCupBanner('\u{1F3C6} A\u015eAMA 1/3 \u2022 Herkese Ayn\u0131 Ortak Dizilim!');
  }

  void stopRunTimer() {
    _runTicker?.cancel();
    _runTicker = null;
  }

  void advanceToNextStage() {
    currentStage = (currentStage + 1).clamp(1, 3);
    final String tag = currentStage == 2
        ? '\u26A1 A\u015eAMA 2/3 \u2022 Buzlu Koridor Ba\u015flad\u0131!'
        : '\u{1F525} F\u0130NAL A\u015eAMASI 3/3 \u2022 Maksimum H\u0131z!';
    notifyCupBanner(tag);
  }

  void recordSlideMove() {
    runMoves++;
    onChanged();
  }

  void addExtraMoves(int extra) {
    runMoves += extra;
    notifyCupBanner('Kar\u0131\u015ft\u0131rma uyguland\u0131 (+$extra Hamle yaz\u0131ld\u0131)');
  }

  void addHintPenaltySeconds(int sec) {
    penaltySeconds += sec;
    clockTick.value++;
    notifyCupBanner('\u0130pucu kullan\u0131ld\u0131 (+${sec}sn s\u00fcre eklendi)');
  }

  String recordMergeAndFormatLabel({
    required bool isStarPop,
    required int combo,
  }) {
    runMoves++;
    final int base = isStarPop ? 360 : 120;
    final int comboBonus = max(0, combo - 1) * 45;
    final int pts = base + comboBonus;
    runBaseScore += pts;
    onChanged();
    return combo >= 2 ? 'x$combo +$pts' : '+$pts';
  }

  void notifyCupBanner(String msg) {
    cupBannerText = msg;
    _bannerTimer?.cancel();
    _bannerTimer = Timer(const Duration(milliseconds: 2800), () {
      cupBannerText = null;
      onChanged();
    });
    onChanged();
  }

  List<KafeCupTileSpec> generateStageSpecs({
    required int stage,
    required int totalCells,
    required int familyLimit,
    required bool Function(List<KafeCupTileSpec> candidate) verifySolvable,
  }) {
    final int daySeed = currentDaySeed();
    final _CupDeterministicRng rng =
        _CupDeterministicRng(daySeed * 31 + stage * 997);

    final List<List<int>> stageGroups = stage == 1
        ? const <List<int>>[
            <int>[1, 1, 2, 3],
            <int>[1, 1, 2, 3],
            <int>[2, 2, 3],
            <int>[2, 2, 3],
          ]
        : (stage == 2
            ? const <List<int>>[
                <int>[1, 1, 2, 3],
                <int>[1, 1, 2, 3],
                <int>[1, 1, 1, 1, 3],
                <int>[2, 2, 3],
                <int>[3, 3],
              ]
            : const <List<int>>[
                <int>[1, 1, 2, 3],
                <int>[1, 1, 1, 1, 3],
                <int>[1, 1, 2, 3],
                <int>[1, 1, 2, 3],
                <int>[2, 2, 3],
              ]);

    final int targetIce = stage == 1 ? 0 : (stage == 2 ? 2 : 3);
    final int safeFamPool = max(stageGroups.length, min(10, familyLimit));
    final List<int> famIds = List<int>.generate(safeFamPool, (int i) => i);
    rng.shuffleList(famIds);

    List<KafeCupTileSpec>? chosen;
    for (int attempt = 0; attempt < 40; attempt++) {
      final List<int> slots = List<int>.generate(totalCells, (int i) => i);
      rng.shuffleList(slots);

      final List<KafeCupTileSpec> raw = <KafeCupTileSpec>[];
      int cursor = 0;
      for (int g = 0; g < stageGroups.length; g++) {
        final int fam = famIds[(g + attempt) % famIds.length];
        for (final int stg in stageGroups[g]) {
          raw.add(
            KafeCupTileSpec(
              cellIndex: slots[cursor++],
              familyId: fam,
              stage: stg,
            ),
          );
        }
      }

      if (verifySolvable(raw)) {
        chosen = raw;
        break;
      }
    }

    chosen ??= <KafeCupTileSpec>[
      const KafeCupTileSpec(cellIndex: 0, familyId: 0, stage: 1),
      const KafeCupTileSpec(cellIndex: 1, familyId: 0, stage: 1),
      const KafeCupTileSpec(cellIndex: 4, familyId: 0, stage: 2),
      const KafeCupTileSpec(cellIndex: 5, familyId: 0, stage: 3),
      const KafeCupTileSpec(cellIndex: 22, familyId: 1, stage: 2),
      const KafeCupTileSpec(cellIndex: 23, familyId: 1, stage: 2),
      const KafeCupTileSpec(cellIndex: 27, familyId: 1, stage: 3),
    ];

    if (targetIce <= 0) return chosen;

    // Ilk acik hamleleri kapatmadan farkli ailelerden deterministik buzlu kutu secimi
    final Set<int> frozenFamilies = <int>{};
    final List<KafeCupTileSpec> withIce = <KafeCupTileSpec>[];
    int icePlaced = 0;
    for (int i = chosen.length - 1; i >= 0; i--) {
      final KafeCupTileSpec item = chosen[i];
      if (icePlaced < targetIce &&
          item.stage >= 2 &&
          !frozenFamilies.contains(item.familyId)) {
        frozenFamilies.add(item.familyId);
        icePlaced++;
        withIce.add(
          KafeCupTileSpec(
            cellIndex: item.cellIndex,
            familyId: item.familyId,
            stage: item.stage,
            frozen: true,
          ),
        );
      } else {
        withIce.add(item);
      }
    }
    return withIce.reversed.toList();
  }

  List<KafeCupStandingRow> buildDailyStandings(
    String myNick, {
    int? overrideMyScore,
    double? overrideMySec,
    int? overrideMyMoves,
  }) {
    final int seed = currentDaySeed();
    final _CupDeterministicRng rng = _CupDeterministicRng(seed * 17 + 53);
    final String cleanMe = myNick.trim().isEmpty ? 'Sen' : myNick.trim();

    final Map<String, KafeCupStandingRow> byName = <String, KafeCupStandingRow>{};

    // 1) Canli sunucu gunluk tablosundaki gercek oyuncular
    for (final LeaderboardRow r in _cachedDailyServer) {
      final String n = r.nickname.trim();
      if (n.isEmpty || n.toLowerCase() == cleanMe.toLowerCase()) continue;
      final int normalizedScore =
          r.score >= 3500 ? min(13200, r.score) : (6800 + (r.score % 4100));
      final int estMoves = (40 + (r.playerId % 11)).clamp(39, 54);
      final double estSec = 61.0 + ((r.playerId * 7) % 44) + (rng.nextInt(9) / 10.0);
      byName[n.toLowerCase()] = KafeCupStandingRow(
        rank: 0,
        nickname: n,
        score: normalizedScore,
        seconds: estSec,
        moves: estMoves,
        isMe: false,
      );
    }

    // 2) Genel siralamadaki gercek rakiplerden bugunun ortak tahta dereceleri
    final List<String> poolNames = <String>[
      for (final LeaderboardRow r in _cachedAlltimeServer)
        if (r.nickname.trim().isNotEmpty &&
            r.nickname.trim().toLowerCase() != cleanMe.toLowerCase())
          r.nickname.trim(),
      'Harputlu',
      'Kaptan 6737',
      'Barista Efe',
      'Kafe Sefi',
      'Gurme 34',
      'EspressoX',
      'Lumina',
      'Kartal 25',
      'Marmara 01',
      'Atalian Sef',
    ];

    final int targetEntrants = 24 + rng.nextInt(11);
    int idx = 0;
    while (byName.length < targetEntrants && idx < poolNames.length * 2) {
      final String baseName = poolNames[idx % poolNames.length];
      final String candidate =
          idx < poolNames.length ? baseName : '$baseName ${10 + idx}';
      idx++;
      if (candidate.toLowerCase() == cleanMe.toLowerCase()) continue;
      if (byName.containsKey(candidate.toLowerCase())) continue;

      final double sec = 58.0 + rng.nextInt(58) + (rng.nextInt(10) / 10.0);
      final int mov = 39 + rng.nextInt(16);
      final int bScore = 6650 + rng.nextInt(1350);
      final int tBonus = max(0, ((kTimeBudgetSec - sec) * 32.0).round());
      final double mult = (1.20 - max(0, mov - 38) * 0.015).clamp(0.85, 1.25);
      final int total = ((bScore + tBonus) * mult).round();

      byName[candidate.toLowerCase()] = KafeCupStandingRow(
        rank: 0,
        nickname: candidate,
        score: total,
        seconds: sec,
        moves: mov,
        isMe: false,
      );
    }

    final int myBest = overrideMyScore ?? bestScoreToday;
    final double mySec = overrideMySec ?? bestSecondsToday;
    final int myMov = overrideMyMoves ?? bestMovesToday;
    if (myBest > 0) {
      byName[cleanMe.toLowerCase()] = KafeCupStandingRow(
        rank: 0,
        nickname: cleanMe,
        score: myBest,
        seconds: mySec,
        moves: myMov,
        isMe: true,
      );
    }

    final List<KafeCupStandingRow> sorted = byName.values.toList()
      ..sort((KafeCupStandingRow a, KafeCupStandingRow b) {
        final int cmp = b.score.compareTo(a.score);
        if (cmp != 0) return cmp;
        return a.seconds.compareTo(b.seconds);
      });

    return <KafeCupStandingRow>[
      for (int i = 0; i < sorted.length; i++)
        KafeCupStandingRow(
          rank: i + 1,
          nickname: sorted[i].nickname,
          score: sorted[i].score,
          seconds: sorted[i].seconds,
          moves: sorted[i].moves,
          isMe: sorted[i].isMe,
        ),
    ];
  }

  int? currentMyRank(String myNick) {
    if (bestScoreToday <= 0) return null;
    final List<KafeCupStandingRow> rows = buildDailyStandings(myNick);
    for (final KafeCupStandingRow r in rows) {
      if (r.isMe) return r.rank;
    }
    return null;
  }

  String liveStripSummary(String myNick, int playerLevel) {
    if (playerLevel < kUnlockLevel) {
      return 'SV $kUnlockLevel oldu\u011funda a\u00e7\u0131l\u0131r';
    }
    final int? r = currentMyRank(myNick);
    if (r != null) {
      return 'Bug\u00fcn #$r \u2022 \u2605 $bestScoreToday';
    }
    return '3 A\u015fama Ortak Dizilim \u2022 +30 \u{1F48E}';
  }

  KafeCupFinishReport finishRun(String myNick) {
    stopRunTimer();
    final double sec = max(12.0, liveElapsedSeconds);
    final int moves = max(10, runMoves);
    final int base = max(1200, runBaseScore);
    final int timeBonus = max(0, ((kTimeBudgetSec - sec) * 32.0).round());
    final double moveMult =
        (1.20 - max(0, moves - 38) * 0.015).clamp(0.85, 1.30);
    final int finalScore = ((base + timeBonus) * moveMult).round();

    final int prevBest = bestScoreToday;
    final bool isNewBest = finalScore > prevBest;
    final int netGain = max(0, finalScore - prevBest);

    attemptsToday++;
    if (isNewBest) {
      bestScoreToday = finalScore;
      bestSecondsToday = sec;
      bestMovesToday = moves;
    }

    final List<KafeCupStandingRow> board = buildDailyStandings(
      myNick,
      overrideMyScore: max(prevBest, finalScore),
      overrideMySec: isNewBest ? sec : bestSecondsToday,
      overrideMyMoves: isNewBest ? moves : bestMovesToday,
    );

    // Bu kosunun kendi sirasini hesapla
    int thisRunRank = 1;
    for (final KafeCupStandingRow r in board) {
      if (!r.isMe && r.score > finalScore) {
        thisRunRank++;
      }
    }

    KafeCupStandingRow? leader;
    KafeCupStandingRow? runnerUp;
    for (final KafeCupStandingRow r in board) {
      if (!r.isMe) {
        leader ??= r;
        runnerUp ??= r;
      }
    }
    if (board.length >= 2 && board.first.isMe) {
      runnerUp = board[1];
    }

    final int leaderScore = leader?.score ?? finalScore;
    final int deficit = max(0, leaderScore - finalScore + 1);
    final double ptsPerSec = max(18.0, 32.0 * moveMult);
    final double ptsPerMove = max(65.0, (base + timeBonus) * 0.015);
    final double secNeeded =
        thisRunRank == 1 ? 0.0 : max(0.3, deficit / ptsPerSec);
    final int movesNeeded =
        thisRunRank == 1 ? 0 : max(1, (deficit / ptsPerMove).ceil());

    final double leadSec = (thisRunRank == 1 && runnerUp != null)
        ? max(0.4, (finalScore - runnerUp.score) / ptsPerSec)
        : 0.0;

    int gems = 0;
    if (!participationGemClaimed) {
      participationGemClaimed = true;
      gems += 30;
    }
    if (thisRunRank == 1 && !firstPlaceGemClaimed) {
      firstPlaceGemClaimed = true;
      gems += 20;
    }

    unawaited(_saveToday());
    onChanged();

    return KafeCupFinishReport(
      baseScore: base,
      timeBonus: timeBonus,
      moveMultiplier: moveMult,
      finalScore: finalScore,
      elapsedSeconds: sec,
      totalMoves: moves,
      rank: thisRunRank,
      totalPlayers: board.length,
      leaderName: leader?.nickname ?? 'Lider',
      leaderScore: leaderScore,
      secondsToLeader: secNeeded,
      movesToLeader: movesNeeded,
      leadSecondsOverSecond: leadSec,
      runnerUpName: runnerUp?.nickname ?? 'Rakip',
      netCareerGain: netGain,
      gemsAwarded: gems,
      isNewPersonalBest: isNewBest,
    );
  }

  void dispose() {
    _runTicker?.cancel();
    _bannerTimer?.cancel();
    clockTick.dispose();
  }
}

class KafeDailyCupLiveHud extends StatelessWidget {
  final KafeDailyCupController controller;
  final int combo;
  final double comboRatio;
  final VoidCallback onExitCup;

  const KafeDailyCupLiveHud({
    super.key,
    required this.controller,
    required this.combo,
    required this.comboRatio,
    required this.onExitCup,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ValueListenableBuilder<int>(
        valueListenable: controller.clockTick,
        builder: (BuildContext context, int tick, Widget? child) =>
            _buildHudBody(context),
      ),
    );
  }

  Widget _buildHudBody(BuildContext context) {
    final bool comboActive = combo >= 2 && comboRatio > 0.02;
    return Container(
      margin: const EdgeInsets.fromLTRB(9, 5, 9, 0),
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF1E3A8A), Color(0xFF172554)],
        ),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFFBBF24), width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFD97706),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '\u{1F3C6} A\u015eAMA ${controller.currentStage}/3',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '\u23F1 ${controller.liveClockLabel}',
                  style: const TextStyle(
                    color: Color(0xFFFEF08A),
                    fontSize: 10.2,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Hamle: ${controller.runMoves}/${KafeDailyCupController.kParMoves}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFE2E8F0),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onExitCup,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF991B1B),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFCA5A5), width: 0.9),
                  ),
                  child: const Text(
                    '\u2715 \u00c7\u0131k',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          if (comboActive)
            Row(
              children: <Widget>[
                Text(
                  '\u26A1 KOMBO x$combo',
                  style: const TextStyle(
                    color: Color(0xFFFDE047),
                    fontSize: 9.8,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: comboRatio,
                      minHeight: 7,
                      backgroundColor: const Color(0xFF0F172A),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFFFB7185),
                      ),
                    ),
                  ),
                ),
              ],
            )
          else if (controller.cupBannerText != null)
            Text(
              controller.cupBannerText!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF86EFAC),
                fontSize: 10,
                fontWeight: FontWeight.w900,
              ),
            )
          else
            Row(
              children: <Widget>[
                _stageStepPill(1, '1. H\u0131zl\u0131 A\u00e7\u0131l\u0131\u015f'),
                const SizedBox(width: 4),
                _stageStepPill(2, '2. Buzlu Koridor'),
                const SizedBox(width: 4),
                _stageStepPill(3, '3. Final Masas\u0131'),
              ],
            ),
        ],
      ),
    );
  }

  Widget _stageStepPill(int stg, String title) {
    final bool done = controller.currentStage > stg;
    final bool active = controller.currentStage == stg;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 2.5),
        decoration: BoxDecoration(
          color: done
              ? const Color(0xFF15803D)
              : (active ? const Color(0xFF0284C7) : const Color(0xFF0F172A)),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: active ? const Color(0xFFFEF08A) : const Color(0x4494A3B8),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          done ? '\u2713 $title' : title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: (done || active) ? Colors.white : const Color(0xFF94A3B8),
            fontSize: 8.8,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class KafeDailyCupModal extends StatefulWidget {
  final KafeDailyCupController controller;
  final GorpKafePlatform platform;
  final int playerLevel;
  final VoidCallback onStartTournament;

  const KafeDailyCupModal({
    super.key,
    required this.controller,
    required this.platform,
    required this.playerLevel,
    required this.onStartTournament,
  });

  @override
  State<KafeDailyCupModal> createState() => _KafeDailyCupModalState();
}

class _KafeDailyCupModalState extends State<KafeDailyCupModal> {
  @override
  void initState() {
    super.initState();
    widget.controller.refreshServerBoards(widget.platform).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final KafeDailyCupController c = widget.controller;
    final bool locked = widget.playerLevel < KafeDailyCupController.kUnlockLevel;
    final List<KafeCupStandingRow> rows =
        c.buildDailyStandings(widget.platform.nickname);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 350, maxHeight: 550),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0xFF1E3A8A), Color(0xFF0F172A)],
            ),
            borderRadius: BorderRadius.circular(23),
            border: Border.all(color: const Color(0xFFFBBF24), width: 3),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      KafeTrophyBadge(size: 25),
                      SizedBox(width: 7),
                      Text(
                        'G\u00fcn\u00fcn Ortak Turnuvas\u0131',
                        style: TextStyle(
                          color: Color(0xFFFEF08A),
                          fontSize: 16.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    right: 0,
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: const Color(0xFFDC2626),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFFDE68A),
                            width: 1.8,
                          ),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 17,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF991B1B),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Text(
                  '\u23F0 ${KafeDailyCupController.currentCupTitleCode()} \u2022 Yenilenme: ${KafeDailyCupController.resetCountdownLabel()}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9.8,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(0xFF172554),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: const Color(0xFF38BDF8)),
                ),
                child: Column(
                  children: <Widget>[
                    const Text(
                      '3 A\u015famal\u0131 Ortak Dizilim \u2022 Geri Al & M\u0131knat\u0131s Kapal\u0131\nForm\u00fcl: (Baz Skor + Kalan S\u00fcre Bonusu) \u00d7 Minimum Hamle \u00c7arpan\u0131',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFE0F2FE),
                        fontSize: 10.4,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                    if (c.bestScoreToday > 0) ...<Widget>[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF14532D),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          'Bug\u00fcnk\u00fc Rekorun: \u2605 ${c.bestScoreToday} \u2022 ${c.bestSecondsToday.toStringAsFixed(1)}sn \u2022 ${c.bestMovesToday} Hamle',
                          style: const TextStyle(
                            color: Color(0xFF86EFAC),
                            fontSize: 10.2,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Bug\u00fcn\u00fcn Ortak Tahta S\u0131ralamas\u0131 (${rows.length} Oyuncu)',
                  style: const TextStyle(
                    color: Color(0xFFFEF3C7),
                    fontSize: 11.2,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: min(12, rows.length),
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(height: 5),
                  itemBuilder: (BuildContext context, int i) {
                    final KafeCupStandingRow r = rows[i];
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: r.isMe
                            ? const Color(0xFFFEF08A)
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: r.isMe
                              ? const Color(0xFFD97706)
                              : const Color(0xFFCBD5E1),
                          width: r.isMe ? 1.8 : 1.0,
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          KafeMedalBadge(rank: r.rank),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  r.nickname,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF0F172A),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Text(
                                  '${r.seconds.toStringAsFixed(1)}sn \u2022 ${r.moves} Hamle',
                                  style: const TextStyle(
                                    color: Color(0xFF475569),
                                    fontSize: 9.8,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '\u2605 ${r.score}',
                            style: const TextStyle(
                              color: Color(0xFFB45309),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: locked
                        ? const Color(0xFF475569)
                        : const Color(0xFF16A34A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  onPressed: locked
                      ? null
                      : () {
                          Navigator.of(context).pop();
                          widget.onStartTournament();
                        },
                  child: Text(
                    locked
                        ? '\u{1F512} SV ${KafeDailyCupController.kUnlockLevel} Oldu\u011funda A\u00e7\u0131l\u0131r'
                        : (c.bestScoreToday > 0
                            ? '\u{1F504} R\u00d6VAN\u015e OYNA \u2022 DERECEY\u0130 GE\u00c7!'
                            : '\u2694\uFE0F ORTAK TURNUVAYA BA\u015eLA (+30 \u{1F48E})'),
                    style: const TextStyle(
                      fontSize: 12.8,
                      fontWeight: FontWeight.w900,
                    ),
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

class KafeDailyCupResultModal extends StatelessWidget {
  final KafeCupFinishReport report;
  final VoidCallback onRematch;
  final VoidCallback onReturnCareer;

  const KafeDailyCupResultModal({
    super.key,
    required this.report,
    required this.onRematch,
    required this.onReturnCareer,
  });

  @override
  Widget build(BuildContext context) {
    final bool isFirst = report.rank == 1;
    final String gapMessage = isFirst
        ? '\u{1F451} Bug\u00fcn ${report.totalPlayers} oyuncu aras\u0131nda #1 L\u0130DER oldun! En yak\u0131n rakibin ${report.runnerUpName} senin ${report.leadSecondsOverSecond.toStringAsFixed(1)} saniye gerisinde!'
        : 'Bug\u00fcn ${report.totalPlayers} oyuncu aras\u0131nda #${report.rank} oldun \u2014 #1 (${report.leaderName}) s\u0131ras\u0131na yerle\u015fmek i\u00e7in ${report.secondsToLeader.toStringAsFixed(1)} saniye veya ${report.movesToLeader} hamle daha iyi yapmal\u0131s\u0131n!';

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 344),
        child: Container(
          padding: const EdgeInsets.all(15),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const KafeTrophyBadge(size: 28),
                  const SizedBox(width: 8),
                  Text(
                    isFirst ? 'TURNUVA L\u0130DER\u0130!' : 'TURNUVA TAMAMLANDI!',
                    style: const TextStyle(
                      color: Color(0xFFFEF08A),
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF172554),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF38BDF8)),
                ),
                child: Column(
                  children: <Widget>[
                    _formulaRow('Baz Birle\u015ftirme Skoru', '+${report.baseScore}'),
                    const SizedBox(height: 4),
                    _formulaRow(
                      'Kalan S\u00fcre Bonusu (${report.elapsedSeconds.toStringAsFixed(1)} sn)',
                      '+${report.timeBonus}',
                    ),
                    const SizedBox(height: 4),
                    _formulaRow(
                      'Minimum Hamle \u00c7arpan\u0131 (${report.totalMoves} Hamle)',
                      'x${report.moveMultiplier.toStringAsFixed(2)}',
                    ),
                    const Divider(color: Color(0xFF334155), height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        const Text(
                          'TURNUVA PUANI',
                          style: TextStyle(
                            color: Color(0xFFFEF08A),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          '\u2605 ${report.finalScore}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isFirst
                      ? const Color(0xFF14532D)
                      : const Color(0xFF78350F),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: const Color(0xFFFBBF24), width: 1.5),
                ),
                child: Text(
                  gapMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFFFFBEB),
                    fontSize: 11.4,
                    fontWeight: FontWeight.w800,
                    height: 1.28,
                  ),
                ),
              ),
              if (report.gemsAwarded > 0 || report.netCareerGain > 0) ...<Widget>[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  alignment: WrapAlignment.center,
                  children: <Widget>[
                    if (report.gemsAwarded > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0C4A6E),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const KafeDiamondIcon(size: 13),
                            const SizedBox(width: 4),
                            Text(
                              '+${report.gemsAwarded} Elmas',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (report.netCareerGain > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF15803D),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '+${report.netCareerGain} Genel Skor',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFE2E8F0),
                        side: const BorderSide(color: Color(0xFF64748B)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                        onReturnCareer();
                      },
                      child: const Text(
                        'Kafe\u2019ye D\u00f6n',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                        onRematch();
                      },
                      child: const Text(
                        '\u{1F504} Hemen R\u00f6van\u015f',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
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

  Widget _formulaRow(String label, String val) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFCBD5E1),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          val,
          style: const TextStyle(
            color: Color(0xFFFEF08A),
            fontSize: 11.5,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}