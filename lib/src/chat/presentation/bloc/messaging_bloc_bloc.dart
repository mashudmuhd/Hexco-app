import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hexco_app/common/failure.dart';
import 'package:hexco_app/src/chat/domain/entities/message_entity.dart';
import 'package:hexco_app/src/chat/domain/usecases/get_conversation_usecase.dart';
import 'package:hexco_app/src/chat/domain/usecases/get_message_usecase.dart';
import 'package:hexco_app/src/chat/domain/usecases/messaging_usecase.dart';

part 'messaging_bloc_event.dart';
part 'messaging_bloc_state.dart';

class MessagingBloc extends Bloc<MessagingEvent, MessagingState> {
  final SendMessageUseCase sendMessage;
  final GetMessagesUseCase getMessages;
  // final GetConversationsUseCase getConversations;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  MessagingBloc({
    required this.sendMessage,
    required this.getMessages,
    // required this.getConversations
  }) : super(MessagingInitial()) {
    on<SendMessageEvent>(_onSendMessage);
    on<LoadMessagesEvent>(_onLoadMessages);
  }

  Future<void> _onSendMessage(
    SendMessageEvent event,
    Emitter<MessagingState> emit,
  ) async {
    emit(MessagingLoading());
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
        (failure) => emit(MessagingError(failure.message)),
        (_) => emit(MessageSent()),
      );
    } catch (e) {
      emit(MessagingError('Failed to send message: $e'));
    }
  }

  Future<void> _onLoadMessages(
    LoadMessagesEvent event,
    Emitter<MessagingState> emit,
  ) async {
    emit(MessagingLoading());

    try {
      final currentUserId = FirebaseAuth.instance.currentUser?.uid;
      if (currentUserId == null) {
        emit(const MessagingError('User not authenticated'));
        return;
      }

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
