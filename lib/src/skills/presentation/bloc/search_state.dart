import 'package:hexco_app/src/skills/domain/entities/skill_user_entity.dart';
import 'package:hexco_app/src/skills/domain/entities/winner_entity.dart';

abstract class SearchState {
  const SearchState();
}

class SearchInitial extends SearchState {}

class SearchLoading extends SearchState {}

class SearchLoaded extends SearchState {
  final List<SkillUserEntity> users;

  const SearchLoaded(this.users);
}

class WinnersLoaded extends SearchState {
  final List<WinnerEntity> winners;

  const WinnersLoaded(this.winners);
}

class SearchError extends SearchState {
  final String message;
  final List<SkillUserEntity> users;
  final List<WinnerEntity> winners;

  const SearchError(
    this.message, {
    this.users = const [],
    this.winners = const [],
  });
}
