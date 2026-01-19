import 'package:equatable/equatable.dart';

/// AuthBloc Events
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Event to trigger login
class LoginRequested extends AuthEvent {
  final String userName;

  const LoginRequested(this.userName);

  @override
  List<Object?> get props => [userName];
}

/// Event to trigger logout
class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}
