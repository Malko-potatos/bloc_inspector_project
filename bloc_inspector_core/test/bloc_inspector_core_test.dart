import 'package:flutter_test/flutter_test.dart';

import 'package:bloc_inspector_core/bloc_inspector_core.dart';

void main() {
  test('BlocInspector initialization', () {
    BlocInspector.initialize(registerExtensions: false);
  });
}
