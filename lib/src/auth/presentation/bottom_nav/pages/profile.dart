import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hexco_app/core/configs/theme/app_colors.dart';
import 'package:hexco_app/core/configs/style_manager/font_style.dart';
import '../../../../../core/auth_service.dart';
import '../../../../../service_locator.dart';
import '../../../../user_profile/data/models/profile_model.dart';
import '../../../../user_profile/presentation/bloc/profile_cubit.dart';
import '../../../data/sources/auth_firebase_service.dart';
import 'package:hexco_app/src/add_post/presentation/post_bloc.dart';
import 'package:hexco_app/src/chat/presentation/bloc/messaging_bloc_bloc.dart';
import 'package:hexco_app/src/skills/presentation/bloc/search_bloc.dart';
import 'package:hexco_app/src/skills/presentation/bloc/search_event.dart';
import 'package:hexco_app/common/widgets/loading/lottie_loading.dart';
import 'package:hexco_app/common/widgets/notifications/app_notifications.dart';
import 'package:hexco_app/src/add_post/domain/entities/add_post_entity.dart';
import 'package:hexco_app/src/add_post/presentation/user_posts_cubit.dart';
import 'package:hexco_app/src/add_post/presentation/user_posts_state.dart';
import 'package:hexco_app/src/add_post/domain/use_case/get_user_posts_usecase.dart';
import 'package:hexco_app/src/auth/presentation/bloc/delete_account/delete_account_cubit.dart';
import 'profile_grid_item.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    final userId = sl<AuthService>().getUserId();
    if (userId != null) {
      context.read<ProfileCubit>().getProfile(userId);
    }
  }

  Future<void> _logout(BuildContext context) async {
    try {
      // Show premium confirmation dialog
      final confirm = await AppNotifications.showPremiumDialog(
        context: context,
        title: 'Sign Out',
        content: 'Are you sure you want to end your session?',
        confirmText: 'Sign Out',
        isDestructive: true,
      );

      if (confirm == true) {
        // Reset all blocs to stop listeners and clear data before logging out
        if (context.mounted) {
          context.read<PostBloc>().add(ResetPostEvent());
          context.read<MessagingBloc>().add(ResetMessagingEvent());
          context.read<SearchBloc>().add(ResetSearchEvent());
          context.read<ProfileCubit>().reset();
        }

        await sl<AuthFirebaseService>().logout();
        if (context.mounted) {
          context.go('/splash');
        }
      }
    } catch (e) {
      if (context.mounted) {
        AppNotifications.showPremiumSnackBar(
          context,
          'Logout failed. Please try again.',
          isError: true,
        );
      }
    }
  }

  Future<void> _deleteAccount(BuildContext context) async {
    try {
      final confirm = await AppNotifications.showPremiumDialog(
        context: context,
        title: 'Delete Account',
        content:
            'Are you sure you want to delete your account? This action cannot be undone and all your data will be permanently removed.',
        confirmText: 'Delete',
        cancelText: 'Cancel',
        isDestructive: true,
      );

      if (confirm == true && context.mounted) {
        context.read<DeleteAccountCubit>().deleteAccount();
      }
    } catch (e) {
      if (context.mounted) {
        AppNotifications.showPremiumSnackBar(
          context,
          'An error occurred: $e',
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            final userId = sl<AuthService>().getUserId();
            final cubit =
                UserPostsCubit(getUserPostsUseCase: sl<GetUserPostsUseCase>());
            if (userId != null) {
              cubit.loadUserPosts(userId);
            }
            return cubit;
          },
        ),
        BlocProvider(
          create: (context) => DeleteAccountCubit(),
        ),
      ],
      child: BlocListener<DeleteAccountCubit, DeleteAccountState>(
        listener: (context, deleteState) {
          if (deleteState is DeleteAccountLoading) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => const Center(
                child: LottieLoading(size: 70),
              ),
            );
          } else if (deleteState is DeleteAccountSuccess) {
            // Dismiss loading dialog
            Navigator.of(context, rootNavigator: true).pop();

            // Reset all blocs to stop listeners and clear data
            context.read<PostBloc>().add(ResetPostEvent());
            context.read<MessagingBloc>().add(ResetMessagingEvent());
            context.read<SearchBloc>().add(ResetSearchEvent());
            context.read<ProfileCubit>().reset();

            AppNotifications.showPremiumSnackBar(
              context,
              'Your account has been deleted successfully.',
            );

            context.go('/sign-in');
          } else if (deleteState is DeleteAccountFailure) {
            // Dismiss loading dialog
            Navigator.of(context, rootNavigator: true).pop();

            AppNotifications.showPremiumSnackBar(
              context,
              deleteState.message,
              isError: true,
            );
          }
        },
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: BlocBuilder<ProfileCubit, ProfileState>(
              builder: (context, state) {
                if (state is ProfileLoading) {
                  return const LottieLoading();
                } else if (state is ProfileError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(state.message),
                        const SizedBox(height: 20),
                        TextButton(
                          onPressed: () => _logout(context),
                          child: const Text("Logout"),
                        ),
                      ],
                    ),
                  );
                } else if (state is ProfileLoaded) {
                  return _buildProfileContent(context, state.profile);
                }
                return _buildProfileContent(context, null);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileContent(BuildContext context, ProfileModel? profile) {
    if (profile == null) {
      return const LottieLoading();
    }

    String profileName = profile.fullName;
    String skill = profile.skill;

    return SingleChildScrollView(
      child: Center(
        child: Column(
          children: [
            const SizedBox(height: 20),

            // Header with Edit Icon
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "PROFILE",
                  style: getCustomTitleText(fontSize: 24).copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.2),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.edit_rounded,
                        color: Colors.white, size: 20),
                    onPressed: () {
                      context.push('/edit-profile', extra: profile);
                    },
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 40, minHeight: 40),
                    splashRadius: 24,
                  ),
                ),
              ],
            ),
            const SizedBox(
                height: 40), // Spacing after header and before profile image

            // Large Profile Image with Glow
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border:
                    Border.all(color: Colors.white.withOpacity(0.5), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryColor.withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 60,
                backgroundColor: Colors.white,
                backgroundImage: profile.profileImage != null &&
                        profile.profileImage!.isNotEmpty
                    ? NetworkImage(profile.profileImage!)
                    : null,
                child: profile.profileImage == null ||
                        profile.profileImage!.isEmpty
                    ? const Icon(Icons.person,
                        size: 70, color: AppColors.primaryColor)
                    : null,
              ),
            ),

            const SizedBox(height: 24),

            // Name
            Text(
              profileName,
              style: getCustomTitleText(fontSize: 28).copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),

            const SizedBox(height: 8),

            // Skill Tag
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                skill,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            const SizedBox(height: 50),

            // Info Section Title
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "ABOUT",
                style: getCustomTitleText(fontSize: 13).copyWith(
                  color: Colors.white.withOpacity(0.5),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Skills Card (Clean Glass)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.star_rounded,
                          color: AppColors.primaryColor.withOpacity(0.8),
                          size: 20),
                      const SizedBox(width: 8),
                      Text(
                        "Skills & Expertise",
                        style: getCustomTitleText(fontSize: 16).copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    skill,
                    style: const TextStyle(
                      color: Colors.white70,
                      height: 1.5,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // New "POSTS" Section
            //  Padding(
            //   padding: const EdgeInsets.symmetric(horizontal: 24),
            //   child: Align(
            //     alignment: Alignment.centerLeft,
            //     child: Text(
            //       "MY POSTS",
            //       style: TextStyle(
            //         color: Colors.white.withOpacity(0.5),
            //         fontSize: 13,
            //         fontWeight: FontWeight.bold,
            //         letterSpacing: 1.5,
            //       ),
            //     ),
            //   ),
            // ),
            // const SizedBox(height: 10),

            // Posts List
            BlocBuilder<UserPostsCubit, UserPostsState>(
              builder: (context, state) {
                if (state is UserPostsLoading) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: LottieLoading(size: 50),
                  );
                } else if (state is UserPostsLoaded) {
                  if (state.posts.isEmpty) {
                    // return const Center(child: Text("No posts yet", style: TextStyle(color: Colors.white70)));
                    return const SizedBox();
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "MY POSTS",
                          style: getCustomTitleText(fontSize: 13).copyWith(
                            color: Colors.white.withOpacity(0.5),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 2,
                          mainAxisSpacing: 2,
                          childAspectRatio: 1.0,
                        ),
                        itemCount: state.posts.length,
                        itemBuilder: (context, index) {
                          return ProfilePostGridItem(post: state.posts[index]);
                        },
                      ),
                    ],
                  );
                } else if (state is UserPostsError) {
                  return Text("Error loading posts: ${state.message}",
                      style: const TextStyle(color: Colors.red));
                }
                return const SizedBox();
              },
            ),
            const SizedBox(height: 40),
            // Logout Action
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: InkWell(
                onTap: () => _logout(context),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.logout_rounded,
                            color: Colors.red.shade300, size: 20),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Text(
                          "Log Out",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios_rounded,
                          color: Colors.white.withOpacity(0.3), size: 16),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Delete Account Action
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: InkWell(
                onTap: () => _deleteAccount(context),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.red.withOpacity(0.25)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.delete_forever_rounded,
                            color: Colors.redAccent, size: 20),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Text(
                          "Delete Account",
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios_rounded,
                          color: Colors.redAccent.withOpacity(0.4), size: 16),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}

class _ProfileGridItem extends StatelessWidget {
  final PostEntity post;

  const _ProfileGridItem({required this.post});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Optional: Open detailed view or play video
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Media
          if (post.mediaType == 'image')
            Image.network(
              post.mediaUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: Colors.grey[900]),
            )
          else
            Container(
              color: Colors.black,
              child: const Center(
                child: Icon(Icons.play_circle_fill,
                    color: Colors.white70, size: 30),
              ),
            ),

          // Overlay Scrim
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.8),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.favorite, size: 12, color: Colors.white),
                  const SizedBox(width: 4),
                  Text(
                    '${post.likes.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.comment, size: 12, color: Colors.white),
                  const SizedBox(width: 4),
                  Text(
                    '${post.comments}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
