import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:greenyapp/apps/mobile_user/features/user_chat/data/models/chat_message.dart';
import 'package:greenyapp/apps/mobile_user/features/user_chat/data/socket/user_chat_socket_client.dart';
import 'package:greenyapp/apps/mobile_user/features/user_chat/domain/repositories/user_chat_repo.dart';

part 'user_chat_event.dart';
part 'user_chat_state.dart';

class UserChatBloc extends Bloc<UserChatEvent, UserChatState> {
  final UserChatRepository _repo;
  final UserChatSocketClient _socket;

  StreamSubscription<ChatMessage>? _socketSub;
  bool _socketInitialized = false;

  UserChatBloc(this._repo, this._socket) : super(const UserChatState()) {
    on<UserChatStarted>(_onStarted);
    on<UserChatRefreshed>(_onRefreshed);
    on<UserChatMessageSent>(_onMessageSent);
    on<UserChatMessageReceived>(_onMessageReceived);
  }

  Future<void> _onStarted(
    UserChatStarted event,
    Emitter<UserChatState> emit,
  ) async {
    await _loadConversation(emit, showLoading: true);
    _ensureSocket();
  }

  Future<void> _onRefreshed(
    UserChatRefreshed event,
    Emitter<UserChatState> emit,
  ) async {
    await _loadConversation(emit, showLoading: false);
  }

  Future<void> _loadConversation(
    Emitter<UserChatState> emit, {
    required bool showLoading,
  }) async {
    if (showLoading) {
      emit(state.copyWith(loading: true, error: null));
    } else {
      emit(state.copyWith(error: null));
    }
    try {
      final result = await _repo.fetchConversation();
      emit(
        state.copyWith(
          loading: false,
          messages: result.messages,
          retentionDays: result.retentionDays,
          remainingDays: result.remainingDays,
        ),
      );
      try {
        await _repo.markConversationAsRead();
      } catch (e) {
        //
      }
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  void _ensureSocket() {
    if (_socketInitialized) return;
    _socketInitialized = true;

    _socket.connect();
    _socketSub = _socket.messages.listen((ChatMessage msg) {
      add(UserChatMessageReceived(msg));
    });
  }

  Future<void> _onMessageSent(
    UserChatMessageSent event,
    Emitter<UserChatState> emit,
  ) async {
    final text = event.text.trim();
    if (text.isEmpty) {
      return;
    }
    emit(state.copyWith(sending: true, error: null));
    try {
      final ChatMessage msg = await _repo.sendMessage(text);
      final updatedMessages = List<ChatMessage>.from(state.messages)..add(msg);
      emit(state.copyWith(sending: false, messages: updatedMessages));
    } catch (e) {
      emit(state.copyWith(sending: false, error: e.toString()));
    }
  }

  void _onMessageReceived(
    UserChatMessageReceived event,
    Emitter<UserChatState> emit,
  ) {
    final updated = List<ChatMessage>.from(state.messages)..add(event.message);
    emit(state.copyWith(messages: updated));
  }

  @override
  Future<void> close() {
    _socketSub?.cancel();
    _socket.disconnect();
    return super.close();
  }
}
