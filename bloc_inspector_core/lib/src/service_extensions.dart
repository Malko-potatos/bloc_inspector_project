import 'dart:convert';
import 'dart:developer' as developer;
import 'package:flutter/widgets.dart';
import 'team_bloc_observer.dart';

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
