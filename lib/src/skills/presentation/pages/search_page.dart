import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hexco_app/core/configs/style_manager/font_style.dart';
import 'package:hexco_app/core/configs/theme/app_colors.dart';
import 'package:hexco_app/src/skills/domain/entities/winner_entity.dart';
import 'package:hexco_app/src/skills/domain/entities/skill_user_entity.dart';
import 'package:hexco_app/src/skills/presentation/bloc/search_bloc.dart';
import 'package:hexco_app/src/skills/presentation/bloc/search_event.dart';
import 'package:hexco_app/src/skills/presentation/bloc/search_state.dart';
import 'package:hexco_app/src/skills/presentation/widgets/user_result_card.dart';
import 'package:hexco_app/common/widgets/empty_state/modern_empty_state.dart';
import 'package:hexco_app/common/widgets/loading/lottie_loading.dart';
import 'package:hexco_app/common/bloc/connectivity/connectivity_bloc.dart';
import 'package:hexco_app/common/widgets/error/modern_error_screen.dart';

enum SearchViewState { options, winners, search }

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  SearchViewState _viewState = SearchViewState.options;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.greadientBgTop, AppColors.greadientBgBottom],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: _buildCurrentView(),
        ),
      ),
    );
  }

  Widget _buildCurrentView() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.05, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: _buildViewForState(),
    );
  }

  Widget _buildViewForState() {
    switch (_viewState) {
      case SearchViewState.options:
        return _buildOptionsView(key: const ValueKey('options'));
      case SearchViewState.winners:
        return _buildWinnersView(key: const ValueKey('winners'));
      case SearchViewState.search:
        return _buildSearchView(key: const ValueKey('search'));
    }
  }

  Widget _buildOptionsView({Key? key}) {
    return Padding(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Events',
                style: getCustomTitleText(fontSize: 24).copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.menu_rounded,
                    color: Colors.white, size: 28),
              ),
            ],
          ),
          const SizedBox(height: 50),

          // Winners Card
          _buildOptionButton(
            label: 'This Month Winners',
            icon: Icons.emoji_events_rounded,
            gradientColors: [
              const Color(0xFFFFD700),
              const Color(0xFFFFA500)
            ], // Gold Gradient
            onTap: () {
              setState(() {
                _viewState = SearchViewState.winners;
              });
              context.read<SearchBloc>().add(GetWinnersEvent());
            },
          ),

          const SizedBox(height: 24),

          // My Skill Card
          _buildOptionButton(
            label: 'My Skill',
            icon: Icons.search_rounded,
            gradientColors: [
              const Color(0xFF00C6FF),
              const Color(0xFF0072FF)
            ], // Blue Gradient
            onTap: () {
              setState(() {
                _viewState = SearchViewState.search;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOptionButton(
      {required String label,
      required IconData icon,
      required List<Color> gradientColors,
      required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradientColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: gradientColors.last.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_forward_ios_rounded,
                  color: Colors.white, size: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWinnersView({Key? key}) {
    return Column(
      key: key,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () {
                  setState(() {
                    _viewState = SearchViewState.options;
                  });
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: const Row(
                    children: [
                      Text(
                        'This Month Winners',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_drop_down_rounded, color: Colors.white),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.menu_rounded,
                    color: Colors.white, size: 28),
              ),
            ],
          ),
        ),
        Expanded(
          child: BlocBuilder<SearchBloc, SearchState>(
            builder: (context, state) {
              if (state is SearchLoading) {
                return const LottieLoading();
              } else if (state is WinnersLoaded) {
                if (state.winners.isEmpty) {
                  return Center(
                    child: Text(
                      'No winners announced yet.',
                      style: TextStyle(color: Colors.white.withOpacity(0.6)),
                    ),
                  );
                }
                return _buildWinnersList(state.winners);
              } else if (state is SearchError) {
                if (state.winners.isNotEmpty) {
                  return _buildWinnersList(state.winners);
                }

                final connStatus =
                    context.read<ConnectivityBloc>().state.status;
                final isOffline = connStatus == ConnectivityStatus.disconnected;

                return ModernErrorScreen(
                  title: isOffline ? 'No Internet' : 'Something went',
                  isOffline: isOffline,
                  subtitle: isOffline
                      ? 'Please check your internet connection and try again'
                      : 'Failed to load this month winners. Please try again.',
                  icon: isOffline
                      ? Icons.wifi_off_rounded
                      : Icons.emoji_events_rounded,
                  onRetry: () {
                    context.read<SearchBloc>().add(GetWinnersEvent());
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
        )
      ],
    );
  }

  Widget _buildWinnersList(List<WinnerEntity> winners) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8)
          .copyWith(bottom: 120),
      itemCount: winners.length,
      itemBuilder: (context, index) {
        return _buildWinnerCard(winners[index]);
      },
    );
  }

  Widget _buildWinnerCard(WinnerEntity winner) {
    final int rank = winner.rank;
    Color rankColor;
    if (rank == 1)
      rankColor = const Color(0xFFFFD700); // Gold
    else if (rank == 2)
      rankColor = const Color(0xFFC0C0C0); // Silver
    else if (rank == 3)
      rankColor = const Color(0xFFCD7F32); // Bronze
    else
      rankColor = Colors.white;

    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 45,
            padding: const EdgeInsets.only(top: 10),
            alignment: Alignment.center,
            child: Text(
              '$rank',
              style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: rankColor,
                  shadows: [
                    Shadow(
                      color: rankColor.withOpacity(0.6),
                      blurRadius: 15,
                    )
                  ]),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: rankColor.withOpacity(0.2),
                      width: 1.5,
                    ),
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.1),
                        Colors.white.withOpacity(0.02),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: rankColor, width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: rankColor.withOpacity(0.3),
                                    blurRadius: 8,
                                  )
                                ],
                              ),
                              child: CircleAvatar(
                                radius: 18,
                                backgroundColor: Colors.white10,
                                backgroundImage: winner.profileImage != null
                                    ? NetworkImage(winner.profileImage!)
                                    : null,
                                child: winner.profileImage == null
                                    ? const Icon(Icons.person,
                                        color: Colors.white, size: 22)
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                winner.userName,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            Icon(Icons.stars_rounded,
                                color: rankColor, size: 24),
                          ],
                        ),
                      ),
                      Container(
                        height: 1,
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        color: Colors.white.withOpacity(0.1),
                      ),
                      // Content
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          winner.description,
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.white.withOpacity(0.7),
                            height: 1.6,
                            letterSpacing: 0.3,
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSearchView({Key? key}) {
    return Column(
      key: key,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () {
                  setState(() {
                    _viewState = SearchViewState.options;
                    _searchController.clear();
                    context.read<SearchBloc>().add(ClearSearchEvent());
                  });
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: Colors.white, size: 20),
                ),
              ),
              Text(
                'FIND SKILLS',
                style: getCustomTitleText(fontSize: 26).copyWith(
                  color: Colors.white,
                  letterSpacing: 1.5,
                  shadows: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 44), // To balance the back button
            ],
          ),
        ),

        // Search Box with refined Glassmorphism
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withOpacity(0.15)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    context.read<SearchBloc>().add(SearchUsersEvent(value));
                  },
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500),
                  cursorColor: AppColors.primaryColor,
                  decoration: InputDecoration(
                    hintText: 'Search skills (e.g., Designer)',
                    hintStyle: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontWeight: FontWeight.w400),
                    prefixIcon: Icon(Icons.search_rounded,
                        color: Colors.white.withOpacity(0.7), size: 28),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded,
                                color: Colors.white70),
                            onPressed: () {
                              _searchController.clear();
                              context
                                  .read<SearchBloc>()
                                  .add(ClearSearchEvent());
                              setState(() {});
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 18),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Results
        Expanded(
          child: BlocBuilder<SearchBloc, SearchState>(
            builder: (context, state) {
              if (state is SearchInitial) {
                return const ModernEmptyState(
                  icon: Icons.travel_explore_rounded,
                  title: 'Discover Brilliant Minds',
                  subtitle:
                      'Type a skill above to find experts and creators in our community.',
                );
              } else if (state is SearchLoading) {
                return const LottieLoading();
              } else if (state is SearchLoaded) {
                if (state.users.isEmpty) {
                  return const ModernEmptyState(
                    icon: Icons.sentiment_dissatisfied_rounded,
                    title: 'No Experts Found',
                    subtitle:
                        'We couldn\'t find anyone with that specific skill. Try a different keyword!',
                  );
                }
                return _buildSearchList(state.users);
              } else if (state is SearchError) {
                if (state.users.isNotEmpty) {
                  return _buildSearchList(state.users);
                }

                final connStatus =
                    context.read<ConnectivityBloc>().state.status;
                final isOffline = connStatus == ConnectivityStatus.disconnected;

                return ModernErrorScreen(
                  title: isOffline ? 'No Internet' : 'Something went',
                  isOffline: isOffline,
                  subtitle: isOffline
                      ? 'Please check your internet connection and try again'
                      : 'Failed to search for skills. Please try again.',
                  icon:
                      isOffline ? Icons.wifi_off_rounded : Icons.search_rounded,
                  onRetry: () {
                    context
                        .read<SearchBloc>()
                        .add(SearchUsersEvent(_searchController.text));
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchList(List<SkillUserEntity> users) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20).copyWith(bottom: 120),
      itemCount: users.length,
      itemBuilder: (context, index) {
        return UserResultCard(user: users[index]);
      },
    );
  }
}
