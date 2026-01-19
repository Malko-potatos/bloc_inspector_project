import 'dart:io';
import 'package:bloc_inspector_mcp/bloc_inspector_mcp.dart';

void main(List<String> args) async {
  stderr.writeln('[INFO] BLoC MCP Server starting...');
  final server = BlocMcpServer();
  await server.start();
}
