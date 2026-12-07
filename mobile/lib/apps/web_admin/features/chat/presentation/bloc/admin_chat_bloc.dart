import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:greenyapp/apps/web_admin/features/chat/data/models/admin_conversation_overview.dart';
import 'package:greenyapp/shared/core/network/socket/chat_socket_client.dart';
import 'package:meta/meta.dart';

import 'package:greenyapp/apps/web_admin/features/chat/data/models/chat_message.dart';
import 'package:greenyapp/apps/web_admin/features/chat/domain/repositories/admin_chat_repository.dart';
import 'package:greenyapp/apps/web_admin/features/users/data/models/admin_user.dart';
import 'package:greenyapp/apps/web_admin/features/users/domain/repositories/admin_user_repository.dart';

part 'admin_chat_event.dart';
part 'admin_chat_state.dart';

class AdminChatBloc extends Bloc<AdminChatEvent, AdminChatState> {
  final AdminChatRepository _chatRepo;
  final AdminUserRepository _userRepo;
  final ChatSocketClient _socketClient;

  StreamSubscription? _socketSub;

  AdminChatBloc(this._chatRepo, this._userRepo, this._socketClient)
    : super(const AdminChatState()) {
    on<AdminChatStarted>(_onStarted);
    on<AdminChatUserSelected>(_onUserSelected);
    on<AdminChatMessageSent>(_onMessageSent);
    on<AdminChatMessageReceived>(_onSocketMessage);
  }

  @override
  Future<void> close() async {
    await _socketSub?.cancel();
    _socketClient.dispose();
    return super.close();
  }

  //load users and socket messages
  Future<void> _onStarted(
    AdminChatStarted event,
    Emitter<AdminChatState> emit,
  ) async {
    emit(state.copyWith(loadingUsers: true, error: null));

    try {
      //load all users
      final users = await _userRepo.getAllUsers();
      //load conversations overview
      final conversations = await _chatRepo.getConversationsOverview();
      //autoselect the first user
      AdminUser? first = users.isEmpty ? null : users.first;

      emit(
        state.copyWith(
          loadingUsers: false,
          users: users,
          conversations: conversations,
          selectedUserId: first?.id,
        ),
      );

      //if we have at least one user then load his messages
      if (first != null) {
        await _loadMessagesForUser(first.id, emit);
      }
      //setup for socket listener
      await _socketClient.connect();
      _socketSub ??= _socketClient.events.listen((evt) {
        add(AdminChatMessageReceived(evt.userId, evt.message));
      });
    } catch (e) {
      emit(state.copyWith(loadingUsers: false, error: e.toString()));
    }
  }

  //change selected user
  Future<void> _onUserSelected(
    AdminChatUserSelected event,
    Emitter<AdminChatState> emit,
  ) async {
    if (event.userId == state.selectedUserId) return;

    emit(
      state.copyWith(
        selectedUserId: event.userId,
        loadingMessages: true,
        messages: const [],
        error: null,
      ),
    );

    await _loadMessagesForUser(event.userId, emit);
  }

  // load messages with rest
  Future<void> _loadMessagesForUser(
    String userId,
    Emitter<AdminChatState> emit,
  ) async {
    try {
      final result = await _chatRepo.getMessagesForUser(userId);
      //mirror the unread messages to 0
      final updatedConversations = _setUnreadToZeroForUser(
        state.conversations,
        userId,
      );
      emit(
        state.copyWith(
          loadingMessages: false,
          messages: result.messages,
          retentionDays: result.retentionDays,
          conversations: updatedConversations,
          daysRemaining: result.daysRemaining,
        ),
      );
    } catch (e) {
      emit(state.copyWith(loadingMessages: false, error: e.toString()));
    }
  }

  // send admin msg with rest
  Future<void> _onMessageSent(
    AdminChatMessageSent event,
    Emitter<AdminChatState> emit,
  ) async {
    final userId = state.selectedUserId;
    if (userId == null) return;

    final trimmed = event.text.trim();
    if (trimmed.isEmpty) return;

    emit(state.copyWith(sending: true, error: null));

    try {
      final msg = await _chatRepo.sendAdminMessage(
        userId: userId,
        text: trimmed,
      );

      final updatedConversations = _upsertConversationForMessage(
        state.conversations,
        userId,
        msg,
        increaseUnread: false,
      );

      emit(state.copyWith(sending: false, conversations: updatedConversations));
    } catch (e) {
      emit(state.copyWith(sending: false, error: e.toString()));
    }
  }

  // handle new messages from socket
  void _onSocketMessage(
    AdminChatMessageReceived event,
    Emitter<AdminChatState> emit,
  ) async {
    final msg = event.message;
    final userId = event.userId;

    final bool isFromUser = msg.senderRole == 'user';
    final bool isSelected = userId == state.selectedUserId;

    //update sidebar overview
    final updatedConversations = _upsertConversationForMessage(
      state.conversations,
      userId,
      msg,
      increaseUnread: isFromUser && !isSelected,
    );

    //if the message is from the selected user then add it to the chat
    if (isSelected) {
      final alreadyExists = state.messages.any((m) => m.id == msg.id);
      if (alreadyExists) {
        emit(state.copyWith(conversations: updatedConversations));
        return;
      }
      final updatedMessages = List<ChatMessage>.from(state.messages)..add(msg);
      emit(
        state.copyWith(
          messages: updatedMessages,
          conversations: updatedConversations,
        ),
      );
      if (isFromUser) {
        try {
          await _chatRepo.markConversationAsRead(userId);
        } catch (_) {}
      }
    } else {
      emit(state.copyWith(conversations: updatedConversations));
    }
  }

  //------------------------HELPERS------------------------//

  //set the the unread msgs to 0
  List<AdminConversationOverview> _setUnreadToZeroForUser(
    List<AdminConversationOverview> current,
    String userId,
  ) {
    final list = List<AdminConversationOverview>.from(current);
    final index = list.indexWhere((c) => c.userId == userId);
    if (index == -1) return current;

    final conv = list[index];
    list[index] = AdminConversationOverview(
      userId: conv.userId,
      unreadForAdmin: 0,
      lastMessageText: conv.lastMessageText,
      lastMessageAt: conv.lastMessageAt,
      lastMessageSenderRole: conv.lastMessageSenderRole,
    );
    return list;
  }

  List<AdminConversationOverview> _upsertConversationForMessage(
    List<AdminConversationOverview> current,
    String userId,
    ChatMessage msg, {
    required bool increaseUnread,
  }) {
    final list = List<AdminConversationOverview>.from(current);
    final index = list.indexWhere((c) => c.userId == userId);

    int unread = 0;

    if (index != -1) unread = list[index].unreadForAdmin;

    if (increaseUnread) unread++;

    final updated = AdminConversationOverview(
      userId: userId,
      unreadForAdmin: unread,
      lastMessageText: msg.text,
      lastMessageAt: msg.createdAt,
      lastMessageSenderRole: msg.senderRole,
    );

    if (index == -1) {
      list.add(updated);
    } else {
      list[index] = updated;
    }
    return list;
  }
}
