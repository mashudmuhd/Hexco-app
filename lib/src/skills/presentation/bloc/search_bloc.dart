import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hexco_app/src/skills/domain/usecases/search_users_by_skill_usecase.dart';
import 'package:hexco_app/src/skills/presentation/bloc/search_event.dart';
import 'package:hexco_app/src/skills/presentation/bloc/search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final SearchUsersBySkillUseCase searchUsersBySkill;

  SearchBloc({required this.searchUsersBySkill}) : super(SearchInitial()) {
    on<SearchUsersEvent>(_onSearchUsers);
    on<ClearSearchEvent>(_onClearSearch);
  }

  Future<void> _onSearchUsers(
    SearchUsersEvent event,
    Emitter<SearchState> emit,
  ) async {
    if (event.skill.isEmpty) {
      emit(SearchInitial());
      return;
    }

    emit(SearchLoading());

    final result = await searchUsersBySkill.call(params: event.skill);

    result.fold(
      (error) => emit(SearchError(error)),
      (users) => emit(SearchLoaded(users)),
    );
  }

  void _onClearSearch(
    ClearSearchEvent event,
    Emitter<SearchState> emit,
  ) {
    emit(SearchInitial());
  }
}
