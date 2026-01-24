import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../../core/configs/style_manager/font_style.dart';
import '../../../../add_post/domain/entities/add_post_entity.dart';
import '../../../../add_post/presentation/post_bloc.dart';
import 'package:hexco_app/src/add_post/presentation/widgets/post_item.dart';
import 'package:hexco_app/common/widgets/loading/lottie_loading.dart';
import 'package:hexco_app/common/widgets/interactions/like_button.dart';
import 'package:hexco_app/src/comments/presentation/widgets/comment_bottom_sheet.dart';
import 'package:hexco_app/common/widgets/text/expandable_text.dart';

class RewardsPage extends StatelessWidget {
  const RewardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<PostBloc, PostState>(
        listener: (context, state) {
          if (state.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error!)),
            );
          }
        },
        builder: (context, state) {
          if (state.isLoading && state.posts.isEmpty) {
            return const LottieLoading();
          }

          final posts = state.posts;

          if (posts.isEmpty && state.error != null) {
            return Center(child: Text('Error: ${state.error}'));
          }

          if (posts.isEmpty && !state.isLoading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search_rounded,
                      size: 40, color: Colors.white),
                  Text('No posts available.',
                      style: getCustomTitleText(fontSize: 15)),
                ],
              ),
            );
          }

          return _buildPostList(posts);
        },
      ),
    );
  }

  Widget _buildPostList(List<PostEntity> posts) {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    final userPosts = posts.where((post) => post.userId == userId).toList();

    if (userPosts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_rounded, size: 40, color: Colors.white),
            Text('Wait until Approve your Post.',
                style: getCustomTitleText(fontSize: 15)),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: userPosts.length,
      itemBuilder: (context, index) {
        final post = userPosts[index];
        return PostItem(post: post, userId: userId);
      },
    );
  }
}
