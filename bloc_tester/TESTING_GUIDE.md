# Bloc Inspector Test Lab - Testing Guide

## 🎯 목적 (Purpose)

이 문서는 `bloc_inspector_core` 패키지가 실제 프로젝트 환경에서 올바르게 작동하는지 검증하기 위한 테스트 가이드입니다.

This document provides a testing guide to verify that the `bloc_inspector_core` package works correctly in a real project environment.

---

## 📱 앱 실행 (Running the App)

### 1. 의존성 설치 (Install Dependencies)
```bash
cd bloc_tester
flutter pub get
```

### 2. 앱 실행 (Run App)
```bash
flutter run
```

### 3. VM Service 연결 (Connect VM Service)
앱이 실행되면 VM Service URI가 콘솔에 출력됩니다. 이 URI를 사용하여 inspector를 연결하세요.

When the app runs, the VM Service URI will be printed in the console. Use this URI to connect your inspector.

---

## 🧪 테스트 시나리오 (Test Scenarios)

### ✅ 시나리오 1: 싱글톤 BLoC 추적 (Singleton BLoC Tracking)

**목적**: 앱 전체에서 유지되는 BLoC이 올바르게 추적되는지 확인  
**Purpose**: Verify that app-wide persistent BLoCs are correctly tracked

**BLoC**: `AuthBloc`

**테스트 단계 (Test Steps)**:

1. **초기 상태 확인 (Check Initial State)**
   - 앱 시작 시 콘솔에서 `🔵 AuthBloc created` 메시지 확인
   - Inspector에서 AuthBloc 발견 확인
   - 초기 상태: `{ status: "unauthenticated", userName: null }`

2. **로그인 테스트 (Login Test)**
   - "Login" 버튼 클릭
   - 상태 변화 관찰:
     - `unauthenticated` → `authenticating` (로딩 표시)
     - `authenticating` → `authenticated` (1초 후)
   - 최종 상태: `{ status: "authenticated", userName: "TestUser" }`
   - Inspector에서 실시간 상태 변경 확인

3. **로그아웃 테스트 (Logout Test)**
   - "Logout" 버튼 클릭
   - 상태가 초기 상태로 복귀하는지 확인
   - 최종 상태: `{ status: "unauthenticated", userName: null }`

**검증 포인트 (Verification Points)**:
- ✅ AuthBloc이 앱 시작부터 종료까지 메모리에 유지됨
- ✅ 모든 상태 변경이 Inspector에 실시간으로 반영됨
- ✅ JSON 직렬화가 올바르게 작동함

---

### ✅ 시나리오 2: 동적 생명주기 (Dynamic Lifecycle)

**목적**: 화면 진입/이탈 시 BLoC의 생성/소멸이 올바르게 추적되는지 확인  
**Purpose**: Verify that BLoC creation/disposal is correctly tracked on screen navigation

**BLoC**: `CounterBloc`

**테스트 단계 (Test Steps)**:

1. **BLoC 생성 확인 (Verify BLoC Creation)**
   - 홈 화면에서 "Go to Counter Screen" 버튼 클릭
   - 콘솔에서 `🟢 CounterBloc created` 메시지 확인
   - Inspector에서 CounterBloc이 새로 나타나는지 확인
   - 초기 상태: `{ count: 0 }`

2. **상태 변경 테스트 (State Change Test)**
   - "+" 버튼 클릭 → count 증가 확인
   - "-" 버튼 클릭 → count 감소 확인
   - "🔄" 버튼 클릭 → count가 0으로 리셋되는지 확인
   - 각 변경이 Inspector에 반영되는지 확인

3. **BLoC 소멸 확인 (Verify BLoC Disposal)**
   - 뒤로가기 버튼 클릭 (홈 화면으로 복귀)
   - 콘솔에서 `🟢 CounterBloc closed` 메시지 확인
   - Inspector에서 CounterBloc이 사라지는지 확인

4. **재생성 테스트 (Recreation Test)**
   - 다시 Counter 화면으로 이동
   - 새로운 CounterBloc이 생성되는지 확인
   - count가 0으로 초기화되어 있는지 확인 (이전 상태가 유지되지 않음)

**검증 포인트 (Verification Points)**:
- ✅ Navigator.push 시 BLoC 생성됨
- ✅ Navigator.pop 시 BLoC 소멸됨
- ✅ Inspector가 BLoC의 생성/소멸을 실시간으로 반영함
- ✅ 재생성 시 이전 상태가 유지되지 않음 (새 인스턴스)

---

### ✅ 시나리오 3: 복잡한 데이터 구조 (Complex Data Structure)

**목적**: List와 Object가 포함된 복잡한 상태가 올바르게 직렬화되는지 확인  
**Purpose**: Verify that complex states with Lists and Objects are correctly serialized

**BLoC**: `UserListBloc`

**테스트 단계 (Test Steps)**:

1. **초기 상태 확인 (Check Initial State)**
   - 앱 시작 시 콘솔에서 `🟣 UserListBloc created` 메시지 확인
   - Inspector에서 UserListBloc 발견 확인
   - 초기 상태: `{ users: [], isLoading: false, userCount: 0 }`

2. **데이터 로딩 테스트 (Data Loading Test)**
   - "Load Users" 버튼 클릭
   - 로딩 상태 확인: `{ users: [], isLoading: true, userCount: 0 }`
   - 800ms 후 데이터 로드 완료
   - 최종 상태 확인:
     ```json
     {
       "users": [
         {"id": 1, "name": "Alice Johnson", "email": "alice@example.com"},
         {"id": 2, "name": "Bob Smith", "email": "bob@example.com"},
         {"id": 3, "name": "Charlie Brown", "email": "charlie@example.com"},
         {"id": 4, "name": "Diana Prince", "email": "diana@example.com"},
         {"id": 5, "name": "Eve Anderson", "email": "eve@example.com"}
       ],
       "isLoading": false,
       "userCount": 5
     }
     ```

3. **JSON 구조 검증 (Verify JSON Structure)**
   - Inspector에서 users 배열이 올바르게 표시되는지 확인
   - 각 User 객체가 id, name, email 필드를 포함하는지 확인
   - 중첩된 객체 구조가 올바르게 직렬화되는지 확인

4. **데이터 초기화 테스트 (Clear Data Test)**
   - "Clear" 버튼 클릭
   - 상태가 초기 상태로 복귀하는지 확인
   - `{ users: [], isLoading: false, userCount: 0 }`

**검증 포인트 (Verification Points)**:
- ✅ List<User> 타입이 올바르게 직렬화됨
- ✅ 중첩된 객체 구조가 JSON으로 변환됨
- ✅ 복잡한 데이터 구조도 Inspector에서 읽기 쉽게 표시됨
- ✅ 로딩 상태 등 부가 정보도 함께 전달됨

---

### ✅ 시나리오 4: 다중 BLoC (Multiple BLoCs)

**목적**: 한 화면에 여러 BLoC이 존재할 때 각각을 구분하여 추적하는지 확인  
**Purpose**: Verify that multiple BLoCs on one screen are correctly distinguished

**BLoCs**: `AuthBloc` + `UserListBloc` (홈 화면)

**테스트 단계 (Test Steps)**:

1. **다중 BLoC 확인 (Verify Multiple BLoCs)**
   - 홈 화면에서 Inspector 확인
   - AuthBloc과 UserListBloc이 모두 표시되는지 확인
   - 각 BLoC의 상태가 독립적으로 표시되는지 확인

2. **독립적 상태 변경 (Independent State Changes)**
   - AuthBloc 상태 변경 (Login 클릭)
   - UserListBloc 상태는 변경되지 않는지 확인
   - UserListBloc 상태 변경 (Load Users 클릭)
   - AuthBloc 상태는 변경되지 않는지 확인

3. **동시 상태 변경 (Simultaneous State Changes)**
   - Login 버튼 클릭 (AuthBloc 변경)
   - 즉시 Load Users 버튼 클릭 (UserListBloc 변경)
   - 두 BLoC의 상태가 모두 올바르게 업데이트되는지 확인

**검증 포인트 (Verification Points)**:
- ✅ 여러 BLoC이 동시에 추적됨
- ✅ 각 BLoC의 상태가 독립적으로 관리됨
- ✅ Inspector가 BLoC 타입을 구분하여 표시함
- ✅ 동시 상태 변경도 올바르게 처리됨

---

## 🔍 Inspector 검증 체크리스트 (Inspector Verification Checklist)

### 기본 기능 (Basic Functionality)
- [ ] 앱 시작 시 모든 글로벌 BLoC이 Inspector에 표시됨
- [ ] BLoC 타입 이름이 올바르게 표시됨 (AuthBloc, UserListBloc, CounterBloc)
- [ ] 각 BLoC의 현재 상태가 표시됨

### 상태 변경 추적 (State Change Tracking)
- [ ] 상태 변경이 실시간으로 Inspector에 반영됨
- [ ] 빠른 연속 상태 변경도 모두 추적됨
- [ ] 비동기 상태 변경 (로딩 → 완료)도 올바르게 추적됨

### 생명주기 추적 (Lifecycle Tracking)
- [ ] 새 BLoC 생성 시 Inspector에 추가됨
- [ ] BLoC 소멸 시 Inspector에서 제거됨
- [ ] 생명주기 이벤트가 콘솔 로그와 일치함

### 데이터 직렬화 (Data Serialization)
- [ ] 단순 타입 (int, String, bool) 올바르게 직렬화됨
- [ ] Enum 타입 (AuthStatus) 올바르게 직렬화됨
- [ ] List 타입 올바르게 직렬화됨
- [ ] 중첩된 객체 (User) 올바르게 직렬화됨
- [ ] null 값 올바르게 처리됨

### 성능 (Performance)
- [ ] 상태 변경 시 앱 성능에 영향 없음
- [ ] 대량의 데이터 (5개 User 객체)도 문제없이 처리됨
- [ ] Inspector 연결/해제가 앱에 영향 없음

---

## 🐛 디버깅 팁 (Debugging Tips)

### 콘솔 로그 활용 (Using Console Logs)

모든 BLoC은 생명주기와 이벤트를 콘솔에 로깅합니다:

- 🔵 **AuthBloc** 이벤트
- 🟢 **CounterBloc** 이벤트  
- 🟣 **UserListBloc** 이벤트

**예시 로그 (Example Logs)**:
```
🔵 AuthBloc created
🟣 UserListBloc created
🔵 AuthBloc: Login requested for TestUser
🔵 AuthBloc: Login successful for TestUser
🟣 UserListBloc: Loading users
🟣 UserListBloc: Loaded 5 users
🟢 CounterBloc created
🟢 CounterBloc: Incrementing from 0
🟢 CounterBloc closed
```

### 문제 해결 (Troubleshooting)

**문제**: Inspector에 BLoC이 표시되지 않음  
**해결**: 
- VM Service가 올바르게 연결되었는지 확인
- 앱이 디버그 모드로 실행 중인지 확인
- 콘솔에서 "BLoC created" 메시지 확인

**문제**: 상태 변경이 Inspector에 반영되지 않음  
**해결**:
- toJson() 메서드가 올바르게 구현되었는지 확인
- 상태가 실제로 변경되었는지 콘솔 로그 확인
- Inspector를 새로고침해보기

**문제**: CounterBloc이 소멸되지 않음  
**해결**:
- BlocProvider가 올바르게 dispose되는지 확인
- Navigator.pop이 정상적으로 실행되는지 확인
- 메모리 누수가 없는지 확인

---

## 📊 예상 결과 (Expected Results)

### 홈 화면 초기 상태 (Home Screen Initial State)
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

### 로그인 + 사용자 로드 후 (After Login + Load Users)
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
      {"id": 3, "name": "Charlie Brown", "email": "charlie@example.com"},
      {"id": 4, "name": "Diana Prince", "email": "diana@example.com"},
      {"id": 5, "name": "Eve Anderson", "email": "eve@example.com"}
    ],
    "isLoading": false,
    "userCount": 5
  }
}
```

### 카운터 화면 (Counter Screen)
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
    "count": 3
  }
}
```

---

## ✅ 테스트 완료 기준 (Test Completion Criteria)

모든 테스트 시나리오가 성공적으로 완료되면:

1. ✅ 싱글톤 BLoC (AuthBloc)이 앱 전체에서 올바르게 추적됨
2. ✅ 동적 BLoC (CounterBloc)의 생성/소멸이 올바르게 추적됨
3. ✅ 복잡한 데이터 구조 (UserListBloc)가 올바르게 직렬화됨
4. ✅ 여러 BLoC이 동시에 올바르게 추적됨
5. ✅ 모든 상태 변경이 실시간으로 반영됨
6. ✅ 앱 성능에 영향 없음

**결론**: `bloc_inspector_core` 패키지가 실제 프로젝트 환경에서 올바르게 작동함을 검증 완료!

---

## 📝 추가 테스트 아이디어 (Additional Test Ideas)

더 심화된 테스트를 원한다면:

1. **스트레스 테스트**: 빠르게 연속으로 버튼 클릭
2. **대용량 데이터**: User 리스트를 100개 이상으로 확장
3. **에러 처리**: 의도적으로 에러 상태 발생시키기
4. **Hot Reload**: 코드 변경 후 Hot Reload 시 BLoC 상태 유지 확인
5. **멀티 스크린**: 여러 화면을 동시에 열어 BLoC 추적 확인

---

**Happy Testing! 🎉**
