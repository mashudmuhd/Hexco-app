part of 'messaging_bloc_bloc.dart';

abstract class MessagingState extends Equatable {
  const MessagingState();

  @override
  List<Object> get props => [];
}

class MessagingInitial extends MessagingState {}

class MessagingLoading extends MessagingState {}

class MessagesLoaded extends MessagingState {
  final List<MessageEntity> messages;

  const MessagesLoaded(this.messages);

  @override
  List<Object> get props => [messages];
}

class MessagesLoadedStream extends MessagingState {
  final Stream<List<MessageEntity>> messagesStream;
  const MessagesLoadedStream(this.messagesStream);

  @override
  List<Object> get props => [messagesStream];
}

class MessageSent extends MessagingState {}

class MessagingError extends MessagingState {
  final String message;

  const MessagingError(this.message);

  @override
  List<Object> get props => [message];
}

class ConversationsLoadedStream extends MessagingState {
  final Stream<List<ConversationEntity>> conversationsStream;
  const ConversationsLoadedStream(this.conversationsStream);

  @override
  List<Object> get props => [conversationsStream];
}
