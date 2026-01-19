import 'src/service_extensions.dart';

export 'src/team_bloc_observer.dart';

class BlocInspector {
  /// 팀 내 BLoC 검사 도구를 초기화합니다.
  /// [registerExtensions]가 true이면 VM Service에 API를 등록합니다.
  static void initialize({bool registerExtensions = true}) {
    // 1. 서비스 확장 등록
    if (registerExtensions) {
      registerBlocInspector();
    }

    // 참고: 사용자는 main()에서 Bloc.observer = TeamBlocObserver()를 직접 설정해야 함
  }
}
