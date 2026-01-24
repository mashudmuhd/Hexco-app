class ProfileModel {
  final String uid;
  final String fullName;
  final String email;
  final String skill;
  final String? profileImage;

  ProfileModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.skill,
    this.profileImage,
  });

  factory ProfileModel.fromFirestore(Map<String, dynamic> data, String uid) {
    return ProfileModel(
      uid: uid,
      fullName: data['fullName'] ?? '',
      email: data['email'] ?? '',
      skill: data['skill'] ?? '',
      profileImage: data['profileImage'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'skill': skill,
      'profileImage': profileImage,
    };
  }
}
