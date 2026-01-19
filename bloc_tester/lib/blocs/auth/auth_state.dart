import 'package:equatable/equatable.dart';

/// Authentication status enum
enum AuthStatus { unauthenticated, authenticating, authenticated }

/// AuthBloc State - Global singleton BLoC for testing app-wide state
class AuthState extends Equatable {
  final AuthStatus status;
  final String? userName;

  const AuthState({this.status = AuthStatus.unauthenticated, this.userName});

  AuthState copyWith({AuthStatus? status, String? userName}) {
    return AuthState(
      status: status ?? this.status,
      userName: userName ?? this.userName,
    );
  }

  /// AI-friendly JSON serialization
  Map<String, dynamic> toJson() {
    return {'status': status.name, 'userName': userName};
  }

  @override
  List<Object?> get props => [status, userName];

  @override
  String toString() => 'AuthState(status: ${status.name}, userName: $userName)';
}
