import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:icf_app/models/models.dart';
import 'package:icf_app/services/local_cache_service.dart';

/// Firestore `icf-data` 원격 데이터 소스 추상화 (실제 Firestore 및 테스트 목 교체용).
abstract interface class IcfRemoteDataSource {
  Future<List<Map<String, dynamic>>?> getDocumentItems(IcfDataKey key);

  Future<void> setDocumentItems(
    IcfDataKey key,
    List<Map<String, dynamic>> items,
  );

  Stream<List<Map<String, dynamic>>?> watchDocumentItems(IcfDataKey key);
}

/// 실제 Firebase Firestore(`icf-inchangfriend`, 컬렉션 `icf-data`) 연동 구현체.
class FirestoreRemoteDataSource implements IcfRemoteDataSource {
  FirestoreRemoteDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  static const String collectionName = 'icf-data';

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _docRef(IcfDataKey key) {
    return _firestore.collection(collectionName).doc(key.docId);
  }

  List<Map<String, dynamic>>? _extractItems(
    DocumentSnapshot<Map<String, dynamic>> snap,
  ) {
    if (!snap.exists) return null;
    final data = snap.data();
    final raw = data?['items'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList(growable: false);
  }

  @override
  Future<List<Map<String, dynamic>>?> getDocumentItems(IcfDataKey key) async {
    final snap = await _docRef(key).get();
    return _extractItems(snap);
  }

  @override
  Future<void> setDocumentItems(
    IcfDataKey key,
    List<Map<String, dynamic>> items,
  ) async {
    final sanitized = sanitizeItemsForFirestore(items);
    await _docRef(key).set(<String, dynamic>{'items': sanitized});
  }

  @override
  Stream<List<Map<String, dynamic>>?> watchDocumentItems(IcfDataKey key) {
    return _docRef(key).snapshots().map(_extractItems);
  }
}

/// 앱 전역 ICF 데이터 스토어.
///
/// 1. 앱 시작 시 `LocalCacheService`에서 6개 문서를 먼저 로드해 즉시 표시합니다.
/// 2. `IcfRemoteDataSource`(Firestore)가 사용 가능하면 6개 문서를 초기 동기화하고
///    실시간 `snapshots()` 스트림을 구독합니다.
/// 3. 오프라인/초기화 실패 시에도 예외 없이 로컬 캐시 모드로 동작합니다.
class IcfDataStore extends ChangeNotifier {
  IcfDataStore({
    LocalCacheService? cacheService,
    IcfRemoteDataSource? remoteDataSource,
  }) : _cache = cacheService ?? LocalCacheService(),
       _remote = remoteDataSource;

  final LocalCacheService _cache;
  IcfRemoteDataSource? _remote;

  final Map<IcfDataKey, StreamSubscription<List<Map<String, dynamic>>?>>
  _subscriptions = {};

  bool _isInitialized = false;
  bool _isRemoteConnected = false;
  String? _lastError;

  List<RosterPlayer> _roster = const [];
  List<ScheduleGame> _schedule = const [];
  List<SkillItem> _skills = DefaultIcfData.skills;
  List<RuleItem> _rules = DefaultIcfData.rules;
  List<TacticItem> _tactics = const [];
  List<LineupQuarter> _lineups = DefaultIcfData.lineups;

  bool get isInitialized => _isInitialized;
  bool get isRemoteConnected => _isRemoteConnected;
  String? get lastError => _lastError;

  List<RosterPlayer> get roster => List.unmodifiable(_roster);
  List<ScheduleGame> get schedule => List.unmodifiable(_schedule);
  List<SkillItem> get skills => List.unmodifiable(_skills);
  List<RuleItem> get rules => List.unmodifiable(_rules);
  List<TacticItem> get tactics => List.unmodifiable(_tactics);
  List<LineupQuarter> get lineups => List.unmodifiable(_lineups);

  /// 1단계 로컬 캐시 로드 후, 2단계 원격 Firestore 실시간 구독을 시작합니다.
  Future<void> initialize({IcfRemoteDataSource? remote}) async {
    if (remote != null) {
      _remote = remote;
    }

    await loadCache();
    _isInitialized = true;
    notifyListeners();

    if (_remote == null) {
      _isRemoteConnected = false;
      return;
    }

    await _connectRemote(_remote!);
  }

  /// 로컬 캐시(`SharedPreferences`)에서 6개 문서를 불러옵니다.
  Future<void> loadCache() async {
    for (final key in IcfDataKey.values) {
      final cached = await _cache.readItems(key);
      if (cached != null) {
        _applyRawItems(key, cached);
      }
    }
  }

  Future<void> _connectRemote(IcfRemoteDataSource remote) async {
    await _cancelSubscriptions();

    var anySucceeded = false;
    for (final key in IcfDataKey.values) {
      try {
        final remoteItems = await remote.getDocumentItems(key);
        if (remoteItems != null) {
          _applyRawItems(key, remoteItems);
          await _cache.writeItems(key, sanitizeItemsForFirestore(remoteItems));
        } else {
          final defaults = DefaultIcfData.defaultJsonItems(key);
          _applyRawItems(key, defaults);
          await remote.setDocumentItems(key, defaults);
          await _cache.writeItems(key, defaults);
        }
        anySucceeded = true;
      } catch (e) {
        _lastError = "'${key.docId}' 불러오기 실패: $e";
        debugPrint(_lastError);
      }

      _subscriptions[key] = remote.watchDocumentItems(key).listen(
        (items) {
          if (items == null) return;
          _applyRawItems(key, items);
          _isRemoteConnected = true;
          _lastError = null;
          _cache.writeItems(key, sanitizeItemsForFirestore(items));
          notifyListeners();
        },
        onError: (Object err) {
          _lastError = "'${key.docId}' 실시간 동기화 오류: $err";
          debugPrint(_lastError);
        },
      );
    }

    _isRemoteConnected = anySucceeded;
    notifyListeners();
  }

  Future<void> saveRoster(List<RosterPlayer> items) {
    _roster = List<RosterPlayer>.from(items);
    return _persist(
      IcfDataKey.roster,
      _roster.map((e) => e.toFirestoreJson()).toList(growable: false),
    );
  }

  Future<void> saveSchedule(List<ScheduleGame> items) {
    _schedule = List<ScheduleGame>.from(items);
    return _persist(
      IcfDataKey.schedule,
      _schedule.map((e) => e.toFirestoreJson()).toList(growable: false),
    );
  }

  Future<void> saveSkills(List<SkillItem> items) {
    _skills = List<SkillItem>.from(items);
    return _persist(
      IcfDataKey.skills,
      _skills.map((e) => e.toFirestoreJson()).toList(growable: false),
    );
  }

  Future<void> saveRules(List<RuleItem> items) {
    _rules = List<RuleItem>.from(items);
    return _persist(
      IcfDataKey.rules,
      _rules.map((e) => e.toFirestoreJson()).toList(growable: false),
    );
  }

  Future<void> saveTactics(List<TacticItem> items) {
    _tactics = List<TacticItem>.from(items);
    return _persist(
      IcfDataKey.tactics,
      _tactics.map((e) => e.toFirestoreJson()).toList(growable: false),
    );
  }

  Future<void> saveLineups(List<LineupQuarter> items) {
    _lineups = List<LineupQuarter>.from(items);
    return _persist(
      IcfDataKey.lineups,
      _lineups.map((e) => e.toFirestoreJson()).toList(growable: false),
    );
  }

  /// 모든 데이터를 원본 기본값(`DefaultIcfData`)으로 초기화합니다.
  Future<void> resetAllData() async {
    for (final key in IcfDataKey.values) {
      final defaults = DefaultIcfData.defaultJsonItems(key);
      _applyRawItems(key, defaults);
      await _persist(key, defaults);
    }
  }

  Future<void> _persist(
    IcfDataKey key,
    List<Map<String, dynamic>> rawItems,
  ) async {
    final sanitized = sanitizeItemsForFirestore(rawItems);
    notifyListeners();
    await _cache.writeItems(key, sanitized);

    final remote = _remote;
    if (remote == null) return;

    try {
      await remote.setDocumentItems(key, sanitized);
      _isRemoteConnected = true;
      _lastError = null;
    } catch (e) {
      _lastError = "'${key.docId}' 저장 실패: $e";
      debugPrint(_lastError);
      notifyListeners();
    }
  }

  void _applyRawItems(IcfDataKey key, List<Map<String, dynamic>> items) {
    switch (key) {
      case IcfDataKey.roster:
        _roster = items.map(RosterPlayer.fromJson).toList(growable: false);
      case IcfDataKey.schedule:
        _schedule = items.map(ScheduleGame.fromJson).toList(growable: false);
      case IcfDataKey.skills:
        _skills = items.map(SkillItem.fromJson).toList(growable: false);
      case IcfDataKey.rules:
        _rules = items.map(RuleItem.fromJson).toList(growable: false);
      case IcfDataKey.tactics:
        _tactics = items.map(TacticItem.fromJson).toList(growable: false);
      case IcfDataKey.lineups:
        _lineups = items.map(LineupQuarter.fromJson).toList(growable: false);
    }
  }

  Future<void> _cancelSubscriptions() async {
    for (final sub in _subscriptions.values) {
      await sub.cancel();
    }
    _subscriptions.clear();
  }

  @override
  void dispose() {
    unawaited(_cancelSubscriptions());
    super.dispose();
  }
}
