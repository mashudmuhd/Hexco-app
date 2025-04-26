class ProfileModel {
  final String uid;
  final String fullName;
  final String email;
  final String skill;

  ProfileModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.skill,
  });

  factory ProfileModel.fromFirestore(Map<String, dynamic> data, String uid) {
    return ProfileModel(
      uid: uid,
      fullName: data['fullName'] ?? '',
      email: data['email'] ?? '',
      skill: data['skill'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'skill': skill,
    };
  }
}