import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hexco_app/common/failure.dart';
import 'package:hexco_app/src/chat/domain/entities/message_entity.dart';
import 'package:hexco_app/src/chat/domain/entities/conversation_entity.dart';
import 'package:hexco_app/src/chat/domain/usecases/get_conversation_usecase.dart';
import 'package:hexco_app/src/chat/domain/usecases/get_message_usecase.dart';
import 'package:hexco_app/src/chat/domain/usecases/messaging_usecase.dart';

part 'messaging_bloc_event.dart';
part 'messaging_bloc_state.dart';

class MessagingBloc extends Bloc<MessagingEvent, MessagingState> {
  final SendMessageUseCase sendMessage;
  final GetMessagesUseCase getMessages;
  final GetConversationsUseCase getConversations;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  MessagingBloc(
      {required this.sendMessage,
      required this.getMessages,
      required this.getConversations})
      : super(MessagingInitial()) {
    on<SendMessageEvent>(_onSendMessage);
    on<LoadMessagesEvent>(_onLoadMessages);
    on<LoadConversationsEvent>(_onLoadConversations);
  }

  String _getConversationId(String userId1, String userId2) {
    final ids = [userId1, userId2]..sort();
    return ids.join('_');
  }

  Future<void> _onLoadConversations(
    LoadConversationsEvent event,
    Emitter<MessagingState> emit,
  ) async {
    emit(MessagingLoading());
    try {
      final result = await getConversations.call(params: const NoParams());
      result.fold(
        (failure) => emit(MessagingError(failure.message)),
        (stream) => emit(ConversationsLoadedStream(stream)),
      );
    } catch (e) {
      emit(MessagingError('Failed to load conversations: $e'));
    }
  }

  Future<void> _onSendMessage(
    SendMessageEvent event,
    Emitter<MessagingState> emit,
  ) async {
    // We do NOT emit Loading or MessageSent here.
    // Emitting a new state would replace 'MessagesLoadedStream', causing the UI to go blank.
    // The Firestore stream will automatically pick up the new message and update the UI.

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
          // Ideally we would emit an error state here, but that would also hide the list.
          // For now, we log it. A better approach would be to have a separate 'actionStatus' stream or use a 'SideEffect' pattern.
          print('Error sending message: ${failure.message}');
        },
        (_) {
          // Success! Do nothing. The stream will update.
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
    emit(MessagingLoading());

    try {
      print(
          'DEBUG: _onLoadMessages called for otherUser: ${event.otherUserId}');

      final currentUserId = FirebaseAuth.instance.currentUser?.uid;
      if (currentUserId == null) {
        print('DEBUG: User not authenticated');
        emit(const MessagingError('User not authenticated'));
        return;
      }

      // Mark as read
      final conversationId =
          _getConversationId(currentUserId, event.otherUserId);
      print('DEBUG: Generated conversationId: $conversationId');

      _firestore.collection('conversations').doc(conversationId).update({
        'unreadCount_$currentUserId': 0,
      }).catchError((e) => print('Error marking as read: $e'));

      final result = await getMessages.call(
          params: GetMessagesParams(
        otherUserId: event.otherUserId,
      ));

      result.fold(
        (failure) {
          emit(MessagingError(failure.message));
        },
        (messageStream) {
          // Instead of using emit.forEach(), directly emit the stream
          emit(MessagesLoadedStream(messageStream));
        },
      );
    } catch (e) {
      emit(MessagingError('Failed to load messages: ${e.toString()}'));
    }
  }
}
