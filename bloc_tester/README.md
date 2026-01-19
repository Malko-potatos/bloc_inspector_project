# Bloc Inspector Test Lab

A comprehensive Flutter test application for validating the `bloc_inspector_core` package functionality.

## 📋 Overview

This application demonstrates various BLoC patterns and scenarios to test whether `bloc_inspector_core` correctly:
- Captures BLoC instances in a real project environment
- Serializes state data through VM Service
- Handles different BLoC lifecycles (singleton vs dynamic)
- Processes complex data structures (Lists, Objects)

## 🎯 Test Scenarios

### 1. **Singleton BLoC Tracking** - `AuthBloc`
- **Purpose**: Test app-wide persistent BLoC
- **Lifecycle**: Created at app start, persists until app termination
- **State Structure**:
  ```dart
  {
    "status": "unauthenticated" | "authenticating" | "authenticated",
    "userName": String?
  }
  ```
- **Test Actions**:
  - Click "Login" to transition through states
  - Click "Logout" to reset state
  - Verify state changes are captured by inspector

### 2. **Dynamic Lifecycle** - `CounterBloc`
- **Purpose**: Test screen-scoped BLoC creation and disposal
- **Lifecycle**: Created on screen entry (`Navigator.push`), disposed on exit (`Navigator.pop`)
- **State Structure**:
  ```dart
  {
    "count": int
  }
  ```
- **Test Actions**:
  - Navigate to Counter Screen (watch for "🟢 CounterBloc created" in console)
  - Increment/decrement counter
  - Navigate back (watch for "🟢 CounterBloc closed" in console)
  - Verify BLoC appears/disappears in inspector

### 3. **Complex Data Structure** - `UserListBloc`
- **Purpose**: Test JSON serialization of nested objects
- **Lifecycle**: Global singleton
- **State Structure**:
  ```dart
  {
    "users": [
      {"id": int, "name": String, "email": String},
      ...
    ],
    "isLoading": bool,
    "userCount": int
  }
  ```
- **Test Actions**:
  - Click "Load Users" to populate with dummy data
  - Verify complex state structure is properly serialized
  - Click "Clear" to reset state

### 4. **Multiple BLoCs on One Screen**
- **Purpose**: Test inspector's ability to distinguish multiple BLoCs
- **Location**: Home Screen
- **BLoCs Present**: `AuthBloc` + `UserListBloc`
- **Test**: Verify inspector shows both BLoCs with correct states

## 🏗️ Project Structure

```
lib/
├── main.dart                    # App entry point with global BLoC providers
├── models/
│   └── user.dart               # User model with JSON serialization
├── blocs/
│   ├── auth/
│   │   ├── auth_bloc.dart      # Singleton authentication BLoC
│   │   ├── auth_event.dart
│   │   └── auth_state.dart
│   ├── counter/
│   │   ├── counter_bloc.dart   # Local counter BLoC
│   │   ├── counter_event.dart
│   │   └── counter_state.dart
│   └── user_list/
│       ├── user_list_bloc.dart # Global user list BLoC
│       ├── user_list_event.dart
│       └── user_list_state.dart
└── screens/
    ├── home_screen.dart        # Main screen with AuthBloc & UserListBloc
    └── counter_screen.dart     # Counter screen with local CounterBloc
```

## 🚀 Running the App

1. **Install dependencies**:
   ```bash
   flutter pub get
   ```

2. **Run the app**:
   ```bash
   flutter run
   ```

3. **Enable VM Service** (for inspector):
   - The app will automatically expose VM Service endpoints
   - Connect your inspector tool to the running app

## 🔍 Testing Checklist

### Initial State
- [ ] AuthBloc appears in inspector with `unauthenticated` status
- [ ] UserListBloc appears with empty users list
- [ ] CounterBloc does NOT appear (not created yet)

### Authentication Flow
- [ ] Click "Login" button
- [ ] Verify state changes: `unauthenticated` → `authenticating` → `authenticated`
- [ ] Verify `userName` field updates to "TestUser"
- [ ] Click "Logout"
- [ ] Verify state resets to `unauthenticated`

### Counter Lifecycle
- [ ] Navigate to Counter Screen
- [ ] Console shows: "🟢 CounterBloc created"
- [ ] CounterBloc appears in inspector
- [ ] Increment/decrement counter
- [ ] Verify count updates in inspector
- [ ] Navigate back to home
- [ ] Console shows: "🟢 CounterBloc closed"
- [ ] CounterBloc disappears from inspector

### Complex Data
- [ ] Click "Load Users" button
- [ ] Verify loading state appears (`isLoading: true`)
- [ ] After ~800ms, verify 5 users are loaded
- [ ] Inspect JSON structure - should show array of user objects
- [ ] Each user should have `id`, `name`, `email` fields
- [ ] Click "Clear" to reset

### Multiple BLoCs
- [ ] On home screen, verify both AuthBloc and UserListBloc are visible
- [ ] Modify AuthBloc state (login/logout)
- [ ] Modify UserListBloc state (load users)
- [ ] Verify inspector correctly shows both states independently

## 🐛 Console Logging

The app includes extensive console logging for debugging:

- 🔵 **AuthBloc** events (login, logout, lifecycle)
- 🟢 **CounterBloc** events (increment, decrement, lifecycle)
- 🟣 **UserListBloc** events (load, clear, lifecycle)

Watch the console to verify BLoC lifecycle events match inspector behavior.

## 📊 Expected Inspector Output

### Home Screen (Initial)
```json
{
  "AuthBloc": {
    "status": "unauthenticated",
    "userName": null
  },
  "UserListBloc": {
    "users": [],
    "isLoading": false,
    "userCount": 0
  }
}
```

### After Login + Load Users
```json
{
  "AuthBloc": {
    "status": "authenticated",
    "userName": "TestUser"
  },
  "UserListBloc": {
    "users": [
      {"id": 1, "name": "Alice Johnson", "email": "alice@example.com"},
      {"id": 2, "name": "Bob Smith", "email": "bob@example.com"},
      ...
    ],
    "isLoading": false,
    "userCount": 5
  }
}
```

### Counter Screen
```json
{
  "AuthBloc": {
    "status": "authenticated",
    "userName": "TestUser"
  },
  "UserListBloc": {
    "users": [...],
    "isLoading": false,
    "userCount": 5
  },
  "CounterBloc": {
    "count": 5
  }
}
```

## 🔧 Dependencies

- `flutter_bloc: ^8.1.6` - BLoC state management
- `equatable: ^2.0.7` - Value equality for states
- `bloc_inspector_core` - The package being tested (local path)

## 📝 Notes

- All BLoC states implement `toJson()` for AI-friendly serialization
- Console logs use emoji prefixes for easy filtering
- The app uses Material 3 design for modern UI
- No external API calls - all data is generated locally

## 🎓 Learning Resources

This app demonstrates:
- Global vs Local BLoC providers
- BLoC lifecycle management
- Complex state serialization
- Multi-BLoC coordination
- Navigator-based BLoC scoping
