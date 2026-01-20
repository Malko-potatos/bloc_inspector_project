import 'dart:convert';
import 'dart:developer' as developer;
import 'package:flutter/widgets.dart';
import 'team_bloc_observer.dart';

// 상태 변화 버퍼 (BLoC 타입별로 최근 상태 변화 저장)
final Map<String, List<Map<String, dynamic>>> _stateChangeBuffer = {};

void registerBlocInspector() {
  // 1. 활성화된 BLoC 목록 조회 서비스
  developer.registerExtension('ext.bloc.list', (method, parameters) async {
    final data = {
      'status': 'success',
      'blocs': TeamBlocObserver.activeBlocs.keys.toList(),
    };
    return developer.ServiceExtensionResponse.result(json.encode(data));
  });

  // 2. 특정 BLoC의 상세 상태 조회 서비스
  developer.registerExtension('ext.bloc.getState', (method, parameters) async {
    final String? typeName = parameters['typeName'];
    if (typeName == null) {
      return developer.ServiceExtensionResponse.error(
        developer.ServiceExtensionResponse.invalidParams,
        json.encode({'status': 'error', 'message': 'typeName is required'}),
      );
    }

    final state = TeamBlocObserver.getBlocState(typeName);
    final data = {'status': 'success', 'state': state};
    return developer.ServiceExtensionResponse.result(json.encode(data));
  });

  // 3. 특정 BLoC를 사용(구독) 중인 위젯 목록 조회 서비스
  developer.registerExtension('ext.bloc.getSubscribers', (
    method,
    parameters,
  ) async {
    final String? typeName = parameters['typeName'];
    if (typeName == null) {
      return developer.ServiceExtensionResponse.error(
        developer.ServiceExtensionResponse.invalidParams,
        json.encode({'status': 'error', 'message': 'typeName is required'}),
      );
    }

    final List<String> subscribers = _findSubscribers(typeName);
    final data = {'status': 'success', 'subscribers': subscribers};
    return developer.ServiceExtensionResponse.result(json.encode(data));
  });

  // 4. 특정 BLoC에 이벤트를 주입하는 서비스
  developer.registerExtension('ext.bloc.emitEvent', (method, parameters) async {
    final String? typeName = parameters['typeName'];
    final String? eventTypeName = parameters['eventTypeName'];

    if (typeName == null || eventTypeName == null) {
      return developer.ServiceExtensionResponse.error(
        developer.ServiceExtensionResponse.invalidParams,
        json.encode({
          'status': 'error',
          'message': 'typeName and eventTypeName are required',
        }),
      );
    }

    // eventData는 선택적 파라미터
    final Map<String, dynamic>? eventData = parameters['eventData'] != null
        ? json.decode(parameters['eventData'] as String)
              as Map<String, dynamic>?
        : null;

    final success = TeamBlocObserver.emitEvent(
      typeName,
      eventTypeName,
      eventData,
    );
    final data = {
      'status': success ? 'success' : 'error',
      'message': success
          ? 'Event emitted successfully'
          : 'Failed to emit event. BLoC not found or not a Bloc instance.',
    };
    return developer.ServiceExtensionResponse.result(json.encode(data));
  });

  // 5. 특정 BLoC의 상태 변화 감시 시작
  developer.registerExtension('ext.bloc.watchState', (
    method,
    parameters,
  ) async {
    final String? typeName = parameters['typeName'];

    if (typeName == null) {
      return developer.ServiceExtensionResponse.error(
        developer.ServiceExtensionResponse.invalidParams,
        json.encode({'status': 'error', 'message': 'typeName is required'}),
      );
    }

    // 상태 변화 버퍼 초기화
    if (!_stateChangeBuffer.containsKey(typeName)) {
      _stateChangeBuffer[typeName] = [];
    }

    // 상태 변화 콜백 등록
    TeamBlocObserver.watchStateChanges(typeName, (state) {
      try {
        final stateJson = (state as dynamic).toJson();
        _stateChangeBuffer[typeName]!.add({
          'timestamp': DateTime.now().toIso8601String(),
          'state': stateJson,
        });

        // 버퍼 크기 제한 (최근 100개만 유지)
        if (_stateChangeBuffer[typeName]!.length > 100) {
          _stateChangeBuffer[typeName]!.removeAt(0);
        }
      } catch (_) {
        // toJson 실패 시 toString 사용
        _stateChangeBuffer[typeName]!.add({
          'timestamp': DateTime.now().toIso8601String(),
          'state': {'value': state.toString()},
        });
      }
    });

    final data = {
      'status': 'success',
      'message': 'Started watching state changes for $typeName',
    };
    return developer.ServiceExtensionResponse.result(json.encode(data));
  });

  // 6. 특정 BLoC의 상태 감시 중지
  developer.registerExtension('ext.bloc.unwatchState', (
    method,
    parameters,
  ) async {
    final String? typeName = parameters['typeName'];

    if (typeName == null) {
      return developer.ServiceExtensionResponse.error(
        developer.ServiceExtensionResponse.invalidParams,
        json.encode({'status': 'error', 'message': 'typeName is required'}),
      );
    }

    TeamBlocObserver.unwatchStateChanges(typeName);
    _stateChangeBuffer.remove(typeName);

    final data = {
      'status': 'success',
      'message': 'Stopped watching state changes for $typeName',
    };
    return developer.ServiceExtensionResponse.result(json.encode(data));
  });

  // 7. 버퍼에 쌓인 상태 변화 가져오기
  developer.registerExtension('ext.bloc.getStateChanges', (
    method,
    parameters,
  ) async {
    final String? typeName = parameters['typeName'];

    if (typeName == null) {
      return developer.ServiceExtensionResponse.error(
        developer.ServiceExtensionResponse.invalidParams,
        json.encode({'status': 'error', 'message': 'typeName is required'}),
      );
    }

    final changes = _stateChangeBuffer[typeName] ?? [];
    final data = {'status': 'success', 'changes': changes};

    // 읽은 후 버퍼 비우기
    _stateChangeBuffer[typeName]?.clear();

    return developer.ServiceExtensionResponse.result(json.encode(data));
  });

  // 8. 이벤트 히스토리 조회
  developer.registerExtension('ext.bloc.getEventHistory', (
    method,
    parameters,
  ) async {
    final String? typeName = parameters['typeName'];

    if (typeName == null) {
      return developer.ServiceExtensionResponse.error(
        developer.ServiceExtensionResponse.invalidParams,
        json.encode({'status': 'error', 'message': 'typeName is required'}),
      );
    }

    final history = TeamBlocObserver.getEventHistory(typeName);
    final data = {
      'status': 'success',
      'history': history,
      'count': history.length,
    };

    return developer.ServiceExtensionResponse.result(json.encode(data));
  });

  // 9. 리빌드 효율성 체크
  developer.registerExtension('ext.bloc.checkRebuildEfficiency', (
    method,
    parameters,
  ) async {
    final String? typeName = parameters['typeName'];

    if (typeName == null) {
      return developer.ServiceExtensionResponse.error(
        developer.ServiceExtensionResponse.invalidParams,
        json.encode({'status': 'error', 'message': 'typeName is required'}),
      );
    }

    // 리빌드 카운터 초기화
    TeamBlocObserver.resetRebuildCount(typeName);

    // 상태 변화 콜백 등록하여 리빌드 카운트
    TeamBlocObserver.watchStateChanges(typeName, (state) {
      TeamBlocObserver.incrementRebuildCount(typeName);
    });

    final data = {
      'status': 'success',
      'message': 'Started tracking rebuild efficiency for $typeName',
    };

    return developer.ServiceExtensionResponse.result(json.encode(data));
  });

  // 10. 리빌드 카운트 조회
  developer.registerExtension('ext.bloc.getRebuildCount', (
    method,
    parameters,
  ) async {
    final String? typeName = parameters['typeName'];

    if (typeName == null) {
      return developer.ServiceExtensionResponse.error(
        developer.ServiceExtensionResponse.invalidParams,
        json.encode({'status': 'error', 'message': 'typeName is required'}),
      );
    }

    final count = TeamBlocObserver.getRebuildCount(typeName);
    final data = {'status': 'success', 'rebuildCount': count};

    return developer.ServiceExtensionResponse.result(json.encode(data));
  });
}

/// 위젯 트리를 탐색하여 특정 BLoC 타입을 구독 중인 위젯 이름을 찾습니다.
List<String> _findSubscribers(String typeName) {
  final List<String> result = [];

  // Flutter의 rootElement부터 시작하여 트리를 순회합니다.
  final binding = WidgetsBinding.instance;
  final rootElement = binding.rootElement;

  if (rootElement == null) return result;

  void visitor(Element element) {
    // 1. 이 Element가 특정 BLoC 타입에 의존하는지 확인
    // (이 부분은 Flutter 내부 구조에 접근하는 복잡한 로직이 필요하지만,
    // 여기서는 BlocBuilder/BlocListener 등 특정 위젯 타입이나
    // debugFillProperties 정보를 활용할 수 있습니다.)

    final widgetString = element.widget.toString();
    // BlocBuilder<AuthBloc, AuthState> 형태의 위젯 이름 검색
    if (widgetString.contains(typeName)) {
      result.add('${element.widget.runtimeType} (at ${element.hashCode})');
    }

    element.visitChildren(visitor);
  }

  rootElement.visitChildren(visitor);
  return result.toSet().toList(); // 중복 제거
}
