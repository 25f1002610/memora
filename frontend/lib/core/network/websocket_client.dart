import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class WebSocketClient {
  WebSocketChannel? _channel;
  final StreamController<Map<String, dynamic>> _controller = StreamController<Map<String, dynamic>>.broadcast();
  bool _isConnected = false;
  Timer? _reconnectTimer;
  String? _token;

  Stream<Map<String, dynamic>> get stream => _controller.stream;
  bool get isConnected => _isConnected;

  void connect(String token) {
    if (_isConnected && _token == token) return;
    
    _token = token;
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    
    final uri = Uri.parse('ws://127.0.0.1:8000/api/v1/ws/$token');
    print('Connecting to WebSocket: $uri');
    
    try {
      _channel = WebSocketChannel.connect(uri);
      _isConnected = true;
      
      _channel!.stream.listen(
        (message) {
          try {
            final data = jsonDecode(message as String) as Map<String, dynamic>;
            _controller.add(data);
          } catch (e) {
            print('Error parsing WebSocket message: $e');
          }
        },
        onDone: () {
          print('WebSocket connection closed.');
          _isConnected = false;
          _scheduleReconnect();
        },
        onError: (error) {
          print('WebSocket connection error: $error');
          _isConnected = false;
          _scheduleReconnect();
        },
      );
    } catch (e) {
      print('WebSocket failed to connect: $e');
      _isConnected = false;
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_token == null) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      print('Attempting to reconnect to WebSocket...');
      if (_token != null) {
        connect(_token!);
      }
    });
  }

  void disconnect() {
    print('Disconnecting WebSocket...');
    _token = null;
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _isConnected = false;
  }
}

final webSocketClientProvider = Provider<WebSocketClient>((ref) {
  final client = WebSocketClient();
  ref.onDispose(() {
    client.disconnect();
  });
  return client;
});

final webSocketStreamProvider = StreamProvider<Map<String, dynamic>>((ref) {
  final client = ref.watch(webSocketClientProvider);
  return client.stream;
});
