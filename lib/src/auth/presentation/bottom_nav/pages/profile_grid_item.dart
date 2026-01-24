import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hexco_app/src/add_post/domain/entities/add_post_entity.dart';
import 'package:hexco_app/src/add_post/presentation/widgets/post_item.dart';
import 'package:hexco_app/src/add_post/presentation/user_posts_cubit.dart';
import 'package:hexco_app/core/auth_service.dart';
import 'package:hexco_app/service_locator.dart';

class ProfilePostGridItem extends StatelessWidget {
  final PostEntity post;

  const ProfilePostGridItem({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final result = await showDialog(
          context: context,
          builder: (context) => Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(10),
            child: SingleChildScrollView(
              child: PostItem(
                post: post,
                userId: sl<AuthService>().getUserId() ?? '',
              ),
            ),
          ),
        );

        // If post was edited or deleted, refresh the grid
        if (result == true && context.mounted) {
          print('🔄 Post modified, refreshing grid...');
          final userId = sl<AuthService>().getUserId();
          if (userId != null) {
            print('🔄 Calling loadUserPosts for user: $userId');
            context.read<UserPostsCubit>().loadUserPosts(userId);
          } else {
            print('❌ No userId found');
          }
        } else {
          print('ℹ️ Dialog result: $result');
        }
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildContent(),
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

  Widget _buildContent() {
    if (post.mediaUrl != null) {
      if (post.mediaType == 'image') {
        return Image.network(
          post.mediaUrl!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(color: Colors.grey[900]),
        );
      } else {
        return Container(
          color: Colors.black,
          child: const Center(
            child:
                Icon(Icons.play_circle_fill, color: Colors.white70, size: 30),
          ),
        );
      }
    } else {
      return Container(
        color: Colors.grey[850],
        padding: const EdgeInsets.all(8),
        child: Center(
          child: Text(
            post.text ?? '',
            textAlign: TextAlign.center,
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10,
            ),
          ),
        ),
      );
    }
  }
}
