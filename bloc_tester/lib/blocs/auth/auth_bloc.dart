import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_event.dart';
import 'auth_state.dart';

/// Global singleton BLoC for authentication
/// Tests: Singleton lifecycle, persistent state across app
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(const AuthState()) {
    on<LoginRequested>(_onLoginRequested);
    on<LogoutRequested>(_onLogoutRequested);

    print('🔵 AuthBloc created');
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    print('🔵 AuthBloc: Login requested for ${event.userName}');

    // Simulate authenticating state
    emit(state.copyWith(status: AuthStatus.authenticating));

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    // Emit authenticated state
    emit(
      state.copyWith(
        status: AuthStatus.authenticated,
        userName: event.userName,
      ),
    );

    print('🔵 AuthBloc: Login successful for ${event.userName}');
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    print('🔵 AuthBloc: Logout requested');

    emit(const AuthState(status: AuthStatus.unauthenticated));

    print('🔵 AuthBloc: Logout successful');
  }

  @override
  Future<void> close() {
    print('🔵 AuthBloc closed');
    return super.close();
  }
}
