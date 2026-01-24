import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hexco_app/src/skills/domain/usecases/get_winners_usecase.dart';
import 'package:hexco_app/src/skills/domain/usecases/search_users_by_skill_usecase.dart';
import 'package:hexco_app/src/skills/presentation/bloc/search_event.dart';
import 'package:hexco_app/src/skills/presentation/bloc/search_state.dart';

import 'package:hexco_app/src/skills/domain/entities/skill_user_entity.dart';
import 'package:hexco_app/src/skills/domain/entities/winner_entity.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

class SearchBloc extends HydratedBloc<SearchEvent, SearchState> {
  final SearchUsersBySkillUseCase searchUsersBySkill;
  final GetWinnersUseCase getWinnersUseCase;

  SearchBloc({
    required this.searchUsersBySkill,
    required this.getWinnersUseCase,
  }) : super(SearchInitial()) {
    on<SearchUsersEvent>(_onSearchUsers);
    on<ClearSearchEvent>(_onClearSearch);
    on<GetWinnersEvent>(_onGetWinners);
    on<ResetSearchEvent>((event, emit) => emit(SearchInitial()));
  }

  @override
  SearchState? fromJson(Map<String, dynamic> json) {
    try {
      if (json.containsKey('winners')) {
        final winners = (json['winners'] as List)
            .map((e) => WinnerEntity.fromMap(e as Map<String, dynamic>))
            .toList();
        return WinnersLoaded(winners);
      }
      if (json.containsKey('users')) {
        final users = (json['users'] as List)
            .map((e) => SkillUserEntity.fromMap(e as Map<String, dynamic>))
            .toList();
        return SearchLoaded(users);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(SearchState state) {
    if (state is WinnersLoaded) {
      return {'winners': state.winners.map((e) => e.toMap()).toList()};
    }
    if (state is SearchLoaded) {
      return {'users': state.users.map((e) => e.toMap()).toList()};
    }
    return null;
  }

  Future<void> _onSearchUsers(
    SearchUsersEvent event,
    Emitter<SearchState> emit,
  ) async {
    if (event.skill.isEmpty) {
      emit(SearchInitial());
      return;
    }

    final currentUsers = state is SearchLoaded
        ? (state as SearchLoaded).users
        : (state is SearchError
            ? (state as SearchError).users
            : <SkillUserEntity>[]);

    if (currentUsers.isEmpty) {
      emit(SearchLoading());
    }

    final result = await searchUsersBySkill.call(params: event.skill);

    result.fold(
      (error) => emit(SearchError(error, users: currentUsers)),
      (users) => emit(SearchLoaded(users)),
    );
  }

  void _onClearSearch(
    ClearSearchEvent event,
    Emitter<SearchState> emit,
  ) {
    emit(SearchInitial());
  }

  Future<void> _onGetWinners(
    GetWinnersEvent event,
    Emitter<SearchState> emit,
  ) async {
    final currentWinners = state is WinnersLoaded
        ? (state as WinnersLoaded).winners
        : (state is SearchError
            ? (state as SearchError).winners
            : <WinnerEntity>[]);

    if (currentWinners.isEmpty) {
      emit(SearchLoading());
    }

    final result = await getWinnersUseCase.call(params: const NoParams());

    result.fold(
      (error) => emit(SearchError(error, winners: currentWinners)),
      (winners) => emit(WinnersLoaded(winners)),
    );
  }
}
