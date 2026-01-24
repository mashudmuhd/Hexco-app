class WinnerEntity {
  final String id;
  final String userId;
  final String userName;
  final String description;
  final int rank;
  final String? profileImage;

  WinnerEntity({
    required this.id,
    required this.userId,
    required this.userName,
    required this.description,
    required this.rank,
    this.profileImage,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'description': description,
      'rank': rank,
      'profileImage': profileImage,
    };
  }

  factory WinnerEntity.fromMap(Map<String, dynamic> map) {
    return WinnerEntity(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      description: map['description'] ?? '',
      rank: map['rank'] ?? 0,
      profileImage: map['profileImage'],
    );
  }
}
