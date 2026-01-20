import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_inspector_core/bloc_inspector_core.dart';
import 'blocs/auth/auth_bloc.dart';
import 'blocs/auth/auth_event.dart';
import 'blocs/user_list/user_list_bloc.dart';
import 'blocs/user_list/user_list_event.dart';
import 'screens/home_screen.dart';

void main() {
  // Initialize BLoC Inspector Core
  // This registers VM Service extensions for runtime inspection
  BlocInspector.initialize(registerExtensions: true);

  // Set up the BLoC observer to track all BLoC instances and state changes
  Bloc.observer = TeamBlocObserver();

  // Register event factories for emit_event functionality
  _registerEventFactories();

  runApp(const BlocInspectorTestApp());
}

/// Register event factories for all BLoC events in the app
void _registerEventFactories() {
  // AuthBloc events
  TeamBlocObserver.registerEventFactory('LoginRequested', (data) {
    return LoginRequested(data?['userName'] ?? 'test_user');
  });

  TeamBlocObserver.registerEventFactory('LogoutRequested', (data) {
    return const LogoutRequested();
  });

  // UserListBloc events
  TeamBlocObserver.registerEventFactory('LoadUsers', (data) {
    return const LoadUsers();
  });

  TeamBlocObserver.registerEventFactory('ClearUsers', (data) {
    return const ClearUsers();
  });

  TeamBlocObserver.registerEventFactory('AddUser', (data) {
    return AddUser(
      name: data?['name'] ?? 'New User',
      email: data?['email'] ?? 'user@example.com',
    );
  });
}

/// Main App Widget
/// Provides global BLoCs: AuthBloc and UserListBloc
class BlocInspectorTestApp extends StatelessWidget {
  const BlocInspectorTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Global singleton BLoC - persists throughout app lifecycle
        BlocProvider(create: (context) => AuthBloc()),
        // Global BLoC for user list management
        BlocProvider(create: (context) => UserListBloc()),
      ],
      child: MaterialApp(
        title: 'Bloc Inspector Test Lab',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
          cardTheme: const CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
