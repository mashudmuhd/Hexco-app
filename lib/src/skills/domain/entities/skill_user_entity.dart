class SkillUserEntity {
  final String userId;
  final String fullName;
  final String skill;
  final String email;
  final String? profileImage;

  SkillUserEntity({
    required this.userId,
    required this.fullName,
    required this.skill,
    required this.email,
    this.profileImage,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'fullName': fullName,
      'skill': skill,
      'email': email,
      'profileImage': profileImage,
    };
  }

  factory SkillUserEntity.fromMap(Map<String, dynamic> map) {
    return SkillUserEntity(
      userId: map['userId'] ?? '',
      fullName: map['fullName'] ?? '',
      skill: map['skill'] ?? '',
      email: map['email'] ?? '',
      profileImage: map['profileImage'],
    );
  }
}
