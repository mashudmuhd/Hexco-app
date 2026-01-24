part of 'messaging_bloc_bloc.dart';

abstract class MessagingEvent extends Equatable {
  const MessagingEvent();

  @override
  List<Object> get props => [];
}

class SendMessageEvent extends MessagingEvent {
  final String receiverId;
  final String content;

  const SendMessageEvent({
    required this.receiverId,
    required this.content,
  });

  @override
  List<Object> get props => [receiverId, content];
}

class LoadMessagesEvent extends MessagingEvent {
  final String otherUserId;

  const LoadMessagesEvent({required this.otherUserId});

  @override
  List<Object> get props => [otherUserId];
}

class LoadConversationsEvent extends MessagingEvent {}

class ResetMessagingEvent extends MessagingEvent {}
