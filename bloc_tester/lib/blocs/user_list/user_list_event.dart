import 'package:equatable/equatable.dart';

/// UserListBloc Events
abstract class UserListEvent extends Equatable {
  const UserListEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load users
class LoadUsers extends UserListEvent {
  const LoadUsers();
}

/// Event to clear users
class ClearUsers extends UserListEvent {
  const ClearUsers();
}

/// Event to add a single user
class AddUser extends UserListEvent {
  final String name;
  final String email;

  const AddUser({required this.name, required this.email});

  @override
  List<Object?> get props => [name, email];
}
