import 'package:equatable/equatable.dart';
import '../../models/user.dart';

/// UserListBloc State - Complex data structure for JSON serialization testing
class UserListState extends Equatable {
  final List<User> users;
  final bool isLoading;

  const UserListState({this.users = const [], this.isLoading = false});

  UserListState copyWith({List<User>? users, bool? isLoading}) {
    return UserListState(
      users: users ?? this.users,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  /// AI-friendly JSON serialization
  Map<String, dynamic> toJson() {
    return {
      'users': users.map((user) => user.toJson()).toList(),
      'isLoading': isLoading,
      'userCount': users.length,
    };
  }

  @override
  List<Object?> get props => [users, isLoading];

  @override
  String toString() =>
      'UserListState(users: ${users.length}, isLoading: $isLoading)';
}
