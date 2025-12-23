import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hexco_app/core/app_router/app_router.dart';
import 'package:hexco_app/src/add_post/presentation/post_bloc.dart';
import 'package:hexco_app/src/auth/data/sources/auth_firebase_service.dart';
import 'package:hexco_app/src/user_profile/presentation/bloc/profile_cubit.dart';
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';

import '../../../../../../core/configs/style_manager/font_style.dart';
import '../../../../../../service_locator.dart';
import '../../../../../add_post/domain/entities/add_post_entity.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<PostBloc>().add(LoadPostsEvent());

    return Scaffold(
      body: BlocConsumer<PostBloc, PostState>(
        listener: (context, state) {
          if (state is PostError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          if (state is PostLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is PostLoaded) {
            final posts = state.posts;
            if (posts.isEmpty) {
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
          } else if (state is PostError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          return const Center(child: Text('No posts yet.'));
        },
      ),
    );
  }

  Widget _buildPostList(List<PostEntity> posts) {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    return ListView.builder(
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        return PostItem(post: post, userId: userId);
      },
    );
  }
}

class PostItem extends StatelessWidget {
  final PostEntity post;
  final String userId;

  const PostItem({
    super.key,
    required this.post,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(child: Icon(Icons.person)),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () {
                      final userId = post.userId;
                      context.push('/user-profile/$userId');
                    },
                    child: Text(post.userName ?? 'Anonymous',
                        style: getRegularTextStyle()),
                  ),
                  Text(_formatTimestamp(post.timestamp),
                      style: getRegularTextStyle()),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Card(
            color: Colors.white70,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15.0),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (post.mediaUrl != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(15.0),
                      child: post.mediaType == 'image'
                          ? Image.network(
                              post.mediaUrl!,
                              fit: BoxFit.cover,
                              height: 200,
                              width: double.infinity,
                            )
                          : SizedBox(
                              height: 200,
                              width: double.infinity,
                              child: VideoPlayerWidget(url: post.mediaUrl!),
                            ),
                    ),
                  const SizedBox(height: 10),
                  Text(
                    post.text ?? '',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          Row(
            children: [
              // Like Button with Count
              BlocBuilder<PostBloc, PostState>(
                builder: (context, state) {
                  final isLiked = post.likes.contains(userId);
                  return Row(
                    children: [
                      IconButton(
                        icon: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            isLiked ? Icons.favorite : Icons.favorite_border,
                            key: ValueKey<bool>(isLiked),
                            color: isLiked ? Colors.red : Colors.red[300],
                          ),
                        ),
                        onPressed: () {
                          context
                              .read<PostBloc>()
                              .add(ToggleLikeEvent(postId: post.id));
                        },
                      ),
                      Text(
                        post.likes.length.toString(),
                        style: getRegularTextStyle(
                          fontSize: 14,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(width: 16),

              // Message Button
              IconButton(
                icon: const Icon(Icons.message_outlined),
                color: Colors.purple,
                onPressed: () {
                  context.push('/chat-screen', extra: {
                    'receiverId': post.userId,
                    'receiverName': post.userName ?? 'User',
                    'receiverProfile': '',
                  });
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays == 0) {
      return _handleToday(difference);
    } else if (difference.inDays == 1) {
      return "Yesterday";
    } else if (difference.inDays < 7) {
      return _handleDays(difference.inDays);
    } else {
      return _handleOlderDates(timestamp);
    }
  }

  String _handleToday(Duration difference) {
    if (difference.inHours == 0) {
      return difference.inMinutes < 1
          ? "Now"
          : "${difference.inMinutes} min ago";
    }
    return _handleHours(difference.inHours);
  }

  String _handleHours(int hours) {
    return "$hours hour${hours > 1 ? 's' : ''} ago";
  }

  String _handleDays(int days) {
    return "$days day${days > 1 ? 's' : ''} ago";
  }

  String _handleOlderDates(DateTime timestamp) {
    return DateFormat('MMM d, yyyy').format(timestamp);
  }
}

class VideoPlayerWidget extends StatefulWidget {
  final String url;

  const VideoPlayerWidget({super.key, required this.url});

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _controller;
  late Future<void> _initializeVideoPlayerFuture;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.network(widget.url);
    _initializeVideoPlayerFuture = _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _initializeVideoPlayerFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return Stack(
            alignment: Alignment.center,
            children: [
              AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              ),
              IconButton(
                icon: Icon(
                  _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                  size: 40,
                  color: Colors.white,
                ),
                onPressed: () {
                  setState(() {
                    _controller.value.isPlaying
                        ? _controller.pause()
                        : _controller.play();
                  });
                },
              ),
            ],
          );
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }
}
