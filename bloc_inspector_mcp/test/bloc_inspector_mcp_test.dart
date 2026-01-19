import 'package:bloc_inspector_mcp/bloc_inspector_mcp.dart';
import 'package:test/test.dart';

void main() {
  test('server definition', () {
    final server = BlocMcpServer();
    expect(server, isNotNull);
  });
}
