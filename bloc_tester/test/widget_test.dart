// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:bloc_tester/main.dart';

void main() {
  testWidgets('App loads with correct title', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const BlocInspectorTestApp());

    // Verify that the app bar title is correct
    expect(find.text('Bloc Inspector Test Lab'), findsOneWidget);

    // Verify that the main sections are present
    expect(find.text('AuthBloc (Singleton)'), findsOneWidget);
    expect(find.text('UserListBloc (Complex Data)'), findsOneWidget);
    expect(find.text('Lifecycle Testing'), findsOneWidget);
  });
}
