import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hexco_app/src/chat/domain/entities/message_entity.dart';
import 'package:hexco_app/src/chat/domain/entities/conversation_entity.dart';
import 'package:hexco_app/src/chat/domain/usecases/get_conversation_usecase.dart';
import 'package:hexco_app/src/chat/domain/usecases/get_message_usecase.dart';
import 'package:hexco_app/src/chat/domain/usecases/messaging_usecase.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

part 'messaging_bloc_event.dart';
part 'messaging_bloc_state.dart';

class MessagingBloc extends HydratedBloc<MessagingEvent, MessagingState> {
  final SendMessageUseCase sendMessage;
  final GetMessagesUseCase getMessages;
  final GetConversationsUseCase getConversations;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  MessagingBloc(
      {required this.sendMessage,
      required this.getMessages,
      required this.getConversations})
      : super(const MessagingInitial()) {
    on<SendMessageEvent>(_onSendMessage);
    on<LoadMessagesEvent>(_onLoadMessages);
    on<LoadConversationsEvent>(_onLoadConversations);
    on<ResetMessagingEvent>((event, emit) => emit(const MessagingInitial()));
  }

  @override
  MessagingState? fromJson(Map<String, dynamic> json) {
    try {
      final conversations = (json['conversations'] as List?)
          ?.map((e) => ConversationEntity.fromMap(e as Map<String, dynamic>))
          .toList();
      return MessagingState(conversations: conversations ?? []);
    } catch (_) {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(MessagingState state) {
    return {
      'conversations': state.conversations.map((e) => e.toMap()).toList(),
    };
  }

  String _getConversationId(String userId1, String userId2) {
    final ids = [userId1, userId2]..sort();
    return ids.join('_');
  }

  Future<void> _onLoadConversations(
    LoadConversationsEvent event,
    Emitter<MessagingState> emit,
  ) async {
    if (state.conversations.isEmpty) {
      emit(state.copyWith(isLoading: true));
    }

    try {
      final result = await getConversations.call(params: const NoParams());
      await result.fold(
        (failure) async => emit(state.copyWith(
          error: failure.message,
          isLoading: false,
        )),
        (stream) async {
          await emit.forEach<List<ConversationEntity>>(
            stream,
            onData: (conversations) => state.copyWith(
              conversations: conversations,
              isLoading: false,
              error: null,
            ),
            onError: (e, _) => state.copyWith(
              error: e.toString(),
              isLoading: false,
            ),
          );
        },
      );
    } catch (e) {
      emit(state.copyWith(
        error: 'Failed to load conversations: $e',
        isLoading: false,
      ));
    }
  }

  Future<void> _onSendMessage(
    SendMessageEvent event,
    Emitter<MessagingState> emit,
  ) async {
    try {
      final message = MessageEntity(
        id: _firestore.collection('messages').doc().id,
        senderId: _auth.currentUser!.uid,
        receiverId: event.receiverId,
        content: event.content,
        timestamp: DateTime.now(),
        status: 'sent',
      );

      final result = await sendMessage(params: message);
      result.fold(
        (failure) {
          print('Error sending message: ${failure.message}');
        },
        (_) {
          // Success! Stream will pick it up
        },
      );
    } catch (e) {
      print('Exception sending message: $e');
    }
  }

  Future<void> _onLoadMessages(
    LoadMessagesEvent event,
    Emitter<MessagingState> emit,
  ) async {
    // Reset messages when switching chat to avoid showing old ones
    emit(state.copyWith(messages: []));

    if (state.messages.isEmpty) {
      emit(state.copyWith(isLoading: true));
    }

    try {
      final currentUserId = FirebaseAuth.instance.currentUser?.uid;
      if (currentUserId == null) {
        emit(state.copyWith(error: 'User not authenticated', isLoading: false));
        return;
      }

      final conversationId =
          _getConversationId(currentUserId, event.otherUserId);

      _firestore.collection('conversations').doc(conversationId).update({
        'unreadCount_$currentUserId': 0,
      }).catchError((e) => print('Error marking as read: $e'));

      final result = await getMessages.call(
          params: GetMessagesParams(
        otherUserId: event.otherUserId,
      ));

      await result.fold(
        (failure) async => emit(state.copyWith(
          error: failure.message,
          isLoading: false,
        )),
        (messageStream) async {
          await emit.forEach<List<MessageEntity>>(
            messageStream,
            onData: (messages) => state.copyWith(
              messages: messages,
              isLoading: false,
              error: null,
            ),
            onError: (e, _) => state.copyWith(
              error: e.toString(),
              isLoading: false,
            ),
          );
        },
      );
    } catch (e) {
      emit(state.copyWith(
        error: 'Failed to load messages: ${e.toString()}',
        isLoading: false,
      ));
    }
  }
}
