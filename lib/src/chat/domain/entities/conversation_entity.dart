class ConversationEntity {
  final String id;
  final List<String> participants;
  final String lastMessage;
  final DateTime lastTimestamp;
  final String lastMessageSender;
  final int unreadCount;
  final String? otherUserName;
  final String? otherUserProfilePic;

  ConversationEntity({
    required this.id,
    required this.participants,
    required this.lastMessage,
    required this.lastTimestamp,
    required this.lastMessageSender,
    required this.unreadCount,
    this.otherUserName,
    this.otherUserProfilePic,
  });
}
