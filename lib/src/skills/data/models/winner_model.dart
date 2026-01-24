import 'package:hexco_app/src/skills/domain/entities/winner_entity.dart';

class WinnerModel extends WinnerEntity {
  WinnerModel({
    required super.id,
    required super.userId,
    required super.userName,
    required super.description,
    required super.rank,
    super.profileImage,
  });

  factory WinnerModel.fromFirestore(Map<String, dynamic> json, String id) {
    return WinnerModel(
      id: id,
      userId: json['userId'] as String? ?? '',
      userName: json['userName'] as String? ?? 'Unknown',
      description: json['description'] as String? ?? '',
      rank: (json['rank'] as num?)?.toInt() ?? 0,
      profileImage: json['profileImage'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userName': userName,
      'description': description,
      'rank': rank,
      'profileImage': profileImage,
    };
  }
}
