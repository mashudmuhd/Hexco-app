import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hexco_app/src/add_post/presentation/post_bloc.dart';
import 'package:hexco_app/common/widgets/loading/lottie_loading.dart';
import 'package:hexco_app/common/widgets/notifications/app_notifications.dart';
import 'package:hexco_app/core/configs/theme/app_colors.dart';

import '../../../../../../core/configs/style_manager/font_style.dart';
import '../../../../../add_post/domain/entities/add_post_entity.dart';
import 'package:hexco_app/common/bloc/connectivity/connectivity_bloc.dart';
import 'package:hexco_app/common/widgets/error/modern_error_screen.dart';
import 'package:hexco_app/common/widgets/empty_state/modern_empty_state.dart';
import 'package:hexco_app/src/add_post/presentation/widgets/post_item.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<PostBloc>().add(LoadPostsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Premium App Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'HEXCO',
                    style: getCustomTitleText(fontSize: 24).copyWith(
                      color: Colors.white,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocConsumer<PostBloc, PostState>(
                listener: (context, state) {
                  if (state.error != null) {
                    AppNotifications.showPremiumSnackBar(
                      context,
                      state.error!,
                      isError: true,
                    );
                  }
                },
                builder: (context, state) {
                  if (state.isLoading && state.posts.isEmpty) {
                    return const LottieLoading();
                  }

                  final posts = state.posts;

                  if (posts.isEmpty && state.error != null) {
                    final connStatus =
                        context.read<ConnectivityBloc>().state.status;
                    final isOffline =
                        connStatus == ConnectivityStatus.disconnected;

                    return ModernErrorScreen(
                      title: isOffline ? 'No Internet' : 'Something went',
                      isOffline: isOffline,
                      subtitle: isOffline
                          ? 'Please check your internet connection and try again'
                          : 'We encountered an unexpected error. Please try again later.',
                      icon: isOffline
                          ? Icons.wifi_off_rounded
                          : Icons.error_outline_rounded,
                      onRetry: () {
                        context.read<PostBloc>().add(LoadPostsEvent());
                      },
                    );
                  }

                  if (posts.isEmpty && !state.isLoading) {
                    return const ModernEmptyState(
                      icon: Icons.auto_awesome_motion_rounded,
                      title: 'No Posts Yet',
                      subtitle:
                          'Be the first to share something amazing with the community!',
                    );
                  }

                  if (posts.isNotEmpty) {
                    return _buildPostList(context, posts);
                  }

                  return const LottieLoading();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderIcon(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Icon(icon, color: Colors.white, size: 28),
    );
  }

  Widget _buildPostList(BuildContext context, List<PostEntity> posts) {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    return RefreshIndicator(
      color: Colors.white,
      backgroundColor: AppColors.primaryColor,
      onRefresh: () async {
        context.read<PostBloc>().add(LoadPostsEvent());
        // Wait for a brief moment to show the refresh animation
        await Future.delayed(const Duration(milliseconds: 800));
      },
      child: ListView.builder(
        padding: const EdgeInsets.only(
            bottom: 120), // Padding for the floating nav bar
        itemCount: posts.length,
        itemBuilder: (context, index) {
          final post = posts[index];
          return PostItem(post: post, userId: userId);
        },
      ),
    );
  }
}
