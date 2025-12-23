abstract class SearchEvent {}

class SearchUsersEvent extends SearchEvent {
  final String skill;

  SearchUsersEvent(this.skill);
}

class ClearSearchEvent extends SearchEvent {}
