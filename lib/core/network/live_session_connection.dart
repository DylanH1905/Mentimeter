import 'dart:async';

import 'package:mentimeter/core/configs/environment.dart';
import 'package:mentimeter/core/storage/token_storage.dart';
import 'package:signalr_netcore/signalr_client.dart';

/// SignalR subscription for one live session. Events invalidate the local
/// session snapshot; REST remains the source of truth for reconnect recovery.
class LiveSessionConnection {
  LiveSessionConnection({required this.onChanged, this.onReaction});

  final Future<void> Function() onChanged;
  final void Function(String reaction)? onReaction;
  HubConnection? _connection;
  String? _pin;
  bool _disposed = false;
  Timer? _retryTimer;

  Future<void> connect(String pin) async {
    if (_disposed || pin.isEmpty) return;
    if (_connection != null && _pin == pin) return;
    await disconnect();
    _pin = pin;

    final apiUri = Uri.parse(Environment.instance.baseUrl);
    final hubUri = apiUri.replace(
      path: apiUri.path.replaceFirst(RegExp(r'/api/?$'), '/liveHub'),
    );
    final connection = HubConnectionBuilder()
        .withUrl(
          hubUri.toString(),
          options: HttpConnectionOptions(
            accessTokenFactory: () async =>
                await TokenStorage().getToken() ?? '',
          ),
        )
        .withAutomaticReconnect(retryDelays: [2000, 5000, 10000, 20000])
        .build();
    _connection = connection;
    connection.on('SessionChanged', (_) async {
      if (!_disposed) await onChanged();
    });
    connection.on('Reaction', (arguments) {
      if (_disposed || arguments == null || arguments.isEmpty) return;
      final reaction = arguments.first;
      if (reaction is String) onReaction?.call(reaction);
    });
    connection.onreconnected(({connectionId}) async {
      if (_disposed) return;
      try {
        await _join(connection, pin);
        await onChanged();
      } catch (_) {
        _scheduleReconnect(pin);
      }
    });
    connection.onclose(({error}) {
      if (!_disposed) _scheduleReconnect(pin);
    });
    try {
      await connection.start();
      if (_disposed || !identical(_connection, connection)) {
        await connection.stop();
        return;
      }
      await _join(connection, pin);
      await onChanged();
    } catch (_) {
      if (identical(_connection, connection)) {
        _connection = null;
        await connection.stop();
      }
      _scheduleReconnect(pin);
    }
  }

  void _scheduleReconnect(String pin) {
    if (_disposed || _pin != pin || _retryTimer?.isActive == true) return;
    _retryTimer = Timer(const Duration(seconds: 5), () {
      if (!_disposed && _pin == pin) connect(pin);
    });
  }

  Future<void> _join(HubConnection connection, String pin) async {
    await connection.invoke('JoinSession', args: [pin]);
  }

  Future<void> disconnect() async {
    _retryTimer?.cancel();
    _retryTimer = null;
    final connection = _connection;
    _connection = null;
    _pin = null;
    if (connection != null) await connection.stop();
  }

  Future<void> dispose() async {
    _disposed = true;
    await disconnect();
  }
}
