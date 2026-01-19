# Quick Reference - Bloc Inspector Test Lab

## 🚀 Quick Start

```bash
cd bloc_tester
flutter pub get
flutter run
```

## 📦 BLoCs Overview

| BLoC | Scope | Lifecycle | Purpose |
|------|-------|-----------|---------|
| **AuthBloc** | Global | App Start → App End | Singleton tracking |
| **UserListBloc** | Global | App Start → App End | Complex data serialization |
| **CounterBloc** | Local | Screen Entry → Screen Exit | Dynamic lifecycle |

## 🎯 Quick Test Scenarios

### 1️⃣ Singleton Test (AuthBloc)
```
1. Launch app → Check "🔵 AuthBloc created"
2. Click "Login" → Watch state change
3. Click "Logout" → Verify reset
```

### 2️⃣ Lifecycle Test (CounterBloc)
```
1. Click "Go to Counter Screen" → Check "🟢 CounterBloc created"
2. Increment/Decrement counter
3. Go back → Check "🟢 CounterBloc closed"
```

### 3️⃣ Complex Data Test (UserListBloc)
```
1. Click "Load Users" → Watch loading state
2. Verify 5 users loaded with full JSON structure
3. Click "Clear" → Verify reset
```

## 🔍 Expected States

### Initial State
```json
{
  "AuthBloc": {"status": "unauthenticated", "userName": null},
  "UserListBloc": {"users": [], "isLoading": false, "userCount": 0}
}
```

### After Login + Load
```json
{
  "AuthBloc": {"status": "authenticated", "userName": "TestUser"},
  "UserListBloc": {"users": [5 users...], "isLoading": false, "userCount": 5}
}
```

### Counter Screen
```json
{
  "AuthBloc": {...},
  "UserListBloc": {...},
  "CounterBloc": {"count": 0}
}
```

## 🐛 Console Logs

- 🔵 = AuthBloc events
- 🟢 = CounterBloc events
- 🟣 = UserListBloc events

## ✅ Verification Checklist

- [ ] All global BLoCs appear on app start
- [ ] State changes reflect in real-time
- [ ] CounterBloc appears/disappears on navigation
- [ ] Complex data (List<User>) serializes correctly
- [ ] Multiple BLoCs tracked independently
- [ ] No performance impact

## 📱 UI Layout

```
Home Screen
├── AuthBloc Section (Blue)
│   ├── Status display
│   └── Login/Logout button
├── Navigation Section (Green)
│   └── "Go to Counter Screen" button
└── UserListBloc Section (Purple)
    ├── User count display
    ├── Load Users button
    └── User list

Counter Screen
├── Counter display
├── +/- buttons
└── Reset button
```

## 🔧 Troubleshooting

**BLoC not showing?**
- Check VM Service connection
- Verify debug mode
- Look for "created" logs

**State not updating?**
- Check toJson() implementation
- Verify state actually changed
- Refresh inspector

**CounterBloc not disposing?**
- Check BlocProvider disposal
- Verify Navigator.pop
- Check for memory leaks

## 📚 File Structure

```
lib/
├── main.dart                    # Entry point
├── models/user.dart            # User model
├── blocs/
│   ├── auth/                   # AuthBloc (Singleton)
│   ├── counter/                # CounterBloc (Local)
│   └── user_list/              # UserListBloc (Global)
└── screens/
    ├── home_screen.dart        # Main screen
    └── counter_screen.dart     # Counter screen
```

## 🎓 Key Concepts

1. **Global BLoC**: Created at app start, lives until app end
2. **Local BLoC**: Created with BlocProvider, disposed with widget
3. **toJson()**: Required for inspector serialization
4. **MultiBlocProvider**: Provides multiple global BLoCs
5. **BlocBuilder**: Rebuilds UI on state changes

---

For detailed testing instructions, see [TESTING_GUIDE.md](TESTING_GUIDE.md)
