abstract class SearchEvent {}

class SearchUsersEvent extends SearchEvent {
  final String skill;

  SearchUsersEvent(this.skill);
}

class ClearSearchEvent extends SearchEvent {}

class GetWinnersEvent extends SearchEvent {}

class ResetSearchEvent extends SearchEvent {}
