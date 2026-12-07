import 'dart:async';

import 'package:greenyapp/apps/mobile_user/features/user_chat/data/models/chat_message.dart';
// ignore: library_prefixes
import 'package:socket_io_client/socket_io_client.dart' as IO;

class UserChatSocketClient {
  final String baseUrl;
  final Future<String?> Function() accessTokenProvider;

  IO.Socket? _socket;
  bool _connecting = false;

  final _messagesCtrl = StreamController<ChatMessage>.broadcast();
  Stream<ChatMessage> get messages => _messagesCtrl.stream;
  UserChatSocketClient({
    required this.baseUrl,
    required this.accessTokenProvider,
  });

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
      print('🔌 user chat socket connected');
    });

    socket.on('disconnect', (reason) {
      print('🔌 user chat socket disconnected: $reason');
    });

    socket.on('connect_error', (err) {
      print('⚠️ user chat socket connect_error: $err');
    });

    // Listen for backend events
    socket.on('chat:new_message', (data) {
      try {
        print('📩 user chat socket raw data: $data');

        if (data is Map) {
          final msgRaw = data['message'];

          if (msgRaw is Map) {
            final msg = ChatMessage.fromJson(Map<String, dynamic>.from(msgRaw));
            _messagesCtrl.add(msg);
          }
        }
      } catch (e) {
        print('⚠️ user chat socket parse error: $e');
      }
    });

    socket.connect();
    _socket = socket;
    _connecting = false;
  }

  void disconnect() {
    _socket?.disconnect();
  }

  void dispose() {
    _socket?.dispose();
    _socket = null;
    _messagesCtrl.close();
  }
}
