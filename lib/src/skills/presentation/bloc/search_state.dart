import 'package:hexco_app/src/skills/domain/entities/skill_user_entity.dart';

abstract class SearchState {
  const SearchState();
}

class SearchInitial extends SearchState {}

class SearchLoading extends SearchState {}

class SearchLoaded extends SearchState {
  final List<SkillUserEntity> users;

  const SearchLoaded(this.users);
}

class SearchError extends SearchState {
  final String message;

  const SearchError(this.message);
}
