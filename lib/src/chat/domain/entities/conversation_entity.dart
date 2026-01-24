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

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'participants': participants,
      'lastMessage': lastMessage,
      'lastTimestamp': lastTimestamp.toIso8601String(),
      'lastMessageSender': lastMessageSender,
      'unreadCount': unreadCount,
      'otherUserName': otherUserName,
      'otherUserProfilePic': otherUserProfilePic,
    };
  }

  factory ConversationEntity.fromMap(Map<String, dynamic> map) {
    return ConversationEntity(
      id: map['id'] ?? '',
      participants: List<String>.from(map['participants'] ?? []),
      lastMessage: map['lastMessage'] ?? '',
      lastTimestamp: DateTime.parse(map['lastTimestamp']),
      lastMessageSender: map['lastMessageSender'] ?? '',
      unreadCount: map['unreadCount'] ?? 0,
      otherUserName: map['otherUserName'],
      otherUserProfilePic: map['otherUserProfilePic'],
    );
  }
}
