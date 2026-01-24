class CreateUserRequest {
  String fullName;
  String skill;
  String email;
  String password;
  String? profileImage;

  CreateUserRequest({
    required this.fullName,
    required this.skill,
    required this.email,
    required this.password,
    this.profileImage,
  });
}

class SiginInRequest {
  String email;
  String password;
  SiginInRequest({required this.email, required this.password});
}
