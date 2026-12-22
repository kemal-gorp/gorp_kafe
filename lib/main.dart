import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'cafe_icons.dart';
import 'dust_smoke_fx.dart';
import 'gorp_platform.dart';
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

class _MergePopScreenState extends State<MergePopScreen> {
  static const int kCols = 4;
  static const int kRows = 7;
  static const int kTotalCells = kCols * kRows;

  final Random _rng = Random();
  final GorpKafePlatform _platform = GorpKafePlatform();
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

  @override
  void initState() {
    super.initState();
    _sessionStartedAt = DateTime.now();
    _bootWithPersistence();
  }

  @override
  void dispose() {
    _comboTimer?.cancel();
    _cloudDebounceTimer?.cancel();
    _victoryDelayTimer?.cancel();
    super.dispose();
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
      _level = (int.tryParse('${saved['currentLevel'] ?? 1}') ?? 1).clamp(1, 999);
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
    _cancelActiveDragRestore();
    _victoryDelayTimer?.cancel();
    _awaitingVictoryOverlay = false;
    _levelCleared = false;

    _level =
        (int.tryParse('${remote['currentLevel'] ?? remote['stage'] ?? 1}') ?? 1)
            .clamp(1, 999);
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
        _animateCorridorAction(_selectedIndex!, idx, isMerge: false);
      } else if (_selectedIndex != null) {
        setState(() {
          _selectedIndex = null;
          _reachableEmpty = {};
          _reachableMatchApproach = {};
        });
      }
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
    if (moved) _persistLocalSnapshot();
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
    final int fxId = _nextFxId++;
    _popEffects.add(PopEffect(
      id: fxId,
      cellIndex: cellIndex,
      fromCellIndex: fromCellIndex,
      color: color,
      label: label,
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
    final ItemFamily? activeFam = _activeFamilyId != null
        ? kFamilies[_activeFamilyId! % kFamilies.length]
        : null;

    return Scaffold(
      backgroundColor: const Color(0xFF1F1611),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, screen) {
            const double gap = 6.0;
            const double boardPad = 8.0;
            const double chromeH = 226.0;

            final double maxBoardH =
                (screen.maxHeight - chromeH).clamp(220.0, 660.0);
            final double maxBoardW =
                (screen.maxWidth - 28.0).clamp(200.0, 405.0);

            final double cellByW =
                (maxBoardW - boardPad * 2 - gap * (kCols - 1)) / kCols;
            final double cellByH =
                (maxBoardH - gap * (kRows - 1)) / kRows;
            final double cellSize = min(cellByW, cellByH).clamp(34.0, 76.0);

            final double gridW = cellSize * kCols + gap * (kCols - 1);
            final double gridH = cellSize * kRows + gap * (kRows - 1);
            final double boardW = gridW + boardPad * 2;
            final double frameW = max(boardW + 24.0, 314.0);

            return Center(
              child: Container(
                width: frameW,
                margin: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFBF6EE), Color(0xFFEFDFC8)],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border:
                      Border.all(color: const Color(0xFFD6B994), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(120),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildHeader(),
                        _buildEvolutionStrip(activeFam),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: _buildBoardTray(
                            cellSize: cellSize,
                            gap: gap,
                            boardPad: boardPad,
                            gridW: gridW,
                            gridH: gridH,
                          ),
                        ),
                        _buildBottomBar(),
                      ],
                    ),
                    if (_levelCleared) _buildVictoryOverlay(),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 41,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: const BoxDecoration(
        color: Color(0xFF4A2E1B),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFD97706),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              'SV $_level',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 11.8,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF2E1B0F),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              '★ $_score',
              style: const TextStyle(
                color: Color(0xFFFDE68A),
                fontWeight: FontWeight.w700,
                fontSize: 11.8,
              ),
            ),
          ),
          if (_combo > 1) ...[
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFE11D48),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                'x$_combo',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 10.8,
                ),
              ),
            ),
          ],
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF0C4A6E),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              '💎 $_gems',
              style: const TextStyle(
                color: Color(0xFF7DD3FC),
                fontWeight: FontWeight.w800,
                fontSize: 11.8,
              ),
            ),
          ),
          const SizedBox(width: 4),
          _headerIconBtn(
            icon: Icons.emoji_events_rounded,
            bg: const Color(0xFFB45309),
            tooltip: 'Liderlik Tablosu',
            onTap: _openLeaderboardDialog,
          ),
          const SizedBox(width: 4),
          _headerIconBtn(
            icon: Icons.person_rounded,
            bg: const Color(0xFF6D28D9),
            tooltip: 'Profil & Cihaz Eşitleme',
            onTap: _openProfileDialog,
          ),
          const SizedBox(width: 4),
          _headerIconBtn(
            icon: _soundMuted
                ? Icons.volume_off_rounded
                : Icons.volume_up_rounded,
            bg: _soundMuted
                ? const Color(0xFF57534E)
                : const Color(0xFF15803D),
            tooltip: 'Ses',
            onTap: () {
              setState(() {
                _soundMuted = !_soundMuted;
                GorpSfx.muted = _soundMuted;
              });
              _persistLocalSnapshot();
              if (!_soundMuted) GorpSfx.play('pickup');
            },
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
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 4.5),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Icon(icon, size: 14.5, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildEvolutionStrip(ItemFamily? fam) {
    return Container(
      width: double.infinity,
      height: 52,
      margin: const EdgeInsets.fromLTRB(9, 5, 9, 2),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E6D3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD5B893)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 23,
            child: fam == null
                ? const SizedBox.shrink()
                : Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _chainChip(fam, 1, fam.stageNames[0], false),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 3),
                            child: Text(
                              '➔',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF78350F),
                              ),
                            ),
                          ),
                          _chainChip(fam, 2, fam.stageNames[1], false),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 3),
                            child: Text(
                              '➔',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF78350F),
                              ),
                            ),
                          ),
                          _chainChip(
                            fam,
                            3,
                            '${fam.stageNames[2]} ★ (2x=💨)',
                            true,
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF4A2E1B),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Taş: $_remainingTiles',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFFDE68A),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 2),
          SizedBox(
            height: 15,
            child: Center(
              child: Text(
                _statusMessage,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 10.8,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF5C3A21),
                  height: 1.15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chainChip(ItemFamily fam, int stage, String label, bool isFinal) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isFinal ? fam.accent.withAlpha(28) : Colors.white.withAlpha(195),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isFinal ? fam.accent : const Color(0xFFD6B994),
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 15,
            height: 15,
            child: CustomPaint(
              painter: CafeIconPainter(familyId: fam.id, stage: stage),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: isFinal ? FontWeight.w800 : FontWeight.w600,
              color: const Color(0xFF3E2412),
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

    final List<_TileRenderItem> renderItems = <_TileRenderItem>[];
    for (int idx = 0; idx < kTotalCells; idx++) {
      final BoardTile? t = _board[idx];
      if (t != null) {
        renderItems.add(_TileRenderItem(
          tile: t,
          left: (idx % kCols) * step,
          top: (idx ~/ kCols) * step,
          boardIdx: idx,
          isDragging: false,
        ));
      }
    }
    if (_dragTile != null && _dragCurrentIdx != null) {
      renderItems.add(_TileRenderItem(
        tile: _dragTile!,
        left: (_dragCurrentIdx! % kCols) * step + _dragSubOffset.dx,
        top: (_dragCurrentIdx! ~/ kCols) * step + _dragSubOffset.dy,
        boardIdx: null,
        isDragging: true,
      ));
    }

    return Container(
      padding: EdgeInsets.all(boardPad),
      decoration: BoxDecoration(
        color: const Color(0xFFC49768),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF8C5A32), width: 3),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5C3A21).withAlpha(70),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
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
            children: [
              for (int idx = 0; idx < kTotalCells; idx++)
                Positioned(
                  key: ValueKey<String>('slot_$idx'),
                  left: (idx % kCols) * step,
                  top: (idx ~/ kCols) * step,
                  width: cellSize,
                  height: cellSize,
                  child: _buildSlotBackground(idx, cellSize),
                ),
              for (final _TileRenderItem item in renderItems)
                Positioned(
                  key: ValueKey<String>('tile_${item.tile.id}'),
                  left: item.left,
                  top: item.top,
                  width: cellSize,
                  height: cellSize,
                  child: _buildUnifiedTileWidget(item, cellSize),
                ),
              for (final CollisionSpark sp in _collisionSparks)
                _buildCollisionSparkOverlay(sp, cellSize, step),
              for (final PopEffect fx in _popEffects)
                _buildPopBurstOverlay(fx, cellSize, step),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUnifiedTileWidget(_TileRenderItem item, double cellSize) {
    if (item.isDragging) {
      final Widget lifted = Transform.rotate(
        angle: _dragTiltRad,
        child: Transform.scale(
          scale: 1.04,
          child: _buildTileCard(
            item.tile,
            cellSize,
            isLifted: true,
            highlightMerge: _hoverMergeTargetIdx != null,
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
          final double sx = _dragBumpAxisX != 0
              ? (1.0 - 0.11 * wave)
              : (1.0 + 0.06 * wave);
          final double sy = _dragBumpAxisY != 0
              ? (1.0 - 0.11 * wave)
              : (1.0 + 0.06 * wave);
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
    final bool isReachableMatch = _reachableMatchApproach.containsKey(idx);
    final bool isHintEnd = _hintGuide != null &&
        (_hintGuide!.fromIdx == idx || _hintGuide!.toIdx == idx);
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
        builder: (context, sc, child) =>
            Transform.scale(scale: sc, child: child),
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
        return Transform.translate(
          offset: Offset(bump.dx * push, bump.dy * push),
          child: child,
        );
      },
      child: card,
    );
  }

  Widget _buildSlotBackground(int idx, double cellSize) {
    final bool inTrail = _dragTile != null && _dragTrail.contains(idx);
    final bool isHintCorridor =
        _hintGuide != null && _hintGuide!.corridor.contains(idx);
    final bool isReachableSlot =
        (_dragTile != null || _selectedIndex != null) &&
            _reachableEmpty.contains(idx);

    Color bg = const Color(0xFFE3C6A2);
    Color border = const Color(0xFFAE8254);

    if (inTrail) {
      bg = const Color(0xFFFDE68A);
      border = const Color(0xFFD97706);
    } else if (isHintCorridor) {
      bg = const Color(0xFFD1FAE5);
      border = const Color(0xFF10B981);
    } else if (isReachableSlot) {
      bg = const Color(0xFFEDE0CE);
      border = const Color(0xFFC29565);
    }

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 1.5),
      ),
      child: isHintCorridor && _board[idx] == null
          ? Center(
              child: Container(
                width: cellSize * 0.2,
                height: cellSize * 0.2,
                decoration: const BoxDecoration(
                  color: Color(0xFF10B981),
                  shape: BoxShape.circle,
                ),
              ),
            )
          : null,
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

    Color borderColor =
        isFinalStage ? const Color(0xFFF59E0B) : fam.accent.withAlpha(155);

    if (highlightBlocked) {
      borderColor = const Color(0xFFDC2626);
    } else if (highlightMerge) {
      borderColor = const Color(0xFF10B981);
    } else if (isSelected) {
      borderColor = const Color(0xFF0284C7);
    }

    return Container(
      margin: const EdgeInsets.all(2.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: highlightBlocked
              ? [const Color(0xFFFEE2E2), const Color(0xFFFECACA)]
              : [const Color(0xFFFFFDF9), fam.surface],
        ),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: borderColor, width: 2.0),
        boxShadow: [
          BoxShadow(
            color: isLifted
                ? Colors.black.withAlpha(95)
                : (highlightMerge
                    ? const Color(0xFF10B981).withAlpha(140)
                    : (isSelected
                        ? const Color(0xFF0284C7).withAlpha(115)
                        : const Color(0xFF5C3A21).withAlpha(55))),
            blurRadius: isLifted ? 10 : ((highlightMerge || isSelected) ? 6 : 3),
            offset: Offset(0, isLifted ? 5 : 2),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 3,
            left: 5,
            right: 5,
            child: Container(
              height: size * 0.13,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(155),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: size * 0.06),
            child: SizedBox(
              width: size * 0.66,
              height: size * 0.66,
              child: CustomPaint(
                painter: CafeIconPainter(
                  familyId: fam.id,
                  stage: tile.stage,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 3,
            child: isFinalStage
                ? Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 0.5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: const Text(
                      '★',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.05,
                      ),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(tile.stage, (_) {
                      return Container(
                        width: 4.8,
                        height: 4.8,
                        margin: const EdgeInsets.symmetric(horizontal: 1.2),
                        decoration: BoxDecoration(
                          color: fam.accent,
                          shape: BoxShape.circle,
                        ),
                      );
                    }),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPopBurstOverlay(PopEffect fx, double cellSize, double step) {
    final int col = fx.cellIndex % kCols;
    final int row = fx.cellIndex ~/ kCols;
    final double cx = col * step + cellSize / 2;
    final double cy = row * step + cellSize / 2;
    final double boxSpan = fx.isBigPop ? cellSize * 4.6 : cellSize * 2.1;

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
          duration: Duration(milliseconds: fx.isBigPop ? 1040 : 400),
          curve: Curves.easeOutCubic,
          builder: (context, t, _) {
            final double labelFade =
                t < 0.68 ? 1.0 : ((1.0 - t) / 0.32).clamp(0.0, 1.0);
            final int labelAlpha = (labelFade * 245).round().clamp(0, 255);

            return Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: boxSpan,
                  height: boxSpan,
                  child: CustomPaint(
                    painter: DustSmokePopPainter(
                      progress: t,
                      cellSize: cellSize,
                      accentColor: fx.color,
                      isBigSmoke: fx.isBigPop,
                      seed: fx.id,
                      secondaryOffset: secOffset,
                      comboScale: fx.comboScale,
                    ),
                  ),
                ),
                Transform.translate(
                  offset: Offset(
                    secOffset.dx * 0.25,
                    secOffset.dy * 0.25 -
                        (fx.isBigPop ? cellSize * 0.92 : cellSize * 0.45) * t -
                        (fx.isBigPop ? 8 : 2),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3E2412).withAlpha(labelAlpha),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      fx.label,
                      style: TextStyle(
                        color: const Color(0xFFFDE68A).withAlpha(labelAlpha),
                        fontWeight: FontWeight.w900,
                        fontSize: fx.isBigPop ? 12.2 : 10.2,
                      ),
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
      height: 52,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(9, 3, 9, 8),
        child: Row(
          children: [
            Expanded(
              child: _actionButton(
                label: 'İpucu',
                sub: 'Yol Göster',
                color: const Color(0xFF0284C7),
                onTap: _showHint,
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: _actionButton(
                label: 'Geri Al',
                sub: 'Ücretsiz',
                color: const Color(0xFF57534E),
                onTap: _undoLastMove,
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: _actionButton(
                label: 'Karıştır',
                sub: '3 💎',
                color: const Color(0xFF7C3AED),
                onTap: _shuffleBoard,
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: _actionButton(
                label: 'Mıknatıs',
                sub: '5 💎',
                color: const Color(0xFFD97706),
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
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.5, horizontal: 3),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 11.2,
                  height: 1.1,
                ),
              ),
              Text(
                sub,
                style: TextStyle(
                  color: Colors.white.withAlpha(220),
                  fontWeight: FontWeight.w600,
                  fontSize: 9.2,
                  height: 1.1,
                ),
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
    setState(() {
      _loading = true;
    });
    final List<LeaderboardRow> list =
        await widget.platform.fetchLeaderboard(_mode);
    if (!mounted) return;
    setState(() {
      _rows = list;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFFBF6EE),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFD97706), width: 2.5),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340, maxHeight: 490),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.emoji_events_rounded,
                    color: Color(0xFFD97706),
                    size: 22,
                  ),
                  const SizedBox(width: 7),
                  const Expanded(
                    child: Text(
                      'GORP Kafe Liderlik',
                      style: TextStyle(
                        fontSize: 16,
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
                  Expanded(child: _tabButton('Tüm Zamanlar', 'alltime')),
                  const SizedBox(width: 6),
                  Expanded(child: _tabButton('Bugün', 'daily')),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFFD97706),
                        ),
                      )
                    : _rows.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Text(
                                'Henüz kayıtlı skor yok.\nİlk birleştirmeleri yapıp #1 sıraya yerleş!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF78350F),
                                ),
                              ),
                            ),
                          )
                        : ListView.separated(
                            itemCount: _rows.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 5),
                            itemBuilder: (context, i) {
                              final LeaderboardRow r = _rows[i];
                              final bool isMe = (widget.platform.playerId > 0 &&
                                      r.playerId == widget.platform.playerId) ||
                                  r.nickname.toLowerCase() ==
                                      widget.platform.nickname.toLowerCase();
                              final String medal = r.rank == 1
                                  ? '🥇'
                                  : (r.rank == 2
                                      ? '🥈'
                                      : (r.rank == 3 ? '🥉' : '#${r.rank}'));

                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: isMe
                                      ? const Color(0xFFFEF3C7)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(11),
                                  border: Border.all(
                                    color: isMe
                                        ? const Color(0xFFD97706)
                                        : const Color(0xFFE5D3B8),
                                    width: isMe ? 1.8 : 1.0,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 30,
                                      child: Text(
                                        medal,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 13,
                                          color: Color(0xFF4A2E1B),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            r.nickname,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 12.5,
                                              color: Color(0xFF3E2412),
                                            ),
                                          ),
                                          Text(
                                            r.stageLabel,
                                            style: const TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF78350F),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '★ ${r.score}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 12.8,
                                        color: Color(0xFFB45309),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFF4A2E1B),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${widget.platform.nickname} • SV ${widget.currentLevel}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 11.8,
                        ),
                      ),
                    ),
                    Text(
                      '★ ${widget.currentScore}',
                      style: const TextStyle(
                        color: Color(0xFFFDE68A),
                        fontWeight: FontWeight.w900,
                        fontSize: 12.5,
                      ),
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

  Widget _tabButton(String title, String key) {
    final bool active = _mode == key;
    return GestureDetector(
      onTap: () {
        if (_mode != key) {
          setState(() {
            _mode = key;
          });
          _loadRows();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFD97706) : const Color(0xFFF3E6D3),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? const Color(0xFFB45309) : const Color(0xFFD5B893),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: active ? Colors.white : const Color(0xFF5C3A21),
          ),
        ),
      ),
    );
  }
}