import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:vm_service/vm_service.dart';
import 'package:vm_service/vm_service_io.dart';

class BlocMcpServer {
  VmService? _vmService;
  bool _isConnected = false;

  File? _logFile;

  Future<void> start() async {
    // Initialize log file in temp directory with absolute path
    final logPath = r'C:\Users\ggams\AppData\Local\Temp\bloc_mcp_server.log';
    _logFile = File(logPath);
    await _logFile!.writeAsString(
      '[INFO] Server starting at ${DateTime.now()}\n',
    );

    stderr.writeln('[INFO] Server ready and listening for requests...');
    stderr.writeln('[INFO] Logging to: ${_logFile!.absolute.path}');

    await for (var line
        in stdin.transform(utf8.decoder).transform(const LineSplitter())) {
      try {
        await _log('[DEBUG] Received raw request: $line');
        stderr.writeln('[DEBUG] Received raw request: $line');

        final request = jsonDecode(line);
        await _log('[DEBUG] Parsed request: $request');
        stderr.writeln('[DEBUG] Parsed request: $request');

        final response = await _handleRequest(request);

        // Only send response if it's not empty (notifications return empty map)
        if (response.isNotEmpty) {
          await _log('[DEBUG] Sending response: ${jsonEncode(response)}');
          stderr.writeln('[DEBUG] Sending response: ${jsonEncode(response)}');
          stdout.writeln(jsonEncode(response));
        } else {
          await _log('[DEBUG] No response needed (notification)');
          stderr.writeln('[DEBUG] No response needed (notification)');
        }
      } catch (e, stackTrace) {
        final errorMsg =
            '[ERROR] Request error: $e\n[ERROR] Stack trace: $stackTrace';
        await _log(errorMsg);
        stderr.writeln(errorMsg);
      }
    }
  }

  Future<void> _log(String message) async {
    if (_logFile != null) {
      await _logFile!.writeAsString(
        '${DateTime.now()}: $message\n',
        mode: FileMode.append,
      );
    }
  }

  Future<Map<String, dynamic>> _handleRequest(
    Map<String, dynamic> request,
  ) async {
    final method = request['method'];
    final id = request['id'];
    final params = request['params'] as Map<String, dynamic>?;

    stderr.writeln('[DEBUG] Method: $method, ID: $id, Params: $params');

    if (method == 'initialize') {
      // Support the protocol version requested by the client
      final clientVersion =
          params?['protocolVersion'] as String? ?? '2024-11-05';
      return _response(id, {
        'protocolVersion': clientVersion,
        'capabilities': {
          'tools': {}, // 서버가 "도구(tools)" 기능을 지원함을 명시
        },
        'serverInfo': {'name': 'bloc-inspector', 'version': '1.0.0'},
      });
    }

    // Handle notifications (no response needed)
    if (method == 'notifications/initialized') {
      await _log('[INFO] Client initialized notification received');
      stderr.writeln('[INFO] Client initialized');
      // Notifications don't get responses - return empty map to skip response
      return {};
    }

    // AI가 사용 가능한 도구 목록을 요청할 때
    if (method == 'tools/list') {
      // params may contain optional 'cursor' for pagination
      // We don't implement pagination, so we ignore it
      return _response(id, {
        'tools': [
          {
            'name': 'connect',
            'description': 'Flutter 앱의 VM Service URI(ws://...)에 연결합니다.',
            'inputSchema': {
              'type': 'object',
              'properties': {
                'uri': {
                  'type': 'string',
                  'description': 'VM Service WebSocket URI',
                },
              },
              'required': ['uri'],
            },
          },
          {
            'name': 'list_blocs',
            'description': '현재 메모리에 활성화된 모든 BLoC 목록을 가져옵니다.',
            'inputSchema': {'type': 'object', 'properties': {}},
          },
          {
            'name': 'get_bloc_state',
            'description': '특정 BLoC의 현재 상태(State) 데이터를 가져옵니다.',
            'inputSchema': {
              'type': 'object',
              'properties': {
                'typeName': {
                  'type': 'string',
                  'description': 'BLoC 클래스 이름 (예: AuthBloc)',
                },
              },
              'required': ['typeName'],
            },
          },
          {
            'name': 'get_bloc_subscribers',
            'description': '특정 BLoC을 현재 구독(사용) 중인 위젯 목록을 가져옵니다.',
            'inputSchema': {
              'type': 'object',
              'properties': {
                'typeName': {
                  'type': 'string',
                  'description': 'BLoC 클래스 이름 (예: AuthBloc)',
                },
              },
              'required': ['typeName'],
            },
          },
          {
            'name': 'emit_event',
            'description': '특정 BLoC에 이벤트를 주입하여 상태 변화를 강제로 트리거합니다.',
            'inputSchema': {
              'type': 'object',
              'properties': {
                'typeName': {
                  'type': 'string',
                  'description': 'BLoC 클래스 이름 (예: AuthBloc)',
                },
                'eventTypeName': {
                  'type': 'string',
                  'description': '이벤트 타입 이름 (예: LoginRequested)',
                },
                'eventData': {
                  'type': 'object',
                  'description': '이벤트 데이터 (선택적, JSON 형식)',
                },
              },
              'required': ['typeName', 'eventTypeName'],
            },
          },
          {
            'name': 'watch_state',
            'description': '특정 BLoC의 상태 변화를 실시간으로 감시하기 시작합니다.',
            'inputSchema': {
              'type': 'object',
              'properties': {
                'typeName': {
                  'type': 'string',
                  'description': 'BLoC 클래스 이름 (예: AuthBloc)',
                },
              },
              'required': ['typeName'],
            },
          },
          {
            'name': 'unwatch_state',
            'description': '특정 BLoC의 상태 감시를 중지합니다.',
            'inputSchema': {
              'type': 'object',
              'properties': {
                'typeName': {
                  'type': 'string',
                  'description': 'BLoC 클래스 이름 (예: AuthBloc)',
                },
              },
              'required': ['typeName'],
            },
          },
          {
            'name': 'get_state_changes',
            'description': '감시 중인 BLoC의 버퍼에 쌓인 상태 변화 목록을 가져옵니다.',
            'inputSchema': {
              'type': 'object',
              'properties': {
                'typeName': {
                  'type': 'string',
                  'description': 'BLoC 클래스 이름 (예: AuthBloc)',
                },
              },
              'required': ['typeName'],
            },
          },
          {
            'name': 'get_event_history',
            'description': '특정 BLoC에 발생한 이벤트 히스토리를 시간순으로 조회합니다.',
            'inputSchema': {
              'type': 'object',
              'properties': {
                'typeName': {
                  'type': 'string',
                  'description': 'BLoC 클래스 이름 (예: AuthBloc)',
                },
              },
              'required': ['typeName'],
            },
          },
          {
            'name': 'check_rebuild_efficiency',
            'description': '특정 BLoC의 상태 변화에 따른 위젯 리빌드 효율성을 추적하기 시작합니다.',
            'inputSchema': {
              'type': 'object',
              'properties': {
                'typeName': {
                  'type': 'string',
                  'description': 'BLoC 클래스 이름 (예: AuthBloc)',
                },
              },
              'required': ['typeName'],
            },
          },
          {
            'name': 'get_rebuild_count',
            'description': '추적 중인 BLoC의 리빌드 횟수를 조회합니다.',
            'inputSchema': {
              'type': 'object',
              'properties': {
                'typeName': {
                  'type': 'string',
                  'description': 'BLoC 클래스 이름 (예: AuthBloc)',
                },
              },
              'required': ['typeName'],
            },
          },
        ],
        // Don't include nextCursor if we don't have more pages
      });
    }

    // AI가 실제 도구를 실행할 때
    if (method == 'tools/call') {
      if (params == null) {
        return _error(id, -32602, 'Invalid params: params is required');
      }

      final toolName = params['name'];
      final arguments = params['arguments'] as Map<String, dynamic>? ?? {};

      if (toolName == null) {
        return _error(id, -32602, 'Invalid params: name is required');
      }

      try {
        dynamic result;
        switch (toolName) {
          case 'connect':
            result = await _connectToApp(arguments['uri']);
            break;
          case 'list_blocs':
            result = await _listBlocs();
            break;
          case 'get_bloc_state':
            result = await _getBlocState(arguments['typeName']);
            break;
          case 'get_bloc_subscribers':
            result = await _getBlocSubscribers(arguments['typeName']);
            break;
          case 'emit_event':
            result = await _emitEvent(
              arguments['typeName'],
              arguments['eventTypeName'],
              arguments['eventData'],
            );
            break;
          case 'watch_state':
            result = await _watchState(arguments['typeName']);
            break;
          case 'unwatch_state':
            result = await _unwatchState(arguments['typeName']);
            break;
          case 'get_state_changes':
            result = await _getStateChanges(arguments['typeName']);
            break;
          case 'get_event_history':
            result = await _getEventHistory(arguments['typeName']);
            break;
          case 'check_rebuild_efficiency':
            result = await _checkRebuildEfficiency(arguments['typeName']);
            break;
          case 'get_rebuild_count':
            result = await _getRebuildCount(arguments['typeName']);
            break;
          default:
            return _error(id, -32601, 'Unknown tool: $toolName');
        }
        return _response(id, {
          'content': [
            {'type': 'text', 'text': jsonEncode(result)},
          ],
        });
      } catch (e) {
        return _error(id, -32603, e.toString());
      }
    }

    return _error(id, -32601, 'Method not found');
  }

  // --- 도움말 및 응답 유틸리티 ---
  Map<String, dynamic> _response(dynamic id, Map<String, dynamic> result) => {
    'jsonrpc': '2.0',
    'id': id,
    'result': result,
  };

  Map<String, dynamic> _error(dynamic id, int code, String message) => {
    'jsonrpc': '2.0',
    'id': id,
    'error': {'code': code, 'message': message},
  };

  // --- 기존 로직 (VM Service 통신) ---
  Future<Map<String, dynamic>> _connectToApp(String uri) async {
    _vmService = await vmServiceConnectUri(uri);
    _isConnected = true;
    return {'status': 'Connected successfully'};
  }

  Future<dynamic> _listBlocs() async {
    if (!_isConnected) throw 'Not connected. Call connect first.';
    final vm = await _vmService!.getVM();
    final response = await _vmService!.callServiceExtension(
      'ext.bloc.list',
      isolateId: vm.isolates!.first.id,
    );
    return response.json;
  }

  Future<dynamic> _getBlocState(String typeName) async {
    if (!_isConnected) throw 'Not connected. Call connect first.';
    final vm = await _vmService!.getVM();
    final response = await _vmService!.callServiceExtension(
      'ext.bloc.getState',
      isolateId: vm.isolates!.first.id,
      args: {'typeName': typeName},
    );
    return response.json;
  }

  Future<dynamic> _getBlocSubscribers(String typeName) async {
    if (!_isConnected) throw 'Not connected. Call connect first.';
    final vm = await _vmService!.getVM();
    final response = await _vmService!.callServiceExtension(
      'ext.bloc.getSubscribers',
      isolateId: vm.isolates!.first.id,
      args: {'typeName': typeName},
    );
    return response.json;
  }

  Future<dynamic> _emitEvent(
    String typeName,
    String eventTypeName,
    Map<String, dynamic>? eventData,
  ) async {
    if (!_isConnected) throw 'Not connected. Call connect first.';
    final vm = await _vmService!.getVM();

    final args = {'typeName': typeName, 'eventTypeName': eventTypeName};

    // eventData가 있으면 JSON 문자열로 인코딩하여 전달
    if (eventData != null) {
      args['eventData'] = jsonEncode(eventData);
    }

    final response = await _vmService!.callServiceExtension(
      'ext.bloc.emitEvent',
      isolateId: vm.isolates!.first.id,
      args: args,
    );
    return response.json;
  }

  Future<dynamic> _watchState(String typeName) async {
    if (!_isConnected) throw 'Not connected. Call connect first.';
    final vm = await _vmService!.getVM();
    final response = await _vmService!.callServiceExtension(
      'ext.bloc.watchState',
      isolateId: vm.isolates!.first.id,
      args: {'typeName': typeName},
    );
    return response.json;
  }

  Future<dynamic> _unwatchState(String typeName) async {
    if (!_isConnected) throw 'Not connected. Call connect first.';
    final vm = await _vmService!.getVM();
    final response = await _vmService!.callServiceExtension(
      'ext.bloc.unwatchState',
      isolateId: vm.isolates!.first.id,
      args: {'typeName': typeName},
    );
    return response.json;
  }

  Future<dynamic> _getStateChanges(String typeName) async {
    if (!_isConnected) throw 'Not connected. Call connect first.';
    final vm = await _vmService!.getVM();
    final response = await _vmService!.callServiceExtension(
      'ext.bloc.getStateChanges',
      isolateId: vm.isolates!.first.id,
      args: {'typeName': typeName},
    );
    return response.json;
  }

  Future<dynamic> _getEventHistory(String typeName) async {
    if (!_isConnected) throw 'Not connected. Call connect first.';
    final vm = await _vmService!.getVM();
    final response = await _vmService!.callServiceExtension(
      'ext.bloc.getEventHistory',
      isolateId: vm.isolates!.first.id,
      args: {'typeName': typeName},
    );
    return response.json;
  }

  Future<dynamic> _checkRebuildEfficiency(String typeName) async {
    if (!_isConnected) throw 'Not connected. Call connect first.';
    final vm = await _vmService!.getVM();
    final response = await _vmService!.callServiceExtension(
      'ext.bloc.checkRebuildEfficiency',
      isolateId: vm.isolates!.first.id,
      args: {'typeName': typeName},
    );
    return response.json;
  }

  Future<dynamic> _getRebuildCount(String typeName) async {
    if (!_isConnected) throw 'Not connected. Call connect first.';
    final vm = await _vmService!.getVM();
    final response = await _vmService!.callServiceExtension(
      'ext.bloc.getRebuildCount',
      isolateId: vm.isolates!.first.id,
      args: {'typeName': typeName},
    );
    return response.json;
  }
}
