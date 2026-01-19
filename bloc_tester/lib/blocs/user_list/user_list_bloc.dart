import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/user.dart';
import 'user_list_event.dart';
import 'user_list_state.dart';

/// Global BLoC for user list management
/// Tests: Complex data structure serialization (List<User>), JSON conversion
class UserListBloc extends Bloc<UserListEvent, UserListState> {
  UserListBloc() : super(const UserListState()) {
    on<LoadUsers>(_onLoadUsers);
    on<ClearUsers>(_onClearUsers);
    on<AddUser>(_onAddUser);

    print('🟣 UserListBloc created');
  }

  Future<void> _onLoadUsers(
    LoadUsers event,
    Emitter<UserListState> emit,
  ) async {
    print('🟣 UserListBloc: Loading users');

    // Show loading state
    emit(state.copyWith(isLoading: true));

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Generate dummy data
    final users = [
      const User(id: 1, name: 'Alice Johnson', email: 'alice@example.com'),
      const User(id: 2, name: 'Bob Smith', email: 'bob@example.com'),
      const User(id: 3, name: 'Charlie Brown', email: 'charlie@example.com'),
      const User(id: 4, name: 'Diana Prince', email: 'diana@example.com'),
      const User(id: 5, name: 'Eve Anderson', email: 'eve@example.com'),
    ];

    emit(state.copyWith(users: users, isLoading: false));

    print('🟣 UserListBloc: Loaded ${users.length} users');
  }

  void _onClearUsers(ClearUsers event, Emitter<UserListState> emit) {
    print('🟣 UserListBloc: Clearing users');
    emit(const UserListState());
  }

  void _onAddUser(AddUser event, Emitter<UserListState> emit) {
    print('🟣 UserListBloc: Adding user ${event.name}');

    final newUser = User(
      id: state.users.length + 1,
      name: event.name,
      email: event.email,
    );

    final updatedUsers = [...state.users, newUser];
    emit(state.copyWith(users: updatedUsers));
  }

  @override
  Future<void> close() {
    print('🟣 UserListBloc closed');
    return super.close();
  }
}
