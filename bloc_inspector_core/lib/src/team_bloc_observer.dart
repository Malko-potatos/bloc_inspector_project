import 'package:flutter_bloc/flutter_bloc.dart';

class TeamBlocObserver extends BlocObserver {
  // 현재 메모리에 살아있는 BLoC 인스턴스들을 저장 (타입 이름을 키로 사용)
  static final Map<String, BlocBase> activeBlocs = {};

  @override
  void onCreate(BlocBase bloc) {
    super.onCreate(bloc);
    activeBlocs[bloc.runtimeType.toString()] = bloc;
  }

  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    // 상태 변화 시 추가적인 로깅이나 처리가 필요하면 여기서 수행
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
}
