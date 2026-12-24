import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'cafe_icons.dart';
import 'dust_smoke_fx.dart';
import 'gorp_platform.dart';
import 'kafe_royal_hub.dart';
import 'kafe_daily_cup.dart';
import 'sfx_stub.dart' if (dart.library.io) 'sfx_io.dart' if (dart.library.js_interop) 'sfx_web.dart';

typedef TileSlot = BoardTile?;
typedef IntList = List<int>;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GorpKafePlatform.preloadStorage();
  GorpSfx.init();
  runApp(const GorpKafeApp());
}

class GorpKafeApp extends StatelessWidget {
  const GorpKafeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GORP Kafe: Sürükle & Patlat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Segoe UI',
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB45309)),
      ),
      home: const MergePopScreen(),
    );
  }
}

class ItemFamily {
  final int id;
  final String name;
  final List<String> stageNames;
  final Color accent;
  final Color surface;

  const ItemFamily({
    required this.id,
    required this.name,
    required this.stageNames,
    required this.accent,
    required this.surface,
  });
}

const List<ItemFamily> kFamilies = [
  ItemFamily(
    id: 0,
    name: 'Kahve Barı',
    stageNames: ['Çekirdek', 'Espresso', 'Latte'],
    accent: Color(0xFF78350F),
    surface: Color(0xFFFEF3C7),
  ),
  ItemFamily(
    id: 1,
    name: 'Çay Ocağı',
    stageNames: ['Çay Filizi', 'İnce Belli', 'Demlik'],
    accent: Color(0xFFB91C1C),
    surface: Color(0xFFFFE4E6),
  ),
  ItemFamily(
    id: 2,
    name: 'Sıcak Fırın',
    stageNames: ['Poğaça', 'Kruvasan', 'Simit'],
    accent: Color(0xFFD97706),
    surface: Color(0xFFFFEDD5),
  ),
  ItemFamily(
    id: 3,
    name: 'Pastane',
    stageNames: ['Çilek', 'Dilim Pasta', 'Yaş Pasta'],
    accent: Color(0xFFE11D48),
    surface: Color(0xFFFCE7F3),
  ),
  ItemFamily(
    id: 4,
    name: 'Çikolata',
    stageNames: ['Kurabiye', 'Donut', 'Pralin Kutu'],
    accent: Color(0xFF7C3AED),
    surface: Color(0xFFEDE9FE),
  ),
  ItemFamily(
    id: 5,
    name: 'Dondurmacı',
    stageNames: ['Kiraz', 'Külah', 'Özel Kup'],
    accent: Color(0xFF0284C7),
    surface: Color(0xFFE0F2FE),
  ),
  ItemFamily(
    id: 6,
    name: 'Şerbetli Tatlı',
    stageNames: ['Antep Fıstığı', 'Baklava', 'Künefe'],
    accent: Color(0xFF15803D),
    surface: Color(0xFFDCFCE7),
  ),
  ItemFamily(
    id: 7,
    name: 'Waffle Evi',
    stageNames: ['Bal Peteği', 'Pankek', 'Waffle'],
    accent: Color(0xFFB45309),
    surface: Color(0xFFFEF9C3),
  ),
  ItemFamily(
    id: 8,
    name: 'Meyve Barı',
    stageNames: ['Portakal', 'Taze Sıkma', 'Kokteyl Sürahi'],
    accent: Color(0xFFEA580C),
    surface: Color(0xFFFFEDD5),
  ),
  ItemFamily(
    id: 9,
    name: 'Bistro Tost',
    stageNames: ['Peynir', 'Sıcak Tost', 'Gurme Burger'],
    accent: Color(0xFFCA8A04),
    surface: Color(0xFFFEFCE8),
  ),
  ItemFamily(
    id: 10,
    name: 'Sushi Köşesi',
    stageNames: ['Avokado', 'Maki Rulo', 'Sushi Tabağı'],
    accent: Color(0xFF0D9488),
    surface: Color(0xFFCCFBF1),
  ),
  ItemFamily(
    id: 11,
    name: 'Taş Fırın Pizza',
    stageNames: ['Domates', 'Pizza Dilimi', 'Tam Pizza'],
    accent: Color(0xFFDC2626),
    surface: Color(0xFFFEE2E2),
  ),
];

class BoardTile {
  final int id;
  final int familyId;
  final int stage;

  const BoardTile({
    required this.id,
    required this.familyId,
    required this.stage,
  });
}

class _TileRenderItem {
  final BoardTile tile;
  final double left;
  final double top;
  final int? boardIdx;
  final bool isDragging;

  const _TileRenderItem({
    required this.tile,
    required this.left,
    required this.top,
    required this.boardIdx,
    required this.isDragging,
  });
}

class BoardSnapshot {
  final List<TileSlot> cells;
  final int score;

  const BoardSnapshot({required this.cells, required this.score});
}

class PopEffect {
  final int id;
  final int cellIndex;
  final int? fromCellIndex;
  final Color color;
  final String label;
  final bool isBigPop;
  final int comboScale;

  const PopEffect({
    required this.id,
    required this.cellIndex,
    this.fromCellIndex,
    required this.color,
    required this.label,
    required this.isBigPop,
    this.comboScale = 1,
  });
}

class TileBump {
  final int id;
  final double dx;
  final double dy;

  const TileBump({
    required this.id,
    required this.dx,
    required this.dy,
  });
}

class CollisionSpark {
  final int id;
  final double normX;
  final double normY;
  final double dirX;
  final double dirY;

  const CollisionSpark({
    required this.id,
    required this.normX,
    required this.normY,
    required this.dirX,
    required this.dirY,
  });
}

class HintGuide {
  final int fromIdx;
  final int toIdx;
  final List<int> corridor;
  final bool isMerge;

  const HintGuide({
    required this.fromIdx,
    required this.toIdx,
    required this.corridor,
    required this.isMerge,
  });
}

class MergePopScreen extends StatefulWidget {
  const MergePopScreen({super.key});

  @override
  State<MergePopScreen> createState() => _MergePopScreenState();
}

class _MergePopScreenState extends State<MergePopScreen> with WidgetsBindingObserver {
  static const int kCols = 4;
  static const int kRows = 7;
  static const int kTotalCells = kCols * kRows;

  final Random _rng = Random();
  final GorpKafePlatform _platform = GorpKafePlatform();
  int _boardShakeStamp = 0;
  late final KafeRoyalController _royal = KafeRoyalController(
    onGrantGems: (int addGems, String toast) {
      if (!mounted) return;
      setState(() {
        _gems += addGems;
        _statusMessage = toast;
      });
      GorpSfx.play('pickup');
      final String snap = _persistLocalSnapshot();
      unawaited(_pushProgressToServer(snap));
    },
    onChanged: () {
      if (mounted && _royal.isInitialized) setState(() {});
    },
  );

  late final KafeDailyCupController _cup = KafeDailyCupController(
    onChanged: () {
      if (mounted && _royal.isInitialized) setState(() {});
    },
  );
  bool _inDailyCup = false;
  bool _cupTransitioningStage = false;
  List<TileSlot> _careerBoardBackup = <TileSlot>[];
  Set<int> _careerFrozenBackup = <int>{};
  int _careerWavesBackup = 0;
  int _careerScoreBackup = 0;
  int _careerBestScoreBackup = 0;
  int? _careerActiveFamBackup;
  Timer? _cupStageTimer;

  void _openDailyCupDialog() {
    _cancelActiveDragRestore();
    GorpSfx.play('pickup');
    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => KafeDailyCupModal(
        controller: _cup,
        platform: _platform,
        playerLevel: _level,
        onStartTournament: _startDailyCupRun,
      ),
    );
  }

  void _startDailyCupRun() {
    _cancelActiveDragRestore();
    _victoryDelayTimer?.cancel();
    _cupStageTimer?.cancel();
    _comboTimer?.cancel();

    if (!_inDailyCup) {
      _careerBoardBackup = List<TileSlot>.from(_board);
      _careerFrozenBackup = Set<int>.from(_royal.frozenTileIds);
      _careerWavesBackup = _royal.rushWavesLeft;
      _careerScoreBackup = _score;
      _careerBestScoreBackup = _bestScore;
      _careerActiveFamBackup = _activeFamilyId;
    }

    _inDailyCup = true;
    _cupTransitioningStage = false;
    _cup.beginRun();
    _loadDailyCupStage(1);
  }

  void _loadDailyCupStage(int stage) {
    _cancelActiveDragRestore();
    _victoryDelayTimer?.cancel();
    _popEffects.clear();
    _collisionSparks.clear();
    _tileBumps.clear();
    _undoStack.clear();
    _hintGuide = null;
    _selectedIndex = null;
    _reachableEmpty = <int>{};
    _reachableMatchApproach = <int, int>{};
    _combo = 0;
    _awaitingVictoryOverlay = false;
    _levelCleared = false;
    _cupTransitioningStage = false;

    _royal.resetBoardHazardsForLevel(1);

    final List<KafeCupTileSpec> specs = _cup.generateStageSpecs(
      stage: stage,
      totalCells: kTotalCells,
      familyLimit: _unlockedFamilyCountForLevel(max(_level, 12)),
      verifySolvable: (List<KafeCupTileSpec> cand) {
        final List<TileSlot> test = List<TileSlot>.filled(kTotalCells, null);
        for (int i = 0; i < cand.length; i++) {
          test[cand[i].cellIndex] = BoardTile(
            id: i + 1,
            familyId: cand[i].familyId,
            stage: cand[i].stage,
          );
        }
        return _verifyBoardSolvable(test);
      },
    );

    for (int i = 0; i < kTotalCells; i++) {
      _board[i] = null;
    }
    _activeFamilyId = null;
    for (final KafeCupTileSpec sp in specs) {
      final BoardTile created = BoardTile(
        id: _nextTileId++,
        familyId: sp.familyId,
        stage: sp.stage,
      );
      _board[sp.cellIndex] = created;
      _activeFamilyId ??= sp.familyId;
      if (sp.frozen) {
        _royal.freezeTile(created.id);
      }
    }

    GorpSfx.play('pickup');
    if (mounted) setState(() {});
  }

  void _onDailyCupStageBoardCleared() {
    _victoryDelayTimer?.cancel();
    _awaitingVictoryOverlay = false;
    _levelCleared = false;
    if (_cupTransitioningStage) return;
    _cupTransitioningStage = true;

    if (_cup.currentStage < 3) {
      _cup.advanceToNextStage();
      _cupStageTimer?.cancel();
      _cupStageTimer = Timer(const Duration(milliseconds: 620), () {
        if (!mounted || !_inDailyCup) return;
        _loadDailyCupStage(_cup.currentStage);
      });
      if (mounted) setState(() {});
      return;
    }

    final KafeCupFinishReport report = _cup.finishRun(_platform.nickname);
    _cupStageTimer?.cancel();
    _cupStageTimer = Timer(const Duration(milliseconds: 680), () {
      if (!mounted) return;
      _restoreCareerBoardAfterCup(
        addCareerScore: report.netCareerGain,
        addGems: report.gemsAwarded,
      );
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext ctx) => KafeDailyCupResultModal(
          report: report,
          onRematch: _startDailyCupRun,
          onReturnCareer: () {},
        ),
      );
    });
  }

  void _exitDailyCupEarly() {
    _cup.stopRunTimer();
    _cupStageTimer?.cancel();
    _restoreCareerBoardAfterCup(addCareerScore: 0, addGems: 0);
    _royal.notifyBanner('Turnuvadan \u00e7\u0131k\u0131ld\u0131 \u2022 Normal seviyene kald\u0131\u011f\u0131n yerden devam!');
  }

  void _restoreCareerBoardAfterCup({
    required int addCareerScore,
    required int addGems,
  }) {
    _cancelActiveDragRestore();
    _victoryDelayTimer?.cancel();
    _inDailyCup = false;
    _cupTransitioningStage = false;
    _awaitingVictoryOverlay = false;
    _levelCleared = false;
    _undoStack.clear();
    _hintGuide = null;
    _selectedIndex = null;
    _reachableEmpty = <int>{};
    _reachableMatchApproach = <int, int>{};

    _royal.resetBoardHazardsForLevel(_level);
    _royal.rushWavesLeft = _careerWavesBackup;
    if (_careerBoardBackup.length == kTotalCells) {
      for (int i = 0; i < kTotalCells; i++) {
        _board[i] = _careerBoardBackup[i];
      }
    }
    for (final int fId in _careerFrozenBackup) {
      _royal.freezeTile(fId);
    }

    _activeFamilyId = _careerActiveFamBackup;
    _score = _careerScoreBackup + addCareerScore;
    _bestScore = max(_careerBestScoreBackup, _score);
    _gems += addGems;

    final String snap = _persistLocalSnapshot();
    if (addCareerScore > 0 || addGems > 0) {
      unawaited(_pushProgressToServer(snap));
    }
    if (mounted) setState(() {});
  }
  void _initRoyalMeta() {
    unawaited(_cup.init(_platform));
    _royal.onRushWaveDue = _spawnRushOrderWave;
    _royal.onUrgentExpired = _onUrgentOrderExpired;
    _setupRushAndIceForCurrentBoard(_level);
    unawaited(
      _royal.init(
        currentLevel: _level,
        currentScore: _score,
        playerNick: _platform.nickname,
      ),
    );
    _platform.fetchLeaderboard('alltime').then((List<LeaderboardRow> list) {
      if (mounted) {
        _royal.seedOpponentsFromLeaderboard(list, _platform.nickname);
      }
    });
  }

  void _setupRushAndIceForCurrentBoard(int lvl) {
    _royal.resetBoardHazardsForLevel(lvl);
    if (lvl < KafeRoyalController.kUnlockRushAndIce) return;

    int? safeA;
    int? safeB;
    for (int i = 0; i < kTotalCells; i++) {
      final BoardTile? t = _board[i];
      if (t == null) continue;
      final Map<int, int> parents = _bfsEmptyCorridor(_board, i);
      final Map<int, int> matches =
          _findReachableMatchesForTile(_board, i, t, parents);
      if (matches.isNotEmpty) {
        safeA = i;
        safeB = matches.keys.first;
        break;
      }
    }

    final int targetIce = _royal.initialIceCountForLevel(lvl);
    final List<int> occupied = <int>[];
    for (int i = 0; i < kTotalCells; i++) {
      if (_board[i] != null && i != safeA && i != safeB) {
        occupied.add(i);
      }
    }
    occupied.shuffle(_rng);

    final Set<String> frozenKeys = <String>{};
    int frozenCount = 0;
    for (final int idx in occupied) {
      if (frozenCount >= targetIce) break;
      final BoardTile t = _board[idx]!;
      final String pairKey = '${t.familyId}_${t.stage}';
      if (frozenKeys.contains(pairKey)) continue;
      frozenKeys.add(pairKey);
      _royal.freezeTile(t.id);
      frozenCount++;
    }

    if (lvl >= KafeRoyalController.kUnlockUrgent &&
        safeA != null &&
        _board[safeA] != null) {
      _royal.registerUrgentTile(_board[safeA]!.id, seconds: 16);
    }
  }

  void _onTapFrozenTile(int idx) {
    GorpSfx.play('drop');
    if (_royal.hapticsEnabled) HapticFeedback.mediumImpact();
    final int bumpId = _nextFxId++;
    setState(() {
      _tileBumps[idx] = TileBump(id: bumpId, dx: 1.0, dy: 0.0);
    });
    _royal.notifyBanner(
      '\u2744\uFE0F Buzlu Kutu! Yan\u0131nda patlatma yaparak veya e\u015fini getirerek k\u0131r!',
    );
    Timer(const Duration(milliseconds: 240), () {
      if (mounted && _tileBumps[idx]?.id == bumpId) {
        setState(() => _tileBumps.remove(idx));
      }
    });
  }

  void _onNonMergeSlideCompleted() {
    if (_inDailyCup) {
      _cup.recordSlideMove();
      return;
    }
    if (!mounted ||
        _level < KafeRoyalController.kUnlockRushAndIce ||
        _levelCleared ||
        _awaitingVictoryOverlay) {
      return;
    }
    final bool waveTriggered = _royal.registerEmptySlide(_level);
    if (!waveTriggered) {
      _checkBoardDeadlockState();
    }
  }

  void _onUrgentOrderExpired(int tileId) {
    if (!mounted || _levelCleared || _awaitingVictoryOverlay) return;
    if (_dragTile?.id == tileId) {
      _royal.extendUrgentGrace(tileId, 1500);
      return;
    }
    int? targetIdx;
    for (int i = 0; i < kTotalCells; i++) {
      if (_board[i]?.id == tileId) {
        targetIdx = i;
        break;
      }
    }
    if (targetIdx == null) return;
    _royal.freezeTile(tileId);
    GorpSfx.play('drop');
    if (_royal.hapticsEnabled) HapticFeedback.mediumImpact();
    final int bumpId = _nextFxId++;
    _tileBumps[targetIdx] = TileBump(id: bumpId, dx: 1.0, dy: 0.0);
    _royal.notifyBanner('\u2744\uFE0F Acil Sipari\u015f So\u011fudu ve Buz Tuttu!');
    Timer(const Duration(milliseconds: 240), () {
      if (mounted && _tileBumps[targetIdx]?.id == bumpId) {
        setState(() => _tileBumps.remove(targetIdx));
      }
    });
    _checkBoardDeadlockState();
  }

  void _spawnRushOrderWave() {
    if (!mounted ||
        _level < KafeRoyalController.kUnlockRushAndIce ||
        _levelCleared ||
        _awaitingVictoryOverlay ||
        _royal.isServiceLocked ||
        _remainingTiles == 0) {
      return;
    }
    if (_dragTile != null || _isAnimatingSlide || _activePointerId != null) {
      _royal.deferRushWaveBriefly();
      return;
    }

    final List<int> emptyCells = <int>[];
    for (int i = 0; i < kTotalCells; i++) {
      if (_board[i] == null) emptyCells.add(i);
    }

    if (emptyCells.length < 2) {
      _royal.lockService('Tezgah tamamen doldu, yeni sipari\u015fe yer kalmad\u0131!');
      return;
    }

    // 8 birimlik kendi icinde tam temizlenen siparis grubu (yetim tas birakmaz)
    final List<int> waveStages =
        (_level >= 20 && emptyCells.length >= 6) ? <int>[3, 2, 2] : <int>[3, 3];
    final int famCount = _unlockedFamilyCountForLevel(_level);
    final int famId = _rng.nextInt(max(1, famCount));

    List<int>? chosenSlots;
    for (int attempt = 0; attempt < 14; attempt++) {
      emptyCells.shuffle(_rng);
      final List<int> pick = emptyCells.take(waveStages.length).toList();
      final List<TileSlot> test = List<TileSlot>.from(_board);
      for (int i = 0; i < waveStages.length; i++) {
        test[pick[i]] = BoardTile(
          id: _nextTileId + i,
          familyId: famId,
          stage: waveStages[i],
        );
      }
      if (emptyCells.length <= waveStages.length + 2 ||
          _verifyBoardSolvable(test)) {
        chosenSlots = pick;
        break;
      }
    }
    chosenSlots ??= emptyCells.take(waveStages.length).toList();

    int? urgentCandidateId;
    for (int i = 0; i < waveStages.length; i++) {
      final BoardTile created = BoardTile(
        id: _nextTileId++,
        familyId: famId,
        stage: waveStages[i],
      );
      _board[chosenSlots[i]] = created;
      urgentCandidateId ??= created.id;
    }

    _undoStack.clear();
    _hintGuide = null;
    _selectedIndex = null;
    _reachableEmpty = <int>{};
    _reachableMatchApproach = <int, int>{};

    if (_level >= KafeRoyalController.kUnlockUrgent &&
        urgentCandidateId != null) {
      _royal.registerUrgentTile(urgentCandidateId, seconds: 15);
    }

    _royal.consumeRushWave(waveStages.length);
    GorpSfx.play('drop');
    if (_royal.hapticsEnabled) HapticFeedback.mediumImpact();
    _persistLocalSnapshot();
    setState(() {});
    _checkBoardDeadlockState();
  }

  void _spawnFrostShatterVisual(int cellIndex) {
    final int fxId = _nextFxId++;
    _popEffects.add(
      PopEffect(
        id: fxId,
        cellIndex: cellIndex,
        color: const Color(0xFF38BDF8),
        label: '\u2744\uFE0F +45',
        isBigPop: false,
      ),
    );
    Timer(const Duration(milliseconds: 460), () {
      if (mounted) {
        setState(() {
          _popEffects.removeWhere((PopEffect e) => e.id == fxId);
        });
      }
    });
  }

  void _processPostMergeHazards(int cellIndex) {
    if (!mounted) return;
    final Set<int> aliveIds = <int>{};
    for (final TileSlot s in _board) {
      if (s != null) aliveIds.add(s.id);
    }
    if (_dragTile != null) aliveIds.add(_dragTile!.id);

    final KafeMergedHazardSummary summary =
        _royal.consumeCompletedHazards(aliveIds);
    int bonusPts = 0;

    if (summary.urgentCleared > 0) {
      bonusPts += 180 * summary.urgentCleared;
      _gems += 2 * summary.urgentCleared;
      _royal.notifyBanner(
        '\u{1F525} AC\u0130L S\u0130PAR\u0130\u015e YET\u0130\u015eT\u0130! +${180 * summary.urgentCleared} Puan & +${2 * summary.urgentCleared} \u{1F48E}',
      );
    }
    if (summary.frozenDirectCleared > 0) {
      bonusPts += 45 * summary.frozenDirectCleared;
    }

    final int r = cellIndex ~/ kCols;
    final int c = cellIndex % kCols;
    const List<IntList> dirs = <IntList>[
      <int>[-1, 0],
      <int>[1, 0],
      <int>[0, -1],
      <int>[0, 1],
    ];
    int crackedNeighbors = 0;
    for (final IntList d in dirs) {
      final int nr = r + d[0];
      final int nc = c + d[1];
      if (nr < 0 || nr >= kRows || nc < 0 || nc >= kCols) continue;
      final int nIdx = nr * kCols + nc;
      final BoardTile? nt = _board[nIdx];
      if (nt != null && _royal.unfreezeTile(nt.id)) {
        crackedNeighbors++;
        bonusPts += 45;
        _spawnFrostShatterVisual(nIdx);
      }
    }

    if (crackedNeighbors > 0 && summary.urgentCleared == 0) {
      _royal.notifyBanner(
        '\u2744\uFE0F $crackedNeighbors Buzlu Kutu K\u0131r\u0131ld\u0131! +${crackedNeighbors * 45} Puan',
      );
    }

    if (bonusPts > 0) {
      _score += bonusPts;
      if (_score > _bestScore) _bestScore = _score;
      _persistLocalSnapshot();
      setState(() {});
    }

    if (_remainingTiles == 0) {
      _royal.clearAllHazardsOnVictory();
      if (_inDailyCup) {
        _onDailyCupStageBoardCleared();
      }
    } else if (!_inDailyCup) {
      _checkBoardDeadlockState();
    }
  }

  void _checkBoardDeadlockState() {
    if (!mounted ||
        _level < KafeRoyalController.kUnlockRushAndIce ||
        _levelCleared ||
        _awaitingVictoryOverlay ||
        _royal.isServiceLocked ||
        _dragTile != null ||
        _isAnimatingSlide ||
        _remainingTiles == 0) {
      return;
    }

    bool hasImmediateUnfrozenMerge = false;
    bool canAnyUnfrozenSlide = false;

    for (int i = 0; i < kTotalCells; i++) {
      final BoardTile? t = _board[i];
      if (t == null || _royal.isTileFrozen(t.id)) continue;
      final Map<int, int> parents = _bfsEmptyCorridor(_board, i);
      if (parents.length > 1) canAnyUnfrozenSlide = true;
      final Map<int, int> matches =
          _findReachableMatchesForTile(_board, i, t, parents);
      if (matches.isNotEmpty) {
        hasImmediateUnfrozenMerge = true;
        break;
      }
    }

    if (hasImmediateUnfrozenMerge) return;

    if (!canAnyUnfrozenSlide) {
      _royal.lockService(
        'Hareket edebilecek a\u00e7\u0131k koridor kalmad\u0131, t\u00fcm yollar kapand\u0131!',
      );
return;
    }
  }

  void _rescueLockedServiceWithGems() {
    if (_gems < 3) {
      GorpSfx.play('drop');
      _royal.notifyBanner(
        '3 Elmas gerekli! G\u00f6rev ve Zirve sand\u0131klar\u0131ndan toplayabilirsin.',
      );
      return;
    }
    setState(() {
      _gems -= 3;
      _royal.unlockAndClearCurrentHazards();

      final int emptyNow = _board.where((TileSlot s) => s == null).length;
      if (emptyNow < 3 || _findBestCorridorMove(_board) == null) {
        int pairA = -1;
        int pairB = -1;
        for (int i = 0; i < kTotalCells && pairA < 0; i++) {
          final BoardTile? ti = _board[i];
          if (ti == null) continue;
          for (int j = i + 1; j < kTotalCells; j++) {
            final BoardTile? tj = _board[j];
            if (tj != null &&
                tj.familyId == ti.familyId &&
                tj.stage == ti.stage) {
              pairA = i;
              pairB = j;
              break;
            }
          }
        }
        if (pairA >= 0 && pairB >= 0) {
          final BoardTile base = _board[pairA]!;
          _board[pairA] = null;
          if (base.stage < 3) {
            _board[pairB] = BoardTile(
              id: _nextTileId++,
              familyId: base.familyId,
              stage: base.stage + 1,
            );
          } else {
            _board[pairB] = null;
          }
          _spawnFrostShatterVisual(pairB);
        }
      }

      if (_remainingTiles >= 2 && _findBestCorridorMove(_board) == null) {
        final List<BoardTile> tiles = _board.whereType<BoardTile>().toList();
        final List<int> slots =
            List<int>.generate(kTotalCells, (int idx) => idx);
        for (int attempt = 0; attempt < 25; attempt++) {
          slots.shuffle(_rng);
          final List<TileSlot> cand = List<TileSlot>.filled(kTotalCells, null);
          for (int k = 0; k < tiles.length; k++) {
            cand[slots[k]] = tiles[k];
          }
          if (_findBestCorridorMove(cand) != null) {
            for (int idx = 0; idx < kTotalCells; idx++) {
              _board[idx] = cand[idx];
            }
            break;
          }
        }
      }
    });

    GorpSfx.play('pickup');
    final String snap = _persistLocalSnapshot();
    unawaited(_pushProgressToServer(snap));
    if (_remainingTiles == 0) {
      _royal.clearAllHazardsOnVictory();
      _generateLevel(_level + 1, persistNow: true);
    }
  }

  void _restartLockedServiceLevel() {
    _royal.resetStreakOnGiveUp();
    _royal.suppressNextTransition();
    GorpSfx.play('drop');
    _generateLevel(_level, persistNow: true);
  }

  String _handleRoyalPop(
    String rawLabel, {
    required bool isBigPop,
    required int comboScale,
  }) {
    if (_inDailyCup) {
      _score = _careerScoreBackup;
      _bestScore = _careerBestScoreBackup;
      if (isBigPop && comboScale >= 2) _boardShakeStamp++;
      if (_royal.hapticsEnabled) HapticFeedback.lightImpact();
      final int effCombo = max(comboScale, _combo);
      if (effCombo >= 2) {
        _royal.onTileMerged(
          isStarPop: false,
          combo: effCombo,
          newScore: _careerScoreBackup,
          level: 1,
        );
      }
      return _cup.recordMergeAndFormatLabel(
        isStarPop: isBigPop,
        combo: effCombo,
      );
    }
    String outLabel = rawLabel;
    final int tierMult = KafeRoyalController.levelScoreMultiplier(_level);
    if (tierMult > 1) {
      final RegExpMatch? m = RegExp(r'\+(\d+)').firstMatch(rawLabel);
      final int basePts = m != null ? (int.tryParse(m.group(1)!) ?? 0) : 0;
      if (basePts > 0) {
        final int extra = basePts * (tierMult - 1);
        _score += extra;
        if (_score > _bestScore) _bestScore = _score;
        outLabel = rawLabel.replaceFirst('+$basePts', '+${basePts * tierMult}');
      }
    }
    if (isBigPop && comboScale >= 2) _boardShakeStamp++;
    if (_royal.hapticsEnabled) HapticFeedback.lightImpact();
    _royal.onTileMerged(
      isStarPop: isBigPop,
      combo: max(comboScale, _combo),
      newScore: _score,
      level: _level,
    );
    return outLabel;
  }

  void _openRoyalSettingsDialog() {
    _cancelActiveDragRestore();
    GorpSfx.play('pickup');
    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => KafeRoyalSettingsModal(
        controller: _royal,
        level: _level,
        soundMuted: _soundMuted,
        onToggleSound: () {
          setState(() {
            _soundMuted = !_soundMuted;
            GorpSfx.muted = _soundMuted;
          });
          if (!_soundMuted) GorpSfx.play('pickup');
          _persistLocalSnapshot();
        },
        onOpenCloudSave: _openProfileDialog,
        onOpenLeaderboard: () {
          _openLeaderboardDialog();
        },
      ),
    );
  }
  final List<TileSlot> _board = List<TileSlot>.filled(kTotalCells, null);
  final List<BoardSnapshot> _undoStack = [];
  final List<PopEffect> _popEffects = [];
  final List<CollisionSpark> _collisionSparks = [];
  final Map<int, TileBump> _tileBumps = {};

  int _nextTileId = 1;
  int _nextFxId = 1;
  int? _justMergedTileId;
  int _level = 1;
  int _bestLevel = 1;
  int _score = 0;
  int _bestScore = 0;
  int _lastSubmittedScore = 0;
  int _gems = 35;
  int _moveCount = 0;
  int _combo = 0;
  bool _soundMuted = false;
  late DateTime _sessionStartedAt;

  int? _selectedIndex;
  int? _activeFamilyId;
  int? _blockedFlashIdx;
  HintGuide? _hintGuide;
  Set<int> _reachableEmpty = {};
  Map<int, int> _reachableMatchApproach = {};

  int? _activePointerId;
  int? _pendingIdx;
  Offset _pointerDownPos = Offset.zero;
  Offset _lastPointerPos = Offset.zero;
  Offset _grabOffset = Offset.zero;
  BoardTile? _dragTile;
  int? _dragOriginIdx;
  int? _dragCurrentIdx;
  Offset _dragSubOffset = Offset.zero;
  double _dragTiltRad = 0.0;
  int _dragBumpStamp = 0;
  double _dragBumpAxisX = 0.0;
  double _dragBumpAxisY = 0.0;
  int _corridorStepCount = 0;
  String _armedBumpKey = '';
  int _lastBumpEpochMs = 0;
  int? _hoverMergeTargetIdx;
  List<int> _dragTrail = [];
  bool _isAnimatingSlide = false;

  String _statusMessage = 'Boş koridorlardan sürükle • Önü açık eşleşmeleri birleştir!';
  bool _awaitingVictoryOverlay = false;
  bool _levelCleared = false;
  Timer? _comboTimer;
  Timer? _cloudDebounceTimer;
  Timer? _victoryDelayTimer;

  bool _isAppActive = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _sessionStartedAt = DateTime.now();
    _bootWithPersistence();
    _initRoyalMeta();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _royal.dispose();
    _cupStageTimer?.cancel();
    _cup.dispose();
    _comboTimer?.cancel();
    _cloudDebounceTimer?.cancel();
    _victoryDelayTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final bool active = state == AppLifecycleState.resumed;
    if (_isAppActive == active) return;
    _isAppActive = active;
    _royal.setAppBackgrounded(!active);
    _cup.isPaused = !active;
    if (!active) {
      _cancelActiveDragRestore();
      _cloudDebounceTimer?.cancel();
      _persistLocalSnapshot();
    }
    if (mounted) setState(() {});
  }

  int get _remainingTiles =>
      _board.where((t) => t != null).length + (_dragTile != null ? 1 : 0);

  int _unlockedFamilyCountForLevel(int lvl) {
    if (lvl <= 1) return 5;
    return min(kFamilies.length, 5 + lvl);
  }

  void _bootWithPersistence() {
    _platform.initIdentity();
    final JsonMap? saved = _platform.loadLocalState();
    bool restoredBoard = false;

    if (saved != null) {
      _level = (int.tryParse('${saved['currentLevel'] ?? 1}') ?? 1).clamp(1, 99999);
      _bestLevel =
          max(_level, int.tryParse('${saved['bestLevel'] ?? _level}') ?? _level);
      _score = max(0, int.tryParse('${saved['score'] ?? 0}') ?? 0);
      _bestScore =
          max(_score, int.tryParse('${saved['best'] ?? _score}') ?? _score);
      _gems = max(0, int.tryParse('${saved['gems'] ?? 35}') ?? 35);
      _moveCount = max(0, int.tryParse('${saved['moveCount'] ?? 0}') ?? 0);
      _soundMuted = saved['soundMuted'] == true;
      GorpSfx.muted = _soundMuted;

      restoredBoard = _restoreBoardFromRaw(saved['board']);
      if (restoredBoard) {
        _statusMessage =
            'Hoş geldin ${_platform.nickname} • SV $_level kaldığın yerden hazır!';
      }
    }

    if (!restoredBoard) {
      _generateLevel(_level, persistNow: false, updateUi: false);
    }

    final String snap = _persistLocalSnapshot();
    unawaited(_initialServerSync(snap));
  }

  bool _restoreBoardFromRaw(Object? rawBoard) {
    if (rawBoard is! List || rawBoard.length != kTotalCells) return false;
    int count = 0;
    _activeFamilyId = null;
    for (int i = 0; i < kTotalCells; i++) {
      final Object? cell = rawBoard[i];
      int? fam;
      int? stg;
      if (cell is int && cell >= 11) {
        fam = ((cell ~/ 10) - 1).clamp(0, kFamilies.length - 1);
        stg = (cell % 10).clamp(1, 3);
      } else if (cell is Map) {
        fam = (int.tryParse('${cell['f'] ?? 0}') ?? 0) % kFamilies.length;
        stg = (int.tryParse('${cell['s'] ?? 1}') ?? 1).clamp(1, 3);
      }
      if (fam != null && stg != null) {
        _board[i] = BoardTile(id: _nextTileId++, familyId: fam, stage: stg);
        _activeFamilyId ??= fam;
        count++;
      } else {
        _board[i] = null;
      }
    }
    return count >= 2;
  }

  Future<void> _initialServerSync(String localSnap) async {
    await _platform.syncPlayerSession(maxStage: _bestLevel);
    final JsonMap cloudResp = await _platform.syncCloudSave(
      stage: _bestLevel,
      snapshotRaw: localSnap,
    );
    if (!mounted || cloudResp.isEmpty) return;

    if (cloudResp['protected'] == true && cloudResp['snapshot_raw'] is String) {
      try {
        final Object? remoteDec =
            jsonDecode(cloudResp['snapshot_raw'] as String);
        if (remoteDec is JsonMap) {
          final int remoteLvl = int.tryParse(
                  '${remoteDec['currentLevel'] ?? remoteDec['stage'] ?? 1}') ??
              1;
          if (remoteLvl > _level) {
            _applyRemoteSnapshot(remoteDec);
          }
        }
      } catch (_) {}
    }
    if (mounted) setState(() {});
  }

  void _applyRemoteSnapshot(JsonMap remote) {
    _royal.suppressNextTransition();
    _cancelActiveDragRestore();
    _victoryDelayTimer?.cancel();
    _awaitingVictoryOverlay = false;
    _levelCleared = false;

    _level =
        (int.tryParse('${remote['currentLevel'] ?? remote['stage'] ?? 1}') ?? 1)
            .clamp(1, 99999);
    _bestLevel =
        max(_level, int.tryParse('${remote['bestLevel'] ?? _level}') ?? _level);
    _score = max(
        0, int.tryParse('${remote['score'] ?? remote['stars'] ?? _score}') ?? _score);
    _bestScore = max(_bestScore, _score);
    _gems = max(
        0, int.tryParse('${remote['gems'] ?? remote['credits'] ?? _gems}') ?? _gems);
    final String rNick = (remote['nickname'] ?? '').toString().trim();
    if (rNick.isNotEmpty) {
      _platform.updateNicknameLocal(rNick);
    }
    final String rPin = (remote['pin_hash'] ?? '').toString().trim();
    if (rPin.isNotEmpty && _platform.pinHash.isEmpty) {
      _platform.pinHash = rPin;
    }

    final bool hasSavedBoard = _restoreBoardFromRaw(remote['board']);
    if (!hasSavedBoard) {
      _generateLevel(_level, persistNow: true);
    } else {
      _undoStack.clear();
      _selectedIndex = null;
      _hintGuide = null;
      _statusMessage =
          'Bulut kaydı yüklendi: ${_platform.nickname} (SV $_level)';
      _scheduleCloudAndScoreSync(immediate: true);
      if (mounted) setState(() {});
    }
  }

  List<int> _serializeBoardCodes() {
    final List<int> out = List<int>.filled(kTotalCells, 0);
    for (int i = 0; i < kTotalCells; i++) {
      final BoardTile? t = _board[i];
      if (t != null) {
        out[i] = (t.familyId + 1) * 10 + t.stage;
      }
    }
    if (_dragTile != null && _dragCurrentIdx != null) {
      out[_dragCurrentIdx!] =
          (_dragTile!.familyId + 1) * 10 + _dragTile!.stage;
    }
    return out;
  }

  String _persistLocalSnapshot() {
    if (_level > _bestLevel) _bestLevel = _level;
    if (_score > _bestScore) _bestScore = _score;
    return _platform.saveLocalState(
      level: _level,
      bestLevel: _bestLevel,
      score: _score,
      bestScore: _bestScore,
      gems: _gems,
      moveCount: _moveCount,
      soundMuted: _soundMuted,
      boardCodes: _serializeBoardCodes(),
    );
  }

  void _scheduleCloudAndScoreSync({bool immediate = false}) {
    final String snap = _persistLocalSnapshot();
    _cloudDebounceTimer?.cancel();
    if (immediate) {
      unawaited(_pushProgressToServer(snap));
    } else {
      _cloudDebounceTimer = Timer(const Duration(seconds: 4), () {
        unawaited(_pushProgressToServer(snap));
      });
    }
  }

  Future<void> _pushProgressToServer(String snap) async {
    await _platform.syncPlayerSession(maxStage: _bestLevel);
    await _platform.syncCloudSave(
      stage: _bestLevel,
      snapshotRaw: snap,
      forceOverwrite: true,
    );
    if (_score > _lastSubmittedScore && _score > 0) {
      _lastSubmittedScore = _score;
      final int durMs =
          DateTime.now().difference(_sessionStartedAt).inMilliseconds;
      final int rank = await _platform.submitScore(
        score: _score,
        maxStage: _bestLevel,
        moveCost: _moveCount,
        durationMs: durMs,
      );
      if (mounted && rank > 0) setState(() {});
    }
  }

  void _triggerObstacleCollision({
    required int fromCell,
    required int dr,
    required int dc,
    int? blockerIdx,
  }) {
    final int nowMs = DateTime.now().millisecondsSinceEpoch;
    final String key = '${fromCell}_${dr}_$dc';
    if (_armedBumpKey == key && (nowMs - _lastBumpEpochMs) < 340) return;
    _armedBumpKey = key;
    _lastBumpEpochMs = nowMs;

    GorpSfx.play('bump', a: 1);
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}

    final int r = fromCell ~/ kCols;
    final int c = fromCell % kCols;
    final int sparkId = _nextFxId++;
    final CollisionSpark spark = CollisionSpark(
      id: sparkId,
      normX: c + 0.5 + dc * 0.5,
      normY: r + 0.5 + dr * 0.5,
      dirX: dc.toDouble(),
      dirY: dr.toDouble(),
    );

    setState(() {
      _collisionSparks.add(spark);
      _dragBumpStamp = sparkId;
      _dragBumpAxisX = dc.toDouble();
      _dragBumpAxisY = dr.toDouble();

      if (blockerIdx != null && _board[blockerIdx] != null) {
        final int bumpId = _nextFxId++;
        _tileBumps[blockerIdx] = TileBump(
          id: bumpId,
          dx: dc.toDouble(),
          dy: dr.toDouble(),
        );
        Timer(const Duration(milliseconds: 230), () {
          if (mounted && _tileBumps[blockerIdx]?.id == bumpId) {
            setState(() {
              _tileBumps.remove(blockerIdx);
            });
          }
        });
      }
    });

    Timer(const Duration(milliseconds: 240), () {
      if (mounted) {
        setState(() {
          _collisionSparks.removeWhere((s) => s.id == sparkId);
        });
      }
    });
  }

  void _cancelActiveDragRestore() {
    if (_dragTile != null) {
      final int putIdx = _dragCurrentIdx ?? _dragOriginIdx ?? 0;
      if (_board[putIdx] == null) {
        _board[putIdx] = _dragTile;
      } else if (_dragOriginIdx != null && _board[_dragOriginIdx!] == null) {
        _board[_dragOriginIdx!] = _dragTile;
      }
    }
    _activePointerId = null;
    _pendingIdx = null;
    _grabOffset = Offset.zero;
    _dragTile = null;
    _dragOriginIdx = null;
    _dragCurrentIdx = null;
    _dragSubOffset = Offset.zero;
    _dragTiltRad = 0.0;
    _dragBumpStamp = 0;
    _armedBumpKey = '';
    _hoverMergeTargetIdx = null;
    _dragTrail = [];
  }

  void _pushUndo(List<TileSlot> snapshotCells, int prevScore) {
    _undoStack.add(BoardSnapshot(
      cells: List<TileSlot>.from(snapshotCells),
      score: prevScore,
    ));
    if (_undoStack.length > 25) _undoStack.removeAt(0);
  }

  Map<int, int> _bfsEmptyCorridor(List<TileSlot> cells, int originIdx) {
    final Map<int, int> parent = <int, int>{originIdx: -1};
    final List<int> queue = <int>[originIdx];
    int head = 0;

    while (head < queue.length) {
      final int cur = queue[head++];
      final int r = cur ~/ kCols;
      final int c = cur % kCols;

      const List<IntList> dirs = [
        [-1, 0],
        [1, 0],
        [0, -1],
        [0, 1],
      ];
      for (final IntList d in dirs) {
        final int nr = r + d[0];
        final int nc = c + d[1];
        if (nr < 0 || nr >= kRows || nc < 0 || nc >= kCols) continue;
        final int nIdx = nr * kCols + nc;
        if (parent.containsKey(nIdx)) continue;
        if (cells[nIdx] == null) {
          parent[nIdx] = cur;
          queue.add(nIdx);
        }
      }
    }
    return parent;
  }

  List<int> _reconstructPath(Map<int, int> parent, int targetEmptyIdx) {
    final List<int> rev = <int>[];
    int cur = targetEmptyIdx;
    while (cur >= 0) {
      rev.add(cur);
      cur = parent[cur] ?? -1;
    }
    return rev.reversed.toList();
  }

  Map<int, int> _findReachableMatchesForTile(
    List<TileSlot> cells,
    int originIdx,
    BoardTile tile,
    Map<int, int> corridorParents,
  ) {
    final Map<int, int> matchToApproach = <int, int>{};
    const List<IntList> dirs = [
      [-1, 0],
      [1, 0],
      [0, -1],
      [0, 1],
    ];

    for (final int emptyCell in corridorParents.keys) {
      final int r = emptyCell ~/ kCols;
      final int c = emptyCell % kCols;
      for (final IntList d in dirs) {
        final int nr = r + d[0];
        final int nc = c + d[1];
        if (nr < 0 || nr >= kRows || nc < 0 || nc >= kCols) continue;
        final int mIdx = nr * kCols + nc;
        if (mIdx == originIdx || matchToApproach.containsKey(mIdx)) continue;
        final BoardTile? other = cells[mIdx];
        if (other != null &&
            other.familyId == tile.familyId &&
            other.stage == tile.stage) {
          matchToApproach[mIdx] = emptyCell;
        }
      }
    }
    return matchToApproach;
  }

  void _refreshSelectionReachability(int originIdx, BoardTile tile) {
    final Map<int, int> parents = _bfsEmptyCorridor(_board, originIdx);
    final Set<int> empties = Set<int>.from(parents.keys)..remove(originIdx);
    final Map<int, int> matches =
        _findReachableMatchesForTile(_board, originIdx, tile, parents);
    _reachableEmpty = empties;
    _reachableMatchApproach = matches;
  }

  HintGuide? _findBestCorridorMove(List<TileSlot> cells) {
    HintGuide? bestDirect;
    int bestPriority = -1;

    for (int i = 0; i < kTotalCells; i++) {
      final BoardTile? t = cells[i];
      if (t == null) continue;
      final Map<int, int> parents = _bfsEmptyCorridor(cells, i);
      final Map<int, int> matches =
          _findReachableMatchesForTile(cells, i, t, parents);

      for (final MapEntry<int, int> entry in matches.entries) {
        final int targetIdx = entry.key;
        if (targetIdx < i) continue;
        final List<int> path = _reconstructPath(parents, entry.value);
        final int prio = t.stage * 100 + min(path.length, 6);
        if (prio > bestPriority) {
          bestPriority = prio;
          bestDirect = HintGuide(
            fromIdx: i,
            toIdx: targetIdx,
            corridor: <int>[...path, targetIdx],
            isMerge: true,
          );
        }
      }
    }
    if (bestDirect != null) return bestDirect;

    for (int i = 0; i < kTotalCells; i++) {
      final BoardTile? blocker = cells[i];
      if (blocker == null) continue;
      final Map<int, int> parents = _bfsEmptyCorridor(cells, i);
      for (final int emp in parents.keys) {
        if (emp == i) continue;
        cells[emp] = blocker;
        cells[i] = null;
        bool opensMerge = false;
        for (int a = 0; a < kTotalCells && !opensMerge; a++) {
          final BoardTile? ta = cells[a];
          if (ta == null) continue;
          final Map<int, int> pa = _bfsEmptyCorridor(cells, a);
          if (_findReachableMatchesForTile(cells, a, ta, pa).isNotEmpty) {
            opensMerge = true;
          }
        }
        cells[i] = blocker;
        cells[emp] = null;

        if (opensMerge) {
          return HintGuide(
            fromIdx: i,
            toIdx: emp,
            corridor: _reconstructPath(parents, emp),
            isMerge: false,
          );
        }
      }
    }
    return null;
  }

  bool _verifyBoardSolvable(List<TileSlot> startCells) {
    final List<TileSlot> sim = List<TileSlot>.from(startCells);
    int fakeId = 10000;

    for (int step = 0; step < 95; step++) {
      if (sim.every((t) => t == null)) return true;

      final HintGuide? move = _findBestCorridorMove(sim);
      if (move != null) {
        if (move.isMerge) {
          final BoardTile src = sim[move.fromIdx]!;
          sim[move.fromIdx] = null;
          if (src.stage >= 3) {
            sim[move.toIdx] = null;
          } else {
            sim[move.toIdx] = BoardTile(
              id: fakeId++,
              familyId: src.familyId,
              stage: src.stage + 1,
            );
          }
        } else {
          sim[move.toIdx] = sim[move.fromIdx];
          sim[move.fromIdx] = null;
        }
        continue;
      }

      final List<IntList> slides = <IntList>[];
      for (int i = 0; i < kTotalCells; i++) {
        if (sim[i] == null) continue;
        final Map<int, int> p = _bfsEmptyCorridor(sim, i);
        for (final int emp in p.keys) {
          if (emp != i) slides.add(<int>[i, emp]);
        }
      }
      if (slides.isEmpty) return false;
      final IntList pick = slides[_rng.nextInt(slides.length)];
      sim[pick[1]] = sim[pick[0]];
      sim[pick[0]] = null;
    }
    return sim.every((t) => t == null);
  }

  void _generateLevel(int lvl, {bool persistNow = true, bool updateUi = true}) {
    _royal.onLevelTransition(targetLevel: lvl, wasCleared: _levelCleared);
    _cancelActiveDragRestore();
    _comboTimer?.cancel();
    _victoryDelayTimer?.cancel();
    _justMergedTileId = null;
    _popEffects.clear();
    _collisionSparks.clear();
    _tileBumps.clear();
    _undoStack.clear();
    _selectedIndex = null;
    _blockedFlashIdx = null;
    _hintGuide = null;
    _reachableEmpty = {};
    _reachableMatchApproach = {};
    _combo = 0;
    _awaitingVictoryOverlay = false;
    _levelCleared = false;
    if (lvl > _bestLevel) _bestLevel = lvl;

    List<IntList> groupPatterns;
    int pickCount;

    if (lvl == 1) {
      groupPatterns = [
        [3, 2, 1, 1],
        [3, 2, 1, 1],
        [3, 2, 1, 1],
        [3, 2, 1, 1],
      ];
      pickCount = 3;
    } else if (lvl == 2) {
      groupPatterns = [
        [3, 2, 1, 1],
        [3, 2, 1, 1],
        [3, 2, 1, 1],
        [3, 2, 1, 1],
        [3, 2, 1, 1],
      ];
      pickCount = 4;
    } else if (lvl == 3) {
      groupPatterns = [
        [2, 2, 2, 1, 1],
        [2, 2, 2, 1, 1],
        [3, 2, 1, 1],
        [3, 2, 1, 1],
        [3, 2, 1, 1],
      ];
      pickCount = 4;
    } else {
      final int variant = (lvl - 4) % 4;
      if (variant == 0) {
        groupPatterns = List<IntList>.generate(6, (_) => <int>[3, 2, 1, 1]);
      } else if (variant == 1) {
        groupPatterns = [
          [2, 2, 2, 1, 1],
          [2, 2, 2, 1, 1],
          [2, 2, 2, 1, 1],
          [3, 2, 2],
          [3, 2, 2],
          [3, 2, 2],
        ];
      } else if (variant == 2) {
        groupPatterns = [
          [2, 2, 1, 1, 1, 1],
          [2, 2, 1, 1, 1, 1],
          [3, 2, 1, 1],
          [3, 2, 1, 1],
          [3, 2, 2],
        ];
      } else {
        groupPatterns = [
          [3, 2, 1, 1],
          [3, 2, 1, 1],
          [2, 2, 2, 1, 1],
          [2, 2, 2, 1, 1],
          [3, 2, 2],
          [3, 3],
        ];
      }
      pickCount = 5;
    }

    final int unlockedCount = _unlockedFamilyCountForLevel(lvl);
    final int featuredFam = (lvl >= 2 && lvl <= 7)
        ? (unlockedCount - 1)
        : ((lvl * 5) % unlockedCount);

    final List<int> candidates =
        List<int>.generate(unlockedCount, (i) => i)
          ..remove(featuredFam)
          ..shuffle(_rng);
    final List<int> activePool = <int>[
      featuredFam,
      ...candidates.take(max(1, pickCount - 1)),
    ]..shuffle(_rng);

    List<TileSlot> chosenBoard = List<TileSlot>.filled(kTotalCells, null);

    for (int attempt = 0; attempt < 45; attempt++) {
      final List<BoardTile> generated = <BoardTile>[];
      for (int g = 0; g < groupPatterns.length; g++) {
        final int famId = activePool[g % activePool.length];
        for (final int stg in groupPatterns[g]) {
          generated.add(BoardTile(
            id: _nextTileId++,
            familyId: famId,
            stage: stg,
          ));
        }
      }

      final List<int> slots =
          List<int>.generate(kTotalCells, (i) => i)..shuffle(_rng);
      final List<TileSlot> candidate = List<TileSlot>.filled(kTotalCells, null);
      for (int i = 0; i < generated.length; i++) {
        candidate[slots[i]] = generated[i];
      }

      int adjacentSame = 0;
      for (int r = 0; r < kRows; r++) {
        for (int c = 0; c < kCols; c++) {
          final BoardTile? cur = candidate[r * kCols + c];
          if (cur == null) continue;
          if (c + 1 < kCols) {
            final BoardTile? right = candidate[r * kCols + c + 1];
            if (right != null &&
                right.familyId == cur.familyId &&
                right.stage == cur.stage) {
              adjacentSame++;
            }
          }
          if (r + 1 < kRows) {
            final BoardTile? down = candidate[(r + 1) * kCols + c];
            if (down != null &&
                down.familyId == cur.familyId &&
                down.stage == cur.stage) {
              adjacentSame++;
            }
          }
        }
      }

      final bool goodObstacleBalance = lvl == 1 || adjacentSame <= 3;
      if (goodObstacleBalance && _verifyBoardSolvable(candidate)) {
        chosenBoard = candidate;
        break;
      }
      chosenBoard = candidate;
    }

    for (int i = 0; i < kTotalCells; i++) {
      _board[i] = chosenBoard[i];
    }

    _activeFamilyId = featuredFam;
    if (lvl == 1) {
      _statusMessage =
          'Taşları boş koridorlardan sürükle • Önü kapalı olanlar birleşmez!';
      _hintGuide = _findBestCorridorMove(_board);
    } else if (lvl >= 2 && lvl <= 7) {
      _statusMessage =
          '🆕 Yeni Menü: ${kFamilies[featuredFam].name}! • SV $lvl başladı';
    } else {
      final String menuSummary =
          activePool.take(3).map((id) => kFamilies[id].name).join(', ');
      _statusMessage = 'SV $lvl • Günün Menüsü: $menuSummary';
    }

    _setupRushAndIceForCurrentBoard(lvl);
    if (persistNow) _scheduleCloudAndScoreSync(immediate: true);
    if (updateUi && mounted) setState(() {});
  }

  int? _hitTestCell(Offset localPos, double cellSize, double gap) {
    final double step = cellSize + gap;
    final double gridW = cellSize * kCols + gap * (kCols - 1);
    final double gridH = cellSize * kRows + gap * (kRows - 1);
    if (localPos.dx < -10 ||
        localPos.dy < -10 ||
        localPos.dx > gridW + 10 ||
        localPos.dy > gridH + 10) {
      return null;
    }
    final int col = (localPos.dx / step).floor().clamp(0, kCols - 1);
    final int row = (localPos.dy / step).floor().clamp(0, kRows - 1);
    return row * kCols + col;
  }

  Offset _cellCenter(int idx, double cellSize, double gap) {
    final double step = cellSize + gap;
    final int r = idx ~/ kCols;
    final int c = idx % kCols;
    return Offset(c * step + cellSize / 2, r * step + cellSize / 2);
  }

  void _onBoardPointerDown(
    PointerDownEvent e,
    double cellSize,
    double gap,
  ) {
    if (_levelCleared ||
        _awaitingVictoryOverlay ||
        _isAnimatingSlide ||
        _activePointerId != null) {
      return;
    }
    final int? idx = _hitTestCell(e.localPosition, cellSize, gap);
    if (idx == null) return;

    final BoardTile? tile = _board[idx];
    if (tile == null) {
      if (_selectedIndex != null && _reachableEmpty.contains(idx)) {
        _animateCorridorAction(_selectedIndex!, idx, isMerge: false).then((_) => _onNonMergeSlideCompleted());
      } else if (_selectedIndex != null) {
        setState(() {
          _selectedIndex = null;
          _reachableEmpty = {};
          _reachableMatchApproach = {};
        });
      }
      return;
    }

    if (_royal.isTileFrozen(tile.id)) {
      if (_selectedIndex != null &&
          _selectedIndex != idx &&
          _reachableMatchApproach.containsKey(idx)) {
        _animateCorridorAction(_selectedIndex!, idx, isMerge: true);
        return;
      }
      _onTapFrozenTile(idx);
      return;
    }

    GorpSfx.play('pickup');

    _activePointerId = e.pointer;
    _pendingIdx = idx;
    _pointerDownPos = e.localPosition;
    _lastPointerPos = e.localPosition;
    _blockedFlashIdx = null;
    if (_activeFamilyId != tile.familyId) {
      setState(() {
        _activeFamilyId = tile.familyId;
      });
    }
  }

  void _onBoardPointerMove(
    PointerMoveEvent e,
    double cellSize,
    double gap,
  ) {
    if (e.pointer != _activePointerId) return;
    final Offset ptr = e.localPosition;
    final Offset moveVec = ptr - _lastPointerPos;
    _lastPointerPos = ptr;

    if (_dragTile == null) {
      final int? pIdx = _pendingIdx;
      if (pIdx == null || _board[pIdx] == null) return;
      if ((ptr - _pointerDownPos).distance < 4.5) return;

      final BoardTile lifted = _board[pIdx]!;
      final Offset rawAnchor = ptr - _cellCenter(pIdx, cellSize, gap);
      final double maxAnchor = cellSize * 0.45;

      _board[pIdx] = null;
      _dragTile = lifted;
      _dragOriginIdx = pIdx;
      _dragCurrentIdx = pIdx;
      _grabOffset = Offset(
        rawAnchor.dx.clamp(-maxAnchor, maxAnchor),
        rawAnchor.dy.clamp(-maxAnchor, maxAnchor),
      );
      _dragSubOffset = Offset.zero;
      _dragTiltRad = 0.0;
      _dragBumpStamp = 0;
      _corridorStepCount = 0;
      _armedBumpKey = '';
      _hoverMergeTargetIdx = null;
      _dragTrail = <int>[pIdx];
      _selectedIndex = null;
      _hintGuide = null;
      _refreshSelectionReachability(pIdx, lifted);
      setState(() {});
      return;
    }

    if (_dragCurrentIdx == null) return;

    final Offset desiredCenter = ptr - _grabOffset;
    _dragTiltRad =
        (_dragTiltRad * 0.72 + (moveVec.dx * 0.006).clamp(-0.09, 0.09) * 0.28)
            .clamp(-0.09, 0.09);

    final double step = cellSize + gap;
    const List<IntList> dirs = [
      [-1, 0],
      [1, 0],
      [0, -1],
      [0, 1],
    ];

    bool movedCell = false;
    for (int hop = 0; hop < 10; hop++) {
      final int cur = _dragCurrentIdx!;
      final int cr = cur ~/ kCols;
      final int cc = cur % kCols;
      final Offset curCenter = _cellCenter(cur, cellSize, gap);
      final double curDist = (desiredCenter - curCenter).distance;

      int? bestNext;
      double bestDist = curDist - 1.8;

      for (final IntList d in dirs) {
        final int nr = cr + d[0];
        final int nc = cc + d[1];
        if (nr < 0 || nr >= kRows || nc < 0 || nc >= kCols) continue;
        final int nIdx = nr * kCols + nc;
        if (_board[nIdx] != null) continue;

        final double nDist =
            (desiredCenter - _cellCenter(nIdx, cellSize, gap)).distance;
        if (nDist < bestDist) {
          bestDist = nDist;
          bestNext = nIdx;
        }
      }

      if (bestNext != null) {
        _dragCurrentIdx = bestNext;
        movedCell = true;
        _armedBumpKey = '';
        if (_dragTrail.length >= 2 &&
            _dragTrail[_dragTrail.length - 2] == bestNext) {
          _dragTrail.removeLast();
          _corridorStepCount = max(0, _corridorStepCount - 1);
        } else {
          _dragTrail.add(bestNext);
          _corridorStepCount++;
        }
      } else {
        break;
      }
    }

    if (movedCell) {
      GorpSfx.play('slide', a: _corridorStepCount.toDouble());
    }

    final int cur = _dragCurrentIdx!;
    final int cr = cur ~/ kCols;
    final int cc = cur % kCols;
    final Offset curCenter = _cellCenter(cur, cellSize, gap);
    final Offset delta = desiredCenter - curCenter;

    if (delta.distance < cellSize * 0.18) _armedBumpKey = '';

    int? aimedMatch;
    for (final IntList d in dirs) {
      final int nr = cr + d[0];
      final int nc = cc + d[1];
      if (nr < 0 || nr >= kRows || nc < 0 || nc >= kCols) continue;
      final int mIdx = nr * kCols + nc;
      final BoardTile? neighbor = _board[mIdx];
      if (neighbor != null &&
          neighbor.familyId == _dragTile!.familyId &&
          neighbor.stage == _dragTile!.stage) {
        final Offset mCenter = _cellCenter(mIdx, cellSize, gap);
        if ((desiredCenter - mCenter).distance < cellSize * 0.42 ||
            (ptr - mCenter).distance < cellSize * 0.35) {
          _commitDragMerge(mIdx);
          return;
        }
        final double proj = delta.dx * d[1] + delta.dy * d[0];
        final double perp = (delta.dx * d[0] - delta.dy * d[1]).abs();
        if (proj > step * 0.20 && perp < step * 0.56) {
          aimedMatch = mIdx;
        }
      }
    }
    _hoverMergeTargetIdx = aimedMatch;

    if (!movedCell) {
      int? pushDr;
      int? pushDc;
      if (delta.dx.abs() >= delta.dy.abs() &&
          delta.dx.abs() > cellSize * 0.38 &&
          moveVec.dx * delta.dx > 0.5) {
        pushDr = 0;
        pushDc = delta.dx > 0 ? 1 : -1;
      } else if (delta.dy.abs() > delta.dx.abs() &&
          delta.dy.abs() > cellSize * 0.38 &&
          moveVec.dy * delta.dy > 0.5) {
        pushDr = delta.dy > 0 ? 1 : -1;
        pushDc = 0;
      }

      if (pushDr != null && pushDc != null) {
        final int nr = cr + pushDr;
        final int nc = cc + pushDc;
        if (nr < 0 || nr >= kRows || nc < 0 || nc >= kCols) {
          _triggerObstacleCollision(fromCell: cur, dr: pushDr, dc: pushDc);
        } else {
          final int nIdx = nr * kCols + nc;
          final BoardTile? blk = _board[nIdx];
          if (blk != null &&
              !(blk.familyId == _dragTile!.familyId &&
                  blk.stage == _dragTile!.stage)) {
            _triggerObstacleCollision(
              fromCell: cur,
              dr: pushDr,
              dc: pushDc,
              blockerIdx: nIdx,
            );
          }
        }
      }
    }

    double limitAxis(int dr, int dc, double rawVal) {
      final int nr = cr + dr;
      final int nc = cc + dc;
      if (nr < 0 || nr >= kRows || nc < 0 || nc >= kCols) {
        return rawVal.clamp(0.0, 4.0);
      }
      final int nIdx = nr * kCols + nc;
      final BoardTile? blocker = _board[nIdx];
      if (blocker == null) return rawVal.clamp(0.0, step * 0.48);
      if (blocker.familyId == _dragTile!.familyId &&
          blocker.stage == _dragTile!.stage) {
        return rawVal.clamp(0.0, step * 0.42);
      }
      return rawVal.clamp(0.0, 5.0);
    }

    double subX = delta.dx >= 0
        ? limitAxis(0, 1, delta.dx)
        : -limitAxis(0, -1, -delta.dx);
    double subY = delta.dy >= 0
        ? limitAxis(1, 0, delta.dy)
        : -limitAxis(-1, 0, -delta.dy);

    if (subX.abs() >= subY.abs()) {
      subY = subY.clamp(-3.5, 3.5);
    } else {
      subX = subX.clamp(-3.5, 3.5);
    }

    _dragSubOffset = Offset(subX, subY);
    _refreshSelectionReachability(cur, _dragTile!);
    setState(() {});
  }

  void _onBoardPointerUp(PointerUpEvent e) {
    if (e.pointer != _activePointerId) return;

    if (_dragTile == null) {
      final int? tappedIdx = _pendingIdx;
      _activePointerId = null;
      _pendingIdx = null;
      if (tappedIdx != null) _handleCleanTileTap(tappedIdx);
      return;
    }

    final BoardTile moving = _dragTile!;
    final int origin = _dragOriginIdx!;
    final int current = _dragCurrentIdx!;
    final int? mergeTarget = _hoverMergeTargetIdx;

    if (mergeTarget != null && _board[mergeTarget] != null) {
      _commitDragMerge(mergeTarget);
      return;
    }

    bool moved = false;
    if (current != origin) {
      final List<TileSlot> prevSnap = List<TileSlot>.from(_board);
      prevSnap[origin] = moving;
      _pushUndo(prevSnap, _score);
      _moveCount++;
      moved = true;
      GorpSfx.play('drop');
    }

    _board[current] = moving;
    _activePointerId = null;
    _pendingIdx = null;
    _grabOffset = Offset.zero;
    _dragTile = null;
    _dragOriginIdx = null;
    _dragCurrentIdx = null;
    _dragSubOffset = Offset.zero;
    _dragTiltRad = 0.0;
    _dragBumpStamp = 0;
    _hoverMergeTargetIdx = null;
    _dragTrail = <int>[];
    _reachableEmpty = {};
    _reachableMatchApproach = {};
    if (moved) {
      _persistLocalSnapshot();
      _onNonMergeSlideCompleted();
    }
    setState(() {});
  }

  void _onBoardPointerCancel(PointerCancelEvent e) {
    if (e.pointer != _activePointerId) return;
    _cancelActiveDragRestore();
    setState(() {});
  }

  void _handleCleanTileTap(int tappedIdx) {
    final BoardTile? tapped = _board[tappedIdx];
    if (tapped == null) return;

    if (_selectedIndex == null || _board[_selectedIndex!] == null) {
      setState(() {
        _selectedIndex = tappedIdx;
        _activeFamilyId = tapped.familyId;
        _refreshSelectionReachability(tappedIdx, tapped);
      });
      return;
    }

    final int prevIdx = _selectedIndex!;
    if (prevIdx == tappedIdx) {
      setState(() {
        _selectedIndex = null;
        _reachableEmpty = {};
        _reachableMatchApproach = {};
      });
      return;
    }

    final BoardTile prevTile = _board[prevIdx]!;
    final bool sameKind =
        prevTile.familyId == tapped.familyId && prevTile.stage == tapped.stage;

    if (sameKind) {
      if (_reachableMatchApproach.containsKey(tappedIdx)) {
        _animateCorridorAction(prevIdx, tappedIdx, isMerge: true);
      } else {
        GorpSfx.play('bump', a: 2);
        try {
          HapticFeedback.heavyImpact();
        } catch (_) {}
        final int bumpId = _nextFxId++;
        setState(() {
          _blockedFlashIdx = tappedIdx;
          _tileBumps[tappedIdx] = TileBump(id: bumpId, dx: 1.0, dy: 0.0);
          _statusMessage =
              '⛔ Önünde engel var! Önce aradaki taşları boş kareye sürükleyip yol aç.';
        });
        Timer(const Duration(milliseconds: 420), () {
          if (mounted) {
            setState(() {
              if (_blockedFlashIdx == tappedIdx) _blockedFlashIdx = null;
              _tileBumps.remove(tappedIdx);
            });
          }
        });
      }
      return;
    }

    setState(() {
      _selectedIndex = tappedIdx;
      _activeFamilyId = tapped.familyId;
      _refreshSelectionReachability(tappedIdx, tapped);
    });
  }

  Future<void> _animateCorridorAction(
    int fromIdx,
    int targetIdx, {
    required bool isMerge,
  }) async {
    if (_isAnimatingSlide) return;
    final BoardTile? moving = _board[fromIdx];
    if (moving == null) return;

    final Map<int, int> parents = _bfsEmptyCorridor(_board, fromIdx);
    int? approachIdx;
    if (isMerge) {
      final Map<int, int> matches =
          _findReachableMatchesForTile(_board, fromIdx, moving, parents);
      approachIdx = matches[targetIdx];
    } else if (parents.containsKey(targetIdx)) {
      approachIdx = targetIdx;
    }
    if (approachIdx == null) return;

    final List<int> path = _reconstructPath(parents, approachIdx);
    final List<TileSlot> prevSnap = List<TileSlot>.from(_board);
    final int prevScore = _score;

    _isAnimatingSlide = true;
    _selectedIndex = null;
    _hintGuide = null;
    _reachableEmpty = {};
    _reachableMatchApproach = {};

    _board[fromIdx] = null;
    _dragTile = moving;
    _dragOriginIdx = fromIdx;
    _dragCurrentIdx = fromIdx;
    _dragSubOffset = Offset.zero;
    _dragTiltRad = 0.0;
    _dragTrail = <int>[fromIdx];
    setState(() {});

    for (int i = 1; i < path.length; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 34));
      if (!mounted) return;
      _dragCurrentIdx = path[i];
      _dragTrail.add(path[i]);
      GorpSfx.play('slide', a: i.toDouble());
      setState(() {});
    }

    if (!isMerge) {
      _pushUndo(prevSnap, prevScore);
      _moveCount++;
      _board[approachIdx] = moving;
      _dragTile = null;
      _dragOriginIdx = null;
      _dragCurrentIdx = null;
      _dragTrail = <int>[];
      _isAnimatingSlide = false;
      GorpSfx.play('drop');
      _persistLocalSnapshot();
      setState(() {});
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 28));
    if (!mounted) return;
    _dragTile = null;
    _dragOriginIdx = null;
    _dragCurrentIdx = null;
    _dragTrail = <int>[];
    _isAnimatingSlide = false;
    _applyMergeOrPop(
      movingTile: moving,
      prevBoardBeforeLift: prevSnap,
      targetIdx: targetIdx,
      approachIdx: approachIdx,
    );
  }

  void _commitDragMerge(int targetIdx) {
    if (_dragTile == null || _dragOriginIdx == null) return;
    final BoardTile moving = _dragTile!;
    final int origin = _dragOriginIdx!;
    final int? approachCell = _dragCurrentIdx;
    final List<TileSlot> prevSnap = List<TileSlot>.from(_board);
    prevSnap[origin] = moving;

    _activePointerId = null;
    _pendingIdx = null;
    _grabOffset = Offset.zero;
    _dragTile = null;
    _dragOriginIdx = null;
    _dragCurrentIdx = null;
    _dragSubOffset = Offset.zero;
    _dragTiltRad = 0.0;
    _dragBumpStamp = 0;
    _hoverMergeTargetIdx = null;
    _dragTrail = <int>[];
    _reachableEmpty = {};
    _reachableMatchApproach = {};

    _applyMergeOrPop(
      movingTile: moving,
      prevBoardBeforeLift: prevSnap,
      targetIdx: targetIdx,
      approachIdx: approachCell,
    );
  }

  void _applyMergeOrPop({
    required BoardTile movingTile,
    required List<TileSlot> prevBoardBeforeLift,
    required int targetIdx,
    int? approachIdx,
  }) {
    _pushUndo(prevBoardBeforeLift, _score);
    _moveCount++;
    _hintGuide = null;
    _selectedIndex = null;

    final ItemFamily fam = kFamilies[movingTile.familyId % kFamilies.length];
    _bumpCombo();

    if (movingTile.stage < 3) {
      final int nextStage = movingTile.stage + 1;
      final int gained = (nextStage == 2 ? 30 : 75) * _combo;
      final int mergedId = _nextTileId++;
      GorpSfx.play('merge', a: nextStage.toDouble(), b: _combo.toDouble());
      try {
        HapticFeedback.lightImpact();
      } catch (_) {}

      setState(() {
        _justMergedTileId = mergedId;
        _board[targetIdx] = BoardTile(
          id: mergedId,
          familyId: movingTile.familyId,
          stage: nextStage,
        );
        _score += gained;
        if (_score > _bestScore) _bestScore = _score;
        _activeFamilyId = movingTile.familyId;
        _spawnPopEffect(
          targetIdx,
          nextStage == 3 ? const Color(0xFFF59E0B) : fam.accent,
          '+$gained',
          isBigPop: false,
        );
        _statusMessage = nextStage == 3
            ? '✨ ${fam.stageNames[2]} ★ hazır! Yolu açıp diğer ★ ile buluşturunca patlar!'
            : '${fam.stageNames[nextStage - 1]} üretildi (+$gained Puan) • 1 kare boşaldı!';
      });

      _scheduleCloudAndScoreSync(immediate: false);

      Timer(const Duration(milliseconds: 280), () {
        if (mounted && _justMergedTileId == mergedId) {
          setState(() {
            _justMergedTileId = null;
          });
        }
      });
    } else {
      // STAGE 3 ★ + ★ => DEV TOZ-DUMAN GIRDABI IKI KAREYI BIRDEN KAPLAR!
      final int gained = 180 * _combo;
      final bool gemBonus = _combo >= 3;
      GorpSfx.play('pop', a: _combo.toDouble());
      try {
        HapticFeedback.mediumImpact();
      } catch (_) {}

      int? adjacentFrom;
      if (approachIdx != null && approachIdx != targetIdx) {
        final int dr = (approachIdx ~/ kCols - targetIdx ~/ kCols).abs();
        final int dc = (approachIdx % kCols - targetIdx % kCols).abs();
        if (dr + dc == 1) {
          adjacentFrom = approachIdx;
        } else {
          // Miknatisla uzaktan cekildiyse kalkis karesinde de duman cikar
          _spawnPopEffect(
            approachIdx,
            fam.accent,
            '💨',
            isBigPop: true,
            comboScale: 1,
          );
        }
      }

      bool clearedNow = false;
      setState(() {
        _justMergedTileId = null;
        _board[targetIdx] = null;
        _score += gained;
        if (gemBonus) _gems += 1;
        _activeFamilyId = movingTile.familyId;
        _spawnPopEffect(
          targetIdx,
          fam.accent,
          _combo > 1 ? 'x$_combo +$gained' : '+$gained',
          isBigPop: true,
          fromCellIndex: adjacentFrom,
          comboScale: _combo,
        );
        _statusMessage = gemBonus
            ? '💨 Kombo Toz Duman! +$gained Puan & +1 💎'
            : '💨 ${fam.stageNames[2]} toz duman oldu, koridor açıldı! (+$gained Puan)';

        if (_remainingTiles == 0) {
          clearedNow = true;
          _awaitingVictoryOverlay = true;
          _gems += 5;
          _score += 300 * _level;
          if (_level + 1 > _bestLevel) _bestLevel = _level + 1;
          _statusMessage = '🎉 Tahta tertemiz! SV $_level tamamlandı (+5 💎)';
        }
        if (_score > _bestScore) _bestScore = _score;
      });

      _scheduleCloudAndScoreSync(immediate: clearedNow);

      if (clearedNow) {
        _victoryDelayTimer?.cancel();
        _victoryDelayTimer = Timer(const Duration(milliseconds: 950), () {
          if (!mounted) return;
          GorpSfx.play('victory');
          setState(() {
            _awaitingVictoryOverlay = false;
            _levelCleared = true;
          });
        });
      }
    }
  }

  void _bumpCombo() {
    _combo++;
    _comboTimer?.cancel();
    _comboTimer = Timer(const Duration(milliseconds: 4000), () {
      if (mounted) {
        setState(() {
          _combo = 0;
        });
      }
    });
  }

  void _spawnPopEffect(
    int cellIndex,
    Color color,
    String label, {
    required bool isBigPop,
    int? fromCellIndex,
    int comboScale = 1,
  }) {
    final String effectiveLabel = _handleRoyalPop(label, isBigPop: isBigPop, comboScale: comboScale);
    Timer.run(() => _processPostMergeHazards(cellIndex));
    final int fxId = _nextFxId++;
    _popEffects.add(PopEffect(
      id: fxId,
      cellIndex: cellIndex,
      fromCellIndex: fromCellIndex,
      color: color,
      label: effectiveLabel,
      isBigPop: isBigPop,
      comboScale: comboScale,
    ));
    Timer(Duration(milliseconds: isBigPop ? 1060 : 420), () {
      if (mounted) {
        setState(() {
          _popEffects.removeWhere((e) => e.id == fxId);
        });
      }
    });
  }

  void _showHint() {
    if (_inDailyCup) _cup.addHintPenaltySeconds(4);
    if (_levelCleared || _awaitingVictoryOverlay || _isAnimatingSlide) return;
    _cancelActiveDragRestore();
    GorpSfx.play('pickup');
    final HintGuide? guide = _findBestCorridorMove(_board);
    setState(() {
      _selectedIndex = null;
      _reachableEmpty = {};
      _reachableMatchApproach = {};
      _hintGuide = guide;
      if (guide != null) {
        final BoardTile t = _board[guide.fromIdx]!;
        _activeFamilyId = t.familyId;
        if (guide.isMerge) {
          _statusMessage = t.stage == 3
              ? '💨 Yeşil koridor açık! İki ★ parçayı sürükleyip toz duman et!'
              : '✨ Yeşil koridor boyunca sürükleyip birleştirebilirsin.';
        } else {
          _statusMessage =
              '🧭 Tüm çiftlerin önü kapalı: Önce işaretli taşı boş kareye kaydır!';
        }
      } else {
        _statusMessage = 'Taşları karıştırarak yeni koridor açabilirsin!';
      }
    });
  }

  void _undoLastMove() {
    if (_inDailyCup) {
      GorpSfx.play('drop');
      _cup.notifyCupBanner('\u{1F512} Ortak Turnuva disiplininde Geri Al kapal\u0131d\u0131r!');
      return;
    }
    if (_undoStack.isNotEmpty) _royal.onUndoUsed();
    if (_levelCleared || _awaitingVictoryOverlay || _isAnimatingSlide) return;
    _cancelActiveDragRestore();
    if (_undoStack.isEmpty) {
      GorpSfx.play('bump', a: 1);
      setState(() {
        _statusMessage = 'Geri alınacak hamle yok.';
      });
      return;
    }
    GorpSfx.play('drop');
    final BoardSnapshot snap = _undoStack.removeLast();
    setState(() {
      _justMergedTileId = null;
      for (int i = 0; i < kTotalCells; i++) {
        _board[i] = snap.cells[i];
      }
      _score = snap.score;
      _selectedIndex = null;
      _hintGuide = null;
      _reachableEmpty = {};
      _reachableMatchApproach = {};
      _statusMessage = 'Son hamle geri alındı.';
    });
    _persistLocalSnapshot();
  }

  void _shuffleBoard() {
    if (_levelCleared || _awaitingVictoryOverlay || _isAnimatingSlide) return;
    _cancelActiveDragRestore();
    if (_gems < 3) {
      GorpSfx.play('bump', a: 1);
      setState(() {
        _statusMessage = 'Karıştırmak için 3 💎 gerekli.';
      });
      return;
    }
    final List<BoardTile> tiles = <BoardTile>[];
    for (int i = 0; i < kTotalCells; i++) {
      if (_board[i] != null) tiles.add(_board[i]!);
    }
    if (tiles.length < 2) return;

    final List<TileSlot> prevSnap = List<TileSlot>.from(_board);
    _pushUndo(prevSnap, _score);
    _royal.crackSomeIceOnShuffle(2);
    if (_inDailyCup) _cup.addExtraMoves(3);

    List<TileSlot> candidate = List<TileSlot>.filled(kTotalCells, null);
    for (int attempt = 0; attempt < 20; attempt++) {
      final List<int> slots =
          List<int>.generate(kTotalCells, (i) => i)..shuffle(_rng);
      candidate = List<TileSlot>.filled(kTotalCells, null);
      for (int i = 0; i < tiles.length; i++) {
        candidate[slots[i]] = tiles[i];
      }
      if (_findBestCorridorMove(candidate) != null) break;
    }

    GorpSfx.play('slide', a: 4);
    setState(() {
      _justMergedTileId = null;
      _gems -= 3;
      for (int i = 0; i < kTotalCells; i++) {
        _board[i] = candidate[i];
      }
      _selectedIndex = null;
      _hintGuide = null;
      _reachableEmpty = {};
      _reachableMatchApproach = {};
      _statusMessage = 'Tahta yeniden dizildi, yeni koridorlar açıldı (-3 💎).';
    });
    _scheduleCloudAndScoreSync(immediate: false);
  }

  void _useMagnet() {
    if (_inDailyCup) {
      GorpSfx.play('drop');
      _cup.notifyCupBanner('\u{1F512} Adil yar\u0131\u015f i\u00e7in Turnuvada M\u0131knat\u0131s kapal\u0131d\u0131r!');
      return;
    }
    if (_levelCleared || _awaitingVictoryOverlay || _isAnimatingSlide) return;
    _cancelActiveDragRestore();
    if (_gems < 5) {
      GorpSfx.play('bump', a: 1);
      setState(() {
        _statusMessage = 'Mıknatıs için 5 💎 gerekli.';
      });
      return;
    }

    int? pickA;
    int? pickB;
    int bestPrio = -1;
    for (int i = 0; i < kTotalCells; i++) {
      final BoardTile? a = _board[i];
      if (a == null) continue;
      final Map<int, int> pa = _bfsEmptyCorridor(_board, i);
      final Map<int, int> openMatches =
          _findReachableMatchesForTile(_board, i, a, pa);

      for (int j = i + 1; j < kTotalCells; j++) {
        final BoardTile? b = _board[j];
        if (b == null) continue;
        if (a.familyId == b.familyId && a.stage == b.stage) {
          final bool isBlocked = !openMatches.containsKey(j);
          final int prio = (isBlocked ? 1000 : 0) + a.stage * 50;
          if (prio > bestPrio) {
            bestPrio = prio;
            pickA = i;
            pickB = j;
          }
        }
      }
    }

    if (pickA == null || pickB == null) return;
    final List<TileSlot> prevSnap = List<TileSlot>.from(_board);
    final BoardTile moving = _board[pickA]!;
    _gems -= 5;
    _board[pickA] = null;
    _applyMergeOrPop(
      movingTile: moving,
      prevBoardBeforeLift: prevSnap,
      targetIdx: pickB,
      approachIdx: pickA,
    );
  }

  Future<void> _openLeaderboardDialog() async {
    _cancelActiveDragRestore();
    GorpSfx.play('pickup');
    final String snap = _persistLocalSnapshot();
    unawaited(_pushProgressToServer(snap));

    await showDialog<void>(
      context: context,
      builder: (ctx) => _LeaderboardModal(
        platform: _platform,
        currentScore: _score,
        currentLevel: _bestLevel,
      ),
    );
  }

  Future<void> _openProfileDialog() async {
    _cancelActiveDragRestore();
    GorpSfx.play('pickup');

    await showDialog<void>(
      context: context,
      builder: (ctx) => _ProfileCloudModal(
        platform: _platform,
        bestLevel: _bestLevel,
        bestScore: _bestScore,
        currentLevel: _level,
        unlockedFamilies: _unlockedFamilyCountForLevel(_bestLevel),
        totalFamilies: kFamilies.length,
        onSavedIdentity: () {
          _lastSubmittedScore = 0;
          _scheduleCloudAndScoreSync(immediate: true);
          if (mounted) {
            setState(() {
              _statusMessage = 'Profil eşitlendi: ${_platform.nickname}';
            });
          }
        },
        onResetLevel: () => _generateLevel(_level, persistNow: true),
        onRestoreSnapshot: (JsonMap snap) {
          _applyRemoteSnapshot(snap);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool modalOpen = ModalRoute.of(context)?.isCurrent == false;
    final bool pausedNow = !_isAppActive || modalOpen;
    _cup.isPaused = pausedNow;
    _royal.syncPauseState(
      pausedNow || _inDailyCup || _levelCleared || _awaitingVictoryOverlay,
    );

    ItemFamily? activeFam = _activeFamilyId != null
        ? kFamilies[_activeFamilyId! % kFamilies.length]
        : null;
    if (activeFam == null) {
      for (final TileSlot s in _board) {
        if (s != null) {
          activeFam = kFamilies[s.familyId % kFamilies.length];
          break;
        }
      }
      activeFam ??= kFamilies.first;
    }

    final bool showEvents = _inDailyCup || _royal.liveEventsEnabled;
    final bool showRush = !_inDailyCup &&
        showEvents &&
        _level >= KafeRoyalController.kUnlockRushAndIce &&
        _royal.rushWavesLeft > 0;
    final bool showRecipe = _royal.showRecipeStrip;

    return Scaffold(
      backgroundColor: const Color(0xFF24160D),
      body: TickerMode(
        enabled: _isAppActive,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints screen) {
              const double gap = 7.0;
              const double boardPad = 10.0;
              final double chromeH = 175.0 +
                  (_inDailyCup ? 66.0 : (showEvents ? 87.0 : 0.0)) +
                  (showRush ? 24.0 : 0.0) +
                  (showRecipe ? 46.0 : 0.0);

              final double maxBoardH =
                  (screen.maxHeight - chromeH).clamp(155.0, 670.0);
              final double maxBoardW =
                  (screen.maxWidth - 34.0).clamp(200.0, 402.0);
              final double cellByW =
                  (maxBoardW - boardPad * 2 - gap * (kCols - 1)) / kCols;
              final double cellByH =
                  (maxBoardH - boardPad * 2 - gap * (kRows - 1)) / kRows;
              final double cellSize = min(cellByW, cellByH).clamp(24.0, 74.0);

              final double gridW = cellSize * kCols + gap * (kCols - 1);
              final double gridH = cellSize * kRows + gap * (kRows - 1);
              final double boardW = gridW + boardPad * 2;
              final double frameW = max(boardW + 26.0, 324.0);

              Widget tray = RepaintBoundary(
                child: _buildBoardTray(
                  cellSize: cellSize,
                  gap: gap,
                  boardPad: boardPad,
                  gridW: gridW,
                  gridH: gridH,
                ),
              );
              if (_boardShakeStamp > 0) {
                tray = TweenAnimationBuilder<double>(
                  key: ValueKey<int>(_boardShakeStamp),
                  tween: Tween<double>(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 240),
                  builder: (BuildContext context, double t, Widget? child) {
                    final double dx = sin(t * pi * 4) * (1.0 - t) * 4.0;
                    return Transform.translate(
                      offset: Offset(dx, 0),
                      child: child,
                    );
                  },
                  child: tray,
                );
              }

              return Center(
                child: Container(
                  width: frameW,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[Color(0xFFFCF7EE), Color(0xFFF3E6D1)],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFD2B28B), width: 2),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withAlpha(135),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: <Widget>[
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          _buildHeader(),
                          if (_inDailyCup)
                            KafeDailyCupLiveHud(
                              controller: _cup,
                              combo: _combo,
                              comboRatio: _royal.comboRatio,
                              onExitCup: _exitDailyCupEarly,
                            )
                          else if (showEvents)
                            KafeRoyalLiveStrip(
                              controller: _royal,
                              level: _level,
                              score: _score,
                              combo: _combo,
                              playerNick: _platform.nickname,
                              onOpenLeaderboard: () {
                                _openLeaderboardDialog();
                              },
                              onOpenDailyCup: _openDailyCupDialog,
                              dailyCupSummary: _cup.liveStripSummary(
                                _platform.nickname,
                                _level,
                              ),
                              dailyCupUnlocked:
                                  _level >= KafeDailyCupController.kUnlockLevel,
                            ),
                          if (showRecipe)
                            _buildEvolutionStrip(activeFam)
                          else
                            Semantics(
                              label: _statusMessage,
                              child: const SizedBox(height: 4),
                            ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: tray,
                          ),
                          _buildBottomBar(),
                        ],
                      ),
                      if (!_inDailyCup && _levelCleared)
                        _buildVictoryOverlay()
                      else if (!_inDailyCup && _royal.isServiceLocked)
                        KafeServiceLockOverlay(
                          winStreak: _royal.winStreak,
                          gems: _gems,
                          reason: _royal.serviceLockReason,
                          onRescueWithGems: _rescueLockedServiceWithGems,
                          onRestartLevel: _restartLockedServiceLevel,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
  Widget _buildHeader() {
    final int mult = KafeRoyalController.levelScoreMultiplier(_level);
    final List<Color> svColors = _inDailyCup
        ? const <Color>[Color(0xFF2563EB), Color(0xFF1E3A8A)]
        : (mult == 3
            ? const <Color>[Color(0xFFA855F7), Color(0xFF7E22CE)]
            : (mult == 2
                ? const <Color>[Color(0xFFEF4444), Color(0xFFB91C1C)]
                : const <Color>[Color(0xFFF59E0B), Color(0xFFD97706)]));

    final String badgeText = _inDailyCup
        ? 'KUPA ${_cup.currentStage}/3'
        : (mult > 1 ? 'SV $_level \u2022 ${mult}X' : 'SV $_level');
    final int shownScore = _inDailyCup ? _cup.runBaseScore : _score;

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF4E2D16), Color(0xFF3A1F0D)],
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: svColors,
              ),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              badgeText,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 11.2,
              ),
            ),
          ),
          const SizedBox(width: 5),
          // Ust bar skor kesilmesini onleyen tam genislik sol hizali kapsul
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.centerRight,
                children: <Widget>[
                  Container(
                    padding: EdgeInsets.fromLTRB(
                      8,
                      4,
                      _combo >= 2 ? 26 : 10,
                      4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF261307),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: _inDailyCup
                            ? const Color(0xFFFBBF24)
                            : const Color(0xFF6B4226),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: Color(0xFFFBBF24),
                        ),
                        const SizedBox(width: 3),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '$shownScore',
                              maxLines: 1,
                              style: const TextStyle(
                                color: Color(0xFFFFFBEB),
                                fontWeight: FontWeight.w900,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_combo >= 2)
                    Positioned(
                      right: -4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: <Color>[
                              Color(0xFFFB7185),
                              Color(0xFFE11D48),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                            color: const Color(0xFFFFE4E6),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          'x$_combo',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 10.5,
                            height: 1.0,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[Color(0xFF075985), Color(0xFF0C4A6E)],
              ),
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: const Color(0xFF0284C7)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const KafeDiamondIcon(size: 13),
                const SizedBox(width: 3),
                Text(
                  '$_gems',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          _headerIconBtn(
            icon: Icons.emoji_events_rounded,
            bg: const Color(0xFFC25E14),
            tooltip: 'Podyum Liderlik Panosu',
            onTap: _openLeaderboardDialog,
          ),
          const SizedBox(width: 3),
          _headerIconBtn(
            icon: Icons.person_rounded,
            bg: const Color(0xFF7C3AED),
            tooltip: '\u0130lerlemeni Kaydet',
            onTap: _openProfileDialog,
          ),
          const SizedBox(width: 3),
          _headerIconBtn(
            icon: Icons.settings_rounded,
            bg: const Color(0xFF0284C7),
            tooltip: 'Ayarlar & Seviye Haritas\u0131',
            onTap: _openRoyalSettingsDialog,
          ),
        ],
      ),
    );
  }

  Widget _headerIconBtn({
    required IconData icon,
    required Color bg,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: bg,
        shape: const CircleBorder(),
        elevation: 1.5,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 27,
            height: 27,
            child: Icon(icon, size: 15.5, color: Colors.white),
          ),
        ),
      ),
    );
  }
  Widget _buildEvolutionStrip(ItemFamily? fam) {
    final ItemFamily active = fam ?? kFamilies.first;
    return Container(
      margin: const EdgeInsets.fromLTRB(9, 7, 9, 2),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF9EFE0),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFD6B58D), width: 1.2),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _chainChip(active, 1, active.stageNames[0], false),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 3),
                    child: Text('\u2192', style: TextStyle(color: Color(0xFF9A7B5A), fontWeight: FontWeight.w800, fontSize: 12)),
                  ),
                  _chainChip(active, 2, active.stageNames[1], false),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 3),
                    child: Text('\u2192', style: TextStyle(color: Color(0xFF9A7B5A), fontWeight: FontWeight.w800, fontSize: 12)),
                  ),
                  _chainChip(active, 3, active.stageNames[2], true),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
            decoration: BoxDecoration(color: const Color(0xFF472914), borderRadius: BorderRadius.circular(99)),
            child: Text(
              'Ta\u015f: $_remainingTiles',
              semanticsLabel: _statusMessage, style: const TextStyle(color: Color(0xFFFFFBEB), fontWeight: FontWeight.w800, fontSize: 10.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chainChip(ItemFamily fam, int stage, String label, bool isFinal) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: isFinal ? const Color(0xFFF6E2C3) : const Color(0xFFFFFDF9),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: isFinal ? const Color(0xFFC28748) : const Color(0xFFE3CEB2),
          width: isFinal ? 1.4 : 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(width: 15, height: 15, child: CustomPaint(painter: CafeIconPainter(familyId: fam.id, stage: stage))),
          const SizedBox(width: 4),
          Text(
            isFinal ? '$label \u2605' : label,
            style: TextStyle(
              fontSize: 10.8,
              fontWeight: isFinal ? FontWeight.w900 : FontWeight.w700,
              color: const Color(0xFF3E2210),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBoardTray({
    required double cellSize,
    required double gap,
    required double boardPad,
    required double gridW,
    required double gridH,
  }) {
    final double step = cellSize + gap;
    final List<_TileRenderItem> boardItems = <_TileRenderItem>[];
    for (int idx = 0; idx < kTotalCells; idx++) {
      final BoardTile? t = _board[idx];
      if (t != null) {
        boardItems.add(_TileRenderItem(
          tile: t,
          left: (idx % kCols) * step,
          top: (idx ~/ kCols) * step,
          boardIdx: idx,
          isDragging: false,
        ));
      }
    }

    _TileRenderItem? draggingItem;
    if (_dragTile != null && _dragCurrentIdx != null) {
      draggingItem = _TileRenderItem(
        tile: _dragTile!,
        left: (_dragCurrentIdx! % kCols) * step + _dragSubOffset.dx,
        top: (_dragCurrentIdx! ~/ kCols) * step + _dragSubOffset.dy,
        boardIdx: null,
        isDragging: true,
      );
    }

    final bool showTutorialAssist = _level <= 3;
    final List<Offset> corridorPoints = <Offset>[];
    int? lockedTargetIdx;

    if (draggingItem != null && _dragCurrentIdx != null) {
      final int cur = _dragCurrentIdx!;
      final Offset dragCenter = Offset(
        draggingItem.left + cellSize / 2,
        draggingItem.top + cellSize / 2,
      );
      final Map<int, int> parents = _bfsEmptyCorridor(_board, cur);
      final Map<int, int> matches =
          _findReachableMatchesForTile(_board, cur, _dragTile!, parents);

      if (_hoverMergeTargetIdx != null &&
          _board[_hoverMergeTargetIdx!] != null) {
        lockedTargetIdx = _hoverMergeTargetIdx!;
      } else if (showTutorialAssist && matches.isNotEmpty) {
        int bestLen = 999999;
        double bestDist = 999999;
        for (final MapEntry<int, int> entry in matches.entries) {
          final List<int> p = _reconstructPath(parents, entry.value);
          final double d =
              (_cellCenter(entry.key, cellSize, gap) - dragCenter).distance;
          if (p.length < bestLen || (p.length == bestLen && d < bestDist)) {
            bestLen = p.length;
            bestDist = d;
            lockedTargetIdx = entry.key;
          }
        }
      }

      if (lockedTargetIdx != null) {
        if (_dragTrail.length >= 2 && _dragOriginIdx != null) {
          final List<int> cleanTrail = <int>[];
          for (final int tIdx in _dragTrail) {
            final int existingPos = cleanTrail.indexOf(tIdx);
            if (existingPos >= 0) {
              cleanTrail.removeRange(existingPos + 1, cleanTrail.length);
            } else {
              cleanTrail.add(tIdx);
            }
            if (tIdx == cur) break;
          }
          if (cleanTrail.isNotEmpty && cleanTrail.last == cur) {
            cleanTrail.removeLast();
          }
          for (final int tIdx in cleanTrail) {
            corridorPoints.add(_cellCenter(tIdx, cellSize, gap));
          }
        }
        corridorPoints.add(dragCenter);
        final int? approachIdx = matches[lockedTargetIdx];
        if (approachIdx != null) {
          final List<int> forward = _reconstructPath(parents, approachIdx);
          for (int i = 1; i < forward.length; i++) {
            corridorPoints.add(_cellCenter(forward[i], cellSize, gap));
          }
        }
        corridorPoints.add(_cellCenter(lockedTargetIdx, cellSize, gap));
      }
    } else if (showTutorialAssist &&
        _selectedIndex != null &&
        _board[_selectedIndex!] != null) {
      final int sel = _selectedIndex!;
      final Map<int, int> parents = _bfsEmptyCorridor(_board, sel);
      final Map<int, int> matches =
          _findReachableMatchesForTile(_board, sel, _board[sel]!, parents);
      if (matches.isNotEmpty) {
        int bestLen = 999999;
        for (final MapEntry<int, int> entry in matches.entries) {
          final List<int> p = _reconstructPath(parents, entry.value);
          if (p.length < bestLen) {
            bestLen = p.length;
            lockedTargetIdx = entry.key;
          }
        }
        if (lockedTargetIdx != null) {
          final List<int> pathCells =
              _reconstructPath(parents, matches[lockedTargetIdx]!);
          for (final int cIdx in pathCells) {
            corridorPoints.add(_cellCenter(cIdx, cellSize, gap));
          }
          corridorPoints.add(_cellCenter(lockedTargetIdx, cellSize, gap));
        }
      }
    } else if (_hintGuide != null) {
      lockedTargetIdx = _hintGuide!.isMerge ? _hintGuide!.toIdx : null;
      final List<int> seq = <int>[
        _hintGuide!.fromIdx,
        ..._hintGuide!.corridor,
        _hintGuide!.toIdx,
      ];
      int? lastIdx;
      for (final int cIdx in seq) {
        if (cIdx != lastIdx) {
          corridorPoints.add(_cellCenter(cIdx, cellSize, gap));
          lastIdx = cIdx;
        }
      }
    }

    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF8B572A), Color(0xFF6B3F1B)],
        ),
        borderRadius: BorderRadius.circular(21),
        boxShadow: <BoxShadow>[
          BoxShadow(color: const Color(0xFF3E220E).withAlpha(90), blurRadius: 12, offset: const Offset(0, 5)),
        ],
      ),
      child: Container(
        padding: EdgeInsets.all(boardPad),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[Color(0xFFC48C55), Color(0xFFAF7842)],
          ),
          borderRadius: BorderRadius.circular(18.5),
          border: Border.all(color: const Color(0xFFD9A673), width: 1.4),
        ),
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (e) => _onBoardPointerDown(e, cellSize, gap),
          onPointerMove: (e) => _onBoardPointerMove(e, cellSize, gap),
          onPointerUp: _onBoardPointerUp,
          onPointerCancel: _onBoardPointerCancel,
          child: SizedBox(
            width: gridW,
            height: gridH,
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                for (int idx = 0; idx < kTotalCells; idx++)
                  Positioned(
                    key: ValueKey<String>('slot_$idx'),
                    left: (idx % kCols) * step,
                    top: (idx ~/ kCols) * step,
                    width: cellSize,
                    height: cellSize,
                    child: _buildSlotBackground(idx, cellSize),
                  ),
                for (final _TileRenderItem item in boardItems)
                  Positioned(
                    key: ValueKey<String>('tile_${item.tile.id}'),
                    left: item.left,
                    top: item.top,
                    width: cellSize,
                    height: cellSize,
                    child: _buildUnifiedTileWidget(item, cellSize),
                  ),
                if (corridorPoints.length >= 2)
                  Positioned(
                    left: 0,
                    top: 0,
                    width: gridW,
                    height: gridH,
                    child: CorridorLightOverlay(
                      points: corridorPoints,
                      cellSize: cellSize,
                      gridW: gridW,
                      gridH: gridH,
                    ),
                  ),
                if (lockedTargetIdx != null && _board[lockedTargetIdx] != null)
                  Positioned(
                    left: (lockedTargetIdx % kCols) * step,
                    top: (lockedTargetIdx ~/ kCols) * step,
                    width: cellSize,
                    height: cellSize,
                    child: TargetLockOverlay(size: cellSize),
                  ),
                if (draggingItem != null)
                  Positioned(
                    key: ValueKey<String>('drag_${draggingItem.tile.id}'),
                    left: draggingItem.left,
                    top: draggingItem.top,
                    width: cellSize,
                    height: cellSize,
                    child: _buildUnifiedTileWidget(draggingItem, cellSize),
                  ),
                for (final CollisionSpark sp in _collisionSparks)
                  _buildCollisionSparkOverlay(sp, cellSize, step),
                for (final PopEffect fx in _popEffects)
                  _buildPopBurstOverlay(fx, cellSize, step),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUnifiedTileWidget(_TileRenderItem item, double cellSize) {
    if (item.isDragging) {
      final double effectiveTilt = _dragTiltRad.abs() > 0.025 ? _dragTiltRad : -0.085;
      final Widget lifted = Transform.rotate(
        angle: effectiveTilt,
        child: Transform.scale(
          scale: 1.07,
          child: DragMotionArcs(
            size: cellSize,
            child: _buildTileCard(
              item.tile,
              cellSize,
              isLifted: true,
              highlightMerge: _hoverMergeTargetIdx != null,
            ),
          ),
        ),
      );

      if (_dragBumpStamp == 0) return lifted;

      return TweenAnimationBuilder<double>(
        key: ValueKey<int>(_dragBumpStamp),
        tween: Tween<double>(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        builder: (context, t, child) {
          final double wave = sin(t * pi) * (1.0 - t * 0.5);
          final double sx = _dragBumpAxisX != 0 ? (1.0 - 0.11 * wave) : (1.0 + 0.06 * wave);
          final double sy = _dragBumpAxisY != 0 ? (1.0 - 0.11 * wave) : (1.0 + 0.06 * wave);
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.diagonal3Values(sx, sy, 1.0),
            child: child,
          );
        },
        child: lifted,
      );
    }

    final int idx = item.boardIdx!;
    final bool isSelected = _selectedIndex == idx || _pendingIdx == idx;
    final bool isAimedTarget = _hoverMergeTargetIdx == idx;
    final bool isReachableMatch = (_level <= 3) && _reachableMatchApproach.containsKey(idx);
    final bool isHintEnd = _hintGuide != null && (_hintGuide!.fromIdx == idx || _hintGuide!.toIdx == idx);
    final bool isBlockedFlash = _blockedFlashIdx == idx;
    final TileBump? bump = _tileBumps[idx];

    Widget card = _buildTileCard(
      item.tile,
      cellSize,
      isSelected: isSelected,
      highlightMerge: isAimedTarget || isReachableMatch || isHintEnd,
      highlightBlocked: isBlockedFlash || bump != null,
    );

    if (_justMergedTileId == item.tile.id) {
      card = TweenAnimationBuilder<double>(
        key: ValueKey<String>('merge_${item.tile.id}'),
        tween: Tween<double>(begin: 0.72, end: 1.0),
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutBack,
        builder: (context, sc, child) => Transform.scale(scale: sc, child: child),
        child: card,
      );
    }

    if (bump == null) return card;

    return TweenAnimationBuilder<double>(
      key: ValueKey<int>(bump.id),
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      builder: (context, t, child) {
        final double damp = 1.0 - t;
        final double push = sin(t * pi * 2.0) * damp * 3.6;
        return Transform.translate(offset: Offset(bump.dx * push, bump.dy * push), child: child);
      },
      child: card,
    );
  }

  Widget _buildSlotBackground(int idx, double cellSize) {
    final bool inTrail = _dragTile != null && _dragTrail.contains(idx);
    final bool isHintCorridor = _hintGuide != null && _hintGuide!.corridor.contains(idx);
    final bool isReachableSlot = (_level <= 3) && (_dragTile != null || _selectedIndex != null) && _reachableEmpty.contains(idx);

    List<Color> slotGrad = const <Color>[Color(0xFF915D30), Color(0xFFA36D3E)];
    Color rimColor = const Color(0xFF7B4C23);

    if (inTrail) {
      slotGrad = const <Color>[Color(0xFFB57D43), Color(0xFFC89155)];
      rimColor = const Color(0xFFD99B4E);
    } else if (isHintCorridor) {
      slotGrad = const <Color>[Color(0xFF9F713D), Color(0xFFB3834C)];
      rimColor = const Color(0xFFD4A056);
    } else if (isReachableSlot) {
      slotGrad = const <Color>[Color(0xFF986436), Color(0xFFAA7444)];
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.5),
        color: const Color(0xFFCFA06D),
        border: Border.all(color: rimColor, width: 1.2),
      ),
      padding: const EdgeInsets.only(top: 2.2, left: 1.5, right: 1.5, bottom: 1.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.5),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: slotGrad,
          ),
        ),
      ),
    );
  }
  Widget _buildCollisionSparkOverlay(
    CollisionSpark sp,
    double cellSize,
    double step,
  ) {
    final double cx = sp.normX * step - (step - cellSize) * 0.5;
    final double cy = sp.normY * step - (step - cellSize) * 0.5;

    return Positioned(
      key: ValueKey<String>('spark_${sp.id}'),
      left: cx - cellSize * 0.65,
      top: cy - cellSize * 0.65,
      width: cellSize * 1.3,
      height: cellSize * 1.3,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          builder: (context, t, _) {
            final int alpha = ((1.0 - t) * 235).round().clamp(0, 255);
            final double ring = cellSize * (0.16 + t * 0.48);
            final double spread = cellSize * (0.08 + t * 0.40);
            final double perpX = -sp.dirY;
            final double perpY = sp.dirX;

            return Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: ring,
                  height: ring,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFEF4444).withAlpha(alpha),
                      width: (2.6 * (1.0 - t)).clamp(1.0, 2.6),
                    ),
                  ),
                ),
                for (final double side in [-1.0, -0.45, 0.45, 1.0])
                  Transform.translate(
                    offset: Offset(
                      perpX * side * spread - sp.dirX * t * 5.0,
                      perpY * side * spread - sp.dirY * t * 5.0,
                    ),
                    child: Container(
                      width: 5.0 * (1.0 - t * 0.4),
                      height: 5.0 * (1.0 - t * 0.4),
                      decoration: BoxDecoration(
                        color: (side.abs() > 0.6
                                ? const Color(0xFFF59E0B)
                                : const Color(0xFFEF4444))
                            .withAlpha(alpha),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTileCard(
    BoardTile tile,
    double size, {
    bool isLifted = false,
    bool isSelected = false,
    bool highlightMerge = false,
    bool highlightBlocked = false,
  }) {
    final ItemFamily fam = kFamilies[tile.familyId % kFamilies.length];
    final bool isFinalStage = tile.stage == 3;
    final bool isFrozen = !isLifted && _royal.isTileFrozen(tile.id);
    final int? urgentSec = isFrozen ? null : _royal.urgentSecondsLeft(tile.id);

    Color outerBorder = const Color(0xFF7A4E28);
    Color innerBorder =
        isFinalStage ? const Color(0xFFD69E4E) : const Color(0xFFD6BE9C);

    if (highlightBlocked) {
      outerBorder = const Color(0xFFDC2626);
      innerBorder = const Color(0xFFFCA5A5);
    } else if (isFrozen) {
      outerBorder = const Color(0xFF0284C7);
      innerBorder = const Color(0xFF7DD3FC);
    } else if (highlightMerge) {
      outerBorder = const Color(0xFF16A34A);
      innerBorder = const Color(0xFF86EFAC);
    } else if (urgentSec != null) {
      outerBorder = urgentSec <= 5
          ? const Color(0xFFDC2626)
          : const Color(0xFFEA580C);
      innerBorder = const Color(0xFFFDBA74);
    } else if (isSelected) {
      outerBorder = const Color(0xFFD97706);
      innerBorder = const Color(0xFFFCD34D);
    }

    final List<Color> cardFill = highlightBlocked
        ? const <Color>[Color(0xFFFEE2E2), Color(0xFFFECACA)]
        : (isFrozen
            ? const <Color>[Color(0xFFF0F9FF), Color(0xFFD8F0FC)]
            : const <Color>[Color(0xFFFFFCF5), Color(0xFFF5E9D4)]);

    return RepaintBoundary(
      child: Container(
      margin: const EdgeInsets.all(1.4),
      decoration: BoxDecoration(
        color: isFrozen ? const Color(0xFFBAE6FD) : const Color(0xFFE7D3B3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: outerBorder, width: isLifted ? 2.1 : 1.7),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: isLifted
                ? const Color(0xFF2B1607).withAlpha(135)
                : const Color(0xFF432510).withAlpha(80),
            blurRadius: isLifted ? 12 : 3.5,
            offset: Offset(0, isLifted ? 6 : 2.2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(2.2),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: cardFill,
          ),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: innerBorder, width: 1.1),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            SizedBox(
              width: size * 0.72,
              height: size * 0.72,
              child: CustomPaint(
                painter: CafeIconPainter(familyId: fam.id, stage: tile.stage),
              ),
            ),
            if (isFinalStage)
              const Positioned(
                top: 2,
                right: 3,
                child: Text(
                  '\u2605',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFD97706),
                    height: 1.0,
                  ),
                ),
              ),
            if (isFrozen) const KafeIceGlazeOverlay(),
            if (urgentSec != null)
              Positioned(
                bottom: 1.5,
                right: 2,
                child: KafeUrgentBadge(seconds: urgentSec),
              ),
          ],
        ),
      ),
    ),
    );
  }
  Widget _buildPopBurstOverlay(PopEffect fx, double cellSize, double step) {
    final int col = fx.cellIndex % kCols;
    final int row = fx.cellIndex ~/ kCols;
    final double cx = col * step + cellSize / 2;
    final double cy = row * step + cellSize / 2;
    final double boxSpan = fx.isBigPop ? cellSize * 4.8 : cellSize * 2.3;

    Offset secOffset = Offset.zero;
    if (fx.fromCellIndex != null) {
      final int fCol = fx.fromCellIndex! % kCols;
      final int fRow = fx.fromCellIndex! ~/ kCols;
      secOffset = Offset((fCol - col) * step, (fRow - row) * step);
    }

    return Positioned(
      key: ValueKey<String>('pop_${fx.id}'),
      left: cx - boxSpan / 2,
      top: cy - boxSpan / 2,
      width: boxSpan,
      height: boxSpan,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: 1.0),
          duration: Duration(milliseconds: fx.isBigPop ? 1080 : 440),
          curve: Curves.easeOutCubic,
          builder: (context, t, _) {
            final double labelFade = t < 0.72 ? 1.0 : ((1.0 - t) / 0.28).clamp(0.0, 1.0);
            final int labelAlpha = (labelFade * 250).round().clamp(0, 255);

            return Stack(
              alignment: Alignment.center,
              children: <Widget>[
                SizedBox(
                  width: boxSpan,
                  height: boxSpan,
                  child: RepaintBoundary(child: CustomPaint(
                    painter: DustSmokePopPainter(
                      progress: t,
                      cellSize: cellSize,
                      accentColor: fx.color,
                      isBigSmoke: fx.isBigPop,
                      seed: fx.id,
                      secondaryOffset: secOffset,
                      comboScale: fx.comboScale,
                    ),
                  )),
                ),
                Transform.translate(
                  offset: Offset(
                    secOffset.dx * 0.18,
                    secOffset.dy * 0.15 - (fx.isBigPop ? cellSize * 1.15 : cellSize * 0.55) - (cellSize * 0.28 * t),
                  ),
                  child: Opacity(
                    opacity: (labelAlpha / 255.0).clamp(0.0, 1.0),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: fx.isBigPop ? 14 : 10, vertical: fx.isBigPop ? 5.5 : 3.5),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: <Color>[Color(0xFF563218), Color(0xFF3A1F0D)],
                            ),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(color: const Color(0xFFC88D4B), width: 1.4),
                            boxShadow: <BoxShadow>[
                              BoxShadow(color: Colors.black.withAlpha(90), blurRadius: 8, offset: const Offset(0, 3)),
                            ],
                          ),
                          child: Text(
                            fx.label,
                            style: TextStyle(
                              color: const Color(0xFFFFFBEB),
                              fontWeight: FontWeight.w900,
                              fontSize: fx.isBigPop ? 14.5 : 11.2,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                        if (fx.isBigPop)
                          const Positioned(top: -5, right: -3, child: KafeSparkleStar(size: 14)),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(9, 4, 9, 8),
        child: Row(
          children: <Widget>[
            Expanded(
              child: _actionButton(
                label: '\u0130pucu',
                sub: _inDailyCup ? '+4sn S\u00fcre' : 'Yol G\u00f6ster',
                colors: const <Color>[Color(0xFF0EA5E9), Color(0xFF0284C7)],
                onTap: _showHint,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _actionButton(
                label: 'Geri Al',
                sub: _inDailyCup ? 'Kilitli \u{1F512}' : '\u00dccretsiz',
                colors: _inDailyCup
                    ? const <Color>[Color(0xFF334155), Color(0xFF1E293B)]
                    : const <Color>[Color(0xFF4B4845), Color(0xFF353230)],
                onTap: _undoLastMove,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _actionButton(
                label: 'Kar\u0131\u015ft\u0131r',
                sub: _inDailyCup ? '3 (+3H)' : '3',
                showGem: true,
                colors: const <Color>[Color(0xFF8B5CF6), Color(0xFF7C3AED)],
                onTap: _shuffleBoard,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _actionButton(
                label: 'M\u0131knat\u0131s',
                sub: _inDailyCup ? 'Kilitli \u{1F512}' : '5',
                showGem: !_inDailyCup,
                colors: _inDailyCup
                    ? const <Color>[Color(0xFF334155), Color(0xFF1E293B)]
                    : const <Color>[Color(0xFFF59E0B), Color(0xFFEA580C)],
                onTap: _useMagnet,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _actionButton({
    required String label,
    required String sub,
    required List<Color> colors,
    required VoidCallback onTap,
    bool showGem = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors),
        borderRadius: BorderRadius.circular(13),
        boxShadow: <BoxShadow>[
          BoxShadow(color: colors.last.withAlpha(95), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                label,
                maxLines: 1,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12, height: 1.1),
              ),
              const SizedBox(height: 1.5),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    sub,
                    style: const TextStyle(color: Color(0xFFF8FAFC), fontWeight: FontWeight.w800, fontSize: 10.2, height: 1.1),
                  ),
                  if (showGem) ...<Widget>[const SizedBox(width: 3), const KafeDiamondIcon(size: 11)],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildVictoryOverlay() {
    final int rank = _platform.lastKnownRank;
    final int nextLvl = _level + 1;
    final bool unlocksNew = nextLvl >= 2 && nextLvl <= 7;
    final String nextMenuName = unlocksNew
        ? kFamilies[_unlockedFamilyCountForLevel(nextLvl) - 1].name
        : '';

    return Positioned.fill(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
        builder: (context, fade, child) => Opacity(opacity: fade, child: child),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(145),
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 286,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFFBF6EE),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFD97706), width: 3),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🎉', style: TextStyle(fontSize: 40)),
                const SizedBox(height: 4),
                Text(
                  'Seviye $_level Tertemiz!',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF4A2E1B),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Skor: $_score  •  +5 💎 Kazanıldı',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF78350F),
                  ),
                ),
                if (unlocksNew) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: const Color(0xFF16A34A)),
                    ),
                    child: Text(
                      '🆕 Yeni Menü Açıldı: $nextMenuName',
                      style: const TextStyle(
                        fontSize: 11.2,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF14532D),
                      ),
                    ),
                  ),
                ],
                if (rank > 0) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: const Color(0xFFD97706)),
                    ),
                    child: Text(
                      '🏆 Canlı Sıralama: #$rank (${_platform.nickname})',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF78350F),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF16A34A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      GorpSfx.play('pickup');
                      _level++;
                      if (_level > _bestLevel) _bestLevel = _level;
                      _generateLevel(_level, persistNow: true);
                    },
                    child: Text(
                      'Seviye ${_level + 1} Başlat ➔',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                TextButton.icon(
                  onPressed: _openLeaderboardDialog,
                  icon: const Icon(
                    Icons.emoji_events_rounded,
                    size: 17,
                    color: Color(0xFFB45309),
                  ),
                  label: const Text(
                    'Liderlik Tablosunu Gör',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF78350F),
                    ),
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

class _ProfileCloudModal extends StatefulWidget {
  final GorpKafePlatform platform;
  final int bestLevel;
  final int bestScore;
  final int currentLevel;
  final int unlockedFamilies;
  final int totalFamilies;
  final VoidCallback onSavedIdentity;
  final VoidCallback onResetLevel;
  final void Function(JsonMap snap) onRestoreSnapshot;

  const _ProfileCloudModal({
    required this.platform,
    required this.bestLevel,
    required this.bestScore,
    required this.currentLevel,
    required this.unlockedFamilies,
    required this.totalFamilies,
    required this.onSavedIdentity,
    required this.onResetLevel,
    required this.onRestoreSnapshot,
  });

  @override
  State<_ProfileCloudModal> createState() => _ProfileCloudModalState();
}

class _ProfileCloudModalState extends State<_ProfileCloudModal> {
  int _tab = 0;
  bool _busy = false;
  String _feedback = '';

  late final TextEditingController _nickCtrl;
  late final TextEditingController _pinCtrl;
  late final TextEditingController _codeCtrl;

  @override
  void initState() {
    super.initState();
    _nickCtrl = TextEditingController(text: widget.platform.nickname);
    _pinCtrl = TextEditingController();
    _codeCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _nickCtrl.dispose();
    _pinCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _executeRestore(Future<CloudRestoreResult> Function() fn) async {
    setState(() {
      _busy = true;
      _feedback = '';
    });
    final CloudRestoreResult res = await fn();
    if (!mounted) return;
    if (res.ok) {
      widget.platform.adoptRestoredIdentity(
        newUuid: res.playerUuid,
        newCode: res.recoveryCode,
        newNick: res.nickname.isNotEmpty ? res.nickname : _nickCtrl.text.trim(),
      );
      if (res.snapshot != null) widget.onRestoreSnapshot(res.snapshot!);
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _busy = false;
      _feedback = res.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final String activeCode = widget.platform.recoveryCode.isEmpty
        ? 'Eşitleniyor...'
        : widget.platform.recoveryCode;

    return Dialog(
      backgroundColor: const Color(0xFFFBF6EE),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFD97706), width: 2.5),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 345),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.person_rounded, color: Color(0xFF78350F)),
                  const SizedBox(width: 7),
                  const Expanded(
                    child: Text(
                      'Profil & Cihaz Eşitleme',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF4A2E1B),
                      ),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(child: _modeChip('Profilim', 0)),
                  const SizedBox(width: 5),
                  Expanded(child: _modeChip('PRZ Kod', 1)),
                  const SizedBox(width: 5),
                  Expanded(child: _modeChip('Ad + PIN', 2)),
                ],
              ),
              const SizedBox(height: 10),
              if (_tab == 0) ...[
                TextField(
                  controller: _nickCtrl,
                  maxLength: 24,
                  decoration: InputDecoration(
                    counterText: '',
                    filled: true,
                    fillColor: Colors.white,
                    labelText: 'Takma Ad',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _pinCtrl,
                  maxLength: 4,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    counterText: '',
                    filled: true,
                    fillColor: Colors.white,
                    labelText: widget.platform.pinHash.isEmpty
                        ? '4 Haneli Koruma PIN Belirle (İsteğe Bağlı)'
                        : '4 Haneli PIN Güncelle (Kayıtlı PIN Aktif)',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
              ] else if (_tab == 1) ...[
                const Text(
                  'Diğer cihazındaki PRZ kurtarma kodunu girerek kaldığın seviyeyi, tahtayı ve elmasları bu cihaza aktarabilirsin:',
                  style: TextStyle(
                    fontSize: 11.2,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF5C3A21),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _codeCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    labelText: 'Bulut Kurtarma Kodu',
                    hintText: 'PRZ-E17A-F771',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
              ] else ...[
                const Text(
                  'Diğer cihazda kaydettiğin Takma Ad ve belirlediğin 4 haneli PIN ile hesabını bu cihaza çağırabilirsin:',
                  style: TextStyle(
                    fontSize: 11.2,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF5C3A21),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _nickCtrl,
                  maxLength: 24,
                  decoration: InputDecoration(
                    counterText: '',
                    filled: true,
                    fillColor: Colors.white,
                    labelText: 'Kayıtlı Takma Ad',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _pinCtrl,
                  maxLength: 4,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    counterText: '',
                    filled: true,
                    fillColor: Colors.white,
                    labelText: '4 Haneli PIN (Varsa)',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 9),
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E6D3),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFD5B893)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SV ${widget.bestLevel} • ★ ${widget.bestScore} • Açık Menü: ${widget.unlockedFamilies}/${widget.totalFamilies}',
                      style: const TextStyle(
                        fontSize: 11.2,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF4A2E1B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Bulut Kodu: $activeCode',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0C4A6E),
                            ),
                          ),
                        ),
                        if (widget.platform.recoveryCode.isNotEmpty)
                          InkWell(
                            onTap: () {
                              Clipboard.setData(
                                ClipboardData(
                                  text: widget.platform.recoveryCode,
                                ),
                              );
                              setState(() {
                                _feedback = 'Kurtarma kodu panoya kopyalandı.';
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0284C7),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Kopyala',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_feedback.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  _feedback,
                  style: TextStyle(
                    fontSize: 11.2,
                    fontWeight: FontWeight.w700,
                    color: _feedback.contains('kopyalandı')
                        ? const Color(0xFF15803D)
                        : const Color(0xFFDC2626),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16A34A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
                onPressed: _busy
                    ? null
                    : () {
                        if (_tab == 0) {
                          final String n = _nickCtrl.text.trim();
                          final String p = _pinCtrl.text.trim();
                          if (p.isNotEmpty &&
                              !RegExp(r'^\d{4}$').hasMatch(p)) {
                            setState(() {
                              _feedback =
                                  'PIN alanı boş bırakılmalı veya 4 rakam olmalı.';
                            });
                            return;
                          }
                          if (n.isNotEmpty) {
                            widget.platform.updateNicknameLocal(n);
                          }
                          if (p.length == 4) {
                            widget.platform.setPin4Digit(p);
                          }
                          widget.onSavedIdentity();
                          Navigator.of(context).pop();
                        } else if (_tab == 1) {
                          _executeRestore(
                            () => widget.platform.recoverByCode(_codeCtrl.text),
                          );
                        } else {
                          _executeRestore(
                            () => widget.platform.findAccountByNickPin(
                              nickInput: _nickCtrl.text,
                              pin4: _pinCtrl.text,
                            ),
                          );
                        }
                      },
                child: Text(
                  _busy
                      ? 'İşleniyor...'
                      : (_tab == 0
                          ? 'Kaydet ve Eşitle'
                          : 'Hesabı Bu Cihaza Getir'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
              ),
              if (_tab == 0)
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onResetLevel();
                  },
                  child: Text(
                    'SV ${widget.currentLevel} Tahtasını Yeni Menüyle Diz',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF78350F),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _modeChip(String label, int idx) {
    final bool active = _tab == idx;
    return GestureDetector(
      onTap: () => setState(() {
        _tab = idx;
        _feedback = '';
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6.5),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFD97706) : const Color(0xFFF3E6D3),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: active ? const Color(0xFFB45309) : const Color(0xFFD5B893),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.2,
            fontWeight: FontWeight.w800,
            color: active ? Colors.white : const Color(0xFF5C3A21),
          ),
        ),
      ),
    );
  }
}

class _LeaderboardModal extends StatefulWidget {
  final GorpKafePlatform platform;
  final int currentScore;
  final int currentLevel;

  const _LeaderboardModal({
    required this.platform,
    required this.currentScore,
    required this.currentLevel,
  });

  @override
  State<_LeaderboardModal> createState() => _LeaderboardModalState();
}

class _LeaderboardModalState extends State<_LeaderboardModal> {
  String _mode = 'alltime';
  bool _loading = true;
  List<LeaderboardRow> _rows = <LeaderboardRow>[];

  @override
  void initState() {
    super.initState();
    _loadRows();
  }

  Future<void> _loadRows() async {
    setState(() => _loading = true);
    final List<LeaderboardRow> list = await widget.platform.fetchLeaderboard(_mode);
    if (!mounted) return;
    setState(() {
      _rows = list;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final LeaderboardRow? first = _rows.isNotEmpty ? _rows[0] : null;
    final LeaderboardRow? second = _rows.length > 1 ? _rows[1] : null;
    final LeaderboardRow? third = _rows.length > 2 ? _rows[2] : null;
    final List<LeaderboardRow> rest = _rows.length > 3 ? _rows.sublist(3) : <LeaderboardRow>[];

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 348, maxHeight: 540),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0xFF0369A1), Color(0xFF334155), Color(0xFF1E293B)],
            ),
            borderRadius: BorderRadius.circular(23),
            border: Border.all(color: const Color(0xFFF59E0B), width: 3),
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
                      Text('Liderlik Panosu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFFFEF08A))),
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
                          border: Border.all(color: const Color(0xFFFDE68A), width: 1.8),
                        ),
                        child: const Icon(Icons.close_rounded, size: 17, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(child: _tabBtn('T\u00fcm Zamanlar', 'alltime', badge: KafeRoyalController.weeklyCountdownLabel())),
                  const SizedBox(width: 6),
                  Expanded(child: _tabBtn('Bug\u00fcn', 'daily')),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 3.5),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E7490),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: const Color(0xFF67E8F9)),
                ),
                child: Text(
                  _mode == 'daily' ? 'G\u00fcn\u00fcn Yar\u0131\u015f\u0131' : 'Haftal\u0131k & Genel Podyum',
                  style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(height: 8),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: CircularProgressIndicator(color: Color(0xFFFBBF24)),
                )
              else if (_rows.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'Hen\u00fcz kay\u0131tl\u0131 skor yok.\n\u0130lk birle\u015ftirmeleri yap\u0131p #1 podyumuna yerle\u015f!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFFEF3C7), fontSize: 12.5, fontWeight: FontWeight.w800),
                  ),
                )
              else ...<Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Expanded(
                      child: _podiumCard(row: second, rank: 2, height: 118, bg: const Color(0xFFBAE6FD), border: const Color(0xFF22C55E), chest: const Color(0xFF3B82F6)),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _podiumCard(row: first, rank: 1, height: 136, bg: const Color(0xFFFACC15), border: const Color(0xFFF59E0B), chest: const Color(0xFFD97706)),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _podiumCard(row: third, rank: 3, height: 112, bg: const Color(0xFFEA580C), border: const Color(0xFFFDBA74), chest: const Color(0xFF9333EA)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (rest.isNotEmpty)
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: rest.length,
                      separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 5),
                      itemBuilder: (BuildContext context, int i) {
                        final LeaderboardRow r = rest[i];
                        final bool isMe = (widget.platform.playerId > 0 && r.playerId == widget.platform.playerId) ||
                            r.nickname.toLowerCase() == widget.platform.nickname.toLowerCase();
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                          decoration: BoxDecoration(
                            color: isMe ? const Color(0xFFFEF08A) : const Color(0xFFF5EBDC),
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: isMe ? const Color(0xFFD97706) : const Color(0xFFD6C3A5),
                              width: isMe ? 1.8 : 1.0,
                            ),
                          ),
                          child: Row(
                            children: <Widget>[
                              SizedBox(
                                width: 26,
                                child: Text('${r.rank}', style: const TextStyle(color: Color(0xFF3E2210), fontWeight: FontWeight.w900, fontSize: 13)),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(r.nickname, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w900, fontSize: 12.2)),
                                    Text(r.stageLabel, style: const TextStyle(color: Color(0xFF78350F), fontWeight: FontWeight.w700, fontSize: 10)),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: <Widget>[
                                  const Text('Puan', style: TextStyle(color: Color(0xFF64748B), fontSize: 9, fontWeight: FontWeight.w800)),
                                  Text('${r.score}', style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w900, fontSize: 12.5)),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: const Color(0xFF38BDF8)),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '${widget.platform.nickname} \u2022 SV ${widget.currentLevel}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11.8),
                      ),
                    ),
                    Text('\u2605 ${widget.currentScore}', style: const TextStyle(color: Color(0xFFFDE047), fontWeight: FontWeight.w900, fontSize: 12.5)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _podiumCard({
    required LeaderboardRow? row,
    required int rank,
    required double height,
    required Color bg,
    required Color border,
    required Color chest,
  }) {
    final Color txtCol = rank != 3 ? const Color(0xFF1E293B) : Colors.white;
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: border, width: 2.2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(row?.nickname ?? '-', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: txtCol, fontWeight: FontWeight.w900, fontSize: 11.2)),
          KafeChestBoxIcon(size: rank == 1 ? 36 : 28, primary: chest, unlocked: true),
          Text(row != null ? 'Puan: ${row.score}' : '-', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: txtCol, fontWeight: FontWeight.w900, fontSize: 10)),
          KafeMedalBadge(rank: rank),
        ],
      ),
    );
  }

  Widget _tabBtn(String title, String key, {String? badge}) {
    final bool active = _mode == key;
    return GestureDetector(
      onTap: () {
        if (_mode != key) {
          setState(() => _mode = key);
          _loadRows();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFF59E0B) : const Color(0xFF475569),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: active ? const Color(0xFFFEF08A) : const Color(0xFF64748B)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(title, style: TextStyle(color: active ? const Color(0xFF1E293B) : Colors.white, fontSize: 11.5, fontWeight: FontWeight.w900)),
            if (badge != null) ...<Widget>[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(color: const Color(0xFF991B1B), borderRadius: BorderRadius.circular(99)),
                child: Text(badge, style: const TextStyle(color: Colors.white, fontSize: 8.8, fontWeight: FontWeight.w900)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}