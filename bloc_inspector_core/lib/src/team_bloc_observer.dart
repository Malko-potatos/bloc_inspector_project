import 'package:flutter_bloc/flutter_bloc.dart';

class TeamBlocObserver extends BlocObserver {
  // 현재 메모리에 살아있는 BLoC 인스턴스들을 저장 (타입 이름을 키로 사용)
  static final Map<String, BlocBase> activeBlocs = {};

  @override
  void onCreate(BlocBase bloc) {
    super.onCreate(bloc);
    final typeName = bloc.runtimeType.toString();
    activeBlocs[typeName] = bloc;

    // 이벤트 히스토리 버퍼 초기화
    if (!_eventHistory.containsKey(typeName)) {
      _eventHistory[typeName] = [];
    }
  }

  @override
  void onEvent(Bloc bloc, Object? event) {
    super.onEvent(bloc, event);

    // 이벤트 히스토리에 기록
    final typeName = bloc.runtimeType.toString();
    if (!_eventHistory.containsKey(typeName)) {
      _eventHistory[typeName] = [];
    }

    _eventHistory[typeName]!.add({
      'timestamp': DateTime.now().toIso8601String(),
      'eventType': event.runtimeType.toString(),
      'event': event.toString(),
    });

    // 버퍼 크기 제한 (최근 200개만 유지)
    if (_eventHistory[typeName]!.length > 200) {
      _eventHistory[typeName]!.removeAt(0);
    }
  }

  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);

    // 상태 변화 시 등록된 콜백 호출
    final typeName = bloc.runtimeType.toString();
    if (_stateChangeCallbacks.containsKey(typeName)) {
      for (final callback in _stateChangeCallbacks[typeName]!) {
        try {
          callback(change.nextState);
        } catch (e) {
          // 콜백 실행 중 에러 무시
        }
      }
    }
  }

  // 상태 변화 콜백 레지스트리
  static final Map<String, List<Function(dynamic)>> _stateChangeCallbacks = {};

  /// 특정 BLoC의 상태 변화를 감시하는 콜백 등록
  static void watchStateChanges(String typeName, Function(dynamic) callback) {
    if (!_stateChangeCallbacks.containsKey(typeName)) {
      _stateChangeCallbacks[typeName] = [];
    }
    _stateChangeCallbacks[typeName]!.add(callback);
  }

  /// 특정 BLoC의 상태 감시 중지
  static void unwatchStateChanges(String typeName) {
    _stateChangeCallbacks.remove(typeName);
  }

  /// 모든 상태 감시 중지
  static void unwatchAllStateChanges() {
    _stateChangeCallbacks.clear();
  }

  // 이벤트 히스토리 버퍼
  static final Map<String, List<Map<String, dynamic>>> _eventHistory = {};

  /// 특정 BLoC의 이벤트 히스토리 가져오기
  static List<Map<String, dynamic>> getEventHistory(String typeName) {
    return _eventHistory[typeName] ?? [];
  }

  /// 이벤트 히스토리 초기화
  static void clearEventHistory(String typeName) {
    _eventHistory[typeName]?.clear();
  }

  // 리빌드 카운터 (BLoC 타입별)
  static final Map<String, int> _rebuildCounts = {};

  /// 리빌드 카운트 증가
  static void incrementRebuildCount(String typeName) {
    _rebuildCounts[typeName] = (_rebuildCounts[typeName] ?? 0) + 1;
  }

  /// 리빌드 카운트 가져오기
  static int getRebuildCount(String typeName) {
    return _rebuildCounts[typeName] ?? 0;
  }

  /// 리빌드 카운트 초기화
  static void resetRebuildCount(String typeName) {
    _rebuildCounts[typeName] = 0;
  }

  @override
  void onClose(BlocBase bloc) {
    activeBlocs.remove(bloc.runtimeType.toString());
    super.onClose(bloc);
  }

  // 특정 BLoC의 상태를 JSON으로 직렬화 시도
  static Map<String, dynamic>? getBlocState(String typeName) {
    final bloc = activeBlocs[typeName];
    if (bloc == null) return null;

    try {
      // BLoC 상태에 toJson() 메서드가 정의되어 있는지 확인 (덕 타이핑 방식)
      return (bloc.state as dynamic).toJson();
    } catch (_) {
      // toJson이 없으면 toString 결과라도 반환
      return {
        'value': bloc.state.toString(),
        'error': 'toJson() not implemented',
      };
    }
  }

  // 특정 BLoC에 이벤트를 주입
  static bool emitEvent(
    String typeName,
    String eventTypeName,
    Map<String, dynamic>? eventData,
  ) {
    final bloc = activeBlocs[typeName];
    if (bloc == null) return false;

    // Bloc이 아닌 경우 (Cubit 등) 처리 불가
    if (bloc is! Bloc) return false;

    try {
      // 이벤트 타입 이름으로 간단한 이벤트 생성
      // 실제로는 eventTypeName을 기반으로 적절한 이벤트 객체를 생성해야 하지만,
      // 여기서는 간단하게 문자열 기반 이벤트를 사용
      // 프로젝트에서 사용하는 이벤트 클래스에 맞게 커스터마이징 필요

      // 예시: 간단한 문자열 이벤트 (실제 프로젝트에서는 적절한 이벤트 클래스 사용)
      final event = _createEventFromTypeName(eventTypeName, eventData);
      if (event != null) {
        bloc.add(event);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  // 이벤트 타입 이름으로부터 이벤트 객체 생성 (프로젝트별 커스터마이징 필요)
  static dynamic _createEventFromTypeName(
    String eventTypeName,
    Map<String, dynamic>? eventData,
  ) {
    // 등록된 팩토리가 있으면 사용
    if (_eventFactories.containsKey(eventTypeName)) {
      return _eventFactories[eventTypeName]!(eventData);
    }

    // 팩토리가 없으면 null 반환 (이벤트 생성 실패)
    return null;
  }

  // 이벤트 팩토리 레지스트리
  static final Map<String, dynamic Function(Map<String, dynamic>?)>
  _eventFactories = {};

  /// 앱에서 이벤트 팩토리를 등록할 수 있는 메서드
  ///
  /// 사용 예:
  /// ```dart
  /// TeamBlocObserver.registerEventFactory('LoginRequested', (data) {
  ///   return LoginRequested(data?['userName'] ?? '');
  /// });
  /// ```
  static void registerEventFactory(
    String eventTypeName,
    dynamic Function(Map<String, dynamic>?) factory,
  ) {
    _eventFactories[eventTypeName] = factory;
  }

  /// 모든 등록된 이벤트 팩토리 제거
  static void clearEventFactories() {
    _eventFactories.clear();
  }
}
