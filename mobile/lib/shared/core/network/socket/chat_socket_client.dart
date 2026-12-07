// lib/apps/web_admin/features/chat/data/socket/chat_socket_client.dart
import 'dart:async';
// ignore: library_prefixes
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:greenyapp/apps/web_admin/features/chat/data/models/chat_message.dart';

class ChatSocketEvent {
  final String userId;
  final ChatMessage message;

  ChatSocketEvent({required this.userId, required this.message});
}

class ChatSocketClient {
  final String baseUrl;
  final Future<String?> Function() accessTokenProvider;

  IO.Socket? _socket;
  bool _connecting = false;

  final _eventsCtrl = StreamController<ChatSocketEvent>.broadcast();
  Stream<ChatSocketEvent> get events => _eventsCtrl.stream;

  ChatSocketClient({required this.baseUrl, required this.accessTokenProvider});

  Future<void> connect() async {
    if (_socket != null && _connecting) return;
    _connecting = true;

    final token = await accessTokenProvider();

    final socket = IO.io(
      baseUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .enableForceNew()
          .setAuth({'token': token})
          .setExtraHeaders({'Authorization': 'Bearer $token'})
          .build(),
    );

    socket.on('connect', (_) {
      print('chat socket connected');
    });

    socket.on('disconnect', (reason) {
      print('chat socket disconnected: $reason');
    });

    socket.on('connect_error', (err) {
      print('chat socket connect_error: $err');
    });

    // Listen for backend events
    socket.on('chat:new_message', (data) {
      try {
        if (data is Map) {
          final userId = data['userId']?.toString();
          final msgRaw = data['message'];

          if (userId != null && msgRaw is Map) {
            final msg = ChatMessage.fromJson(Map<String, dynamic>.from(msgRaw));
            _eventsCtrl.add(ChatSocketEvent(userId: userId, message: msg));
          }
        }
      } catch (e) {
        print('chat socket parse error: $e');
      }
    });

    socket.connect();
    _socket = socket;
    _connecting = false;
  }

  void dispose() {
    _socket?.dispose();
    _socket = null;
    _eventsCtrl.close();
  }
}
