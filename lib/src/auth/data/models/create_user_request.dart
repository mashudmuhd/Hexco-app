class CreateUserRequest {
  String fullName;
  String skill;
  String email;
  String password;
  CreateUserRequest({required this.fullName,required this.skill,required this.email,required this.password});
}


class SiginInRequest{
String email;
  String password;
  SiginInRequest({required this.email,required this.password});
}
  

