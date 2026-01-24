part of 'messaging_bloc_bloc.dart';

class MessagingState extends Equatable {
  final List<MessageEntity> messages;
  final List<ConversationEntity> conversations;
  final bool isLoading;
  final String? error;

  const MessagingState({
    this.messages = const [],
    this.conversations = const [],
    this.isLoading = false,
    this.error,
  });

  MessagingState copyWith({
    List<MessageEntity>? messages,
    List<ConversationEntity>? conversations,
    bool? isLoading,
    String? error,
  }) {
    return MessagingState(
      messages: messages ?? this.messages,
      conversations: conversations ?? this.conversations,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [messages, conversations, isLoading, error];
}

class MessagingInitial extends MessagingState {
  const MessagingInitial();
}
