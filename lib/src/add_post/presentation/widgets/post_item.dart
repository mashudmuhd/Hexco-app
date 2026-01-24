import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';
import 'package:hexco_app/common/widgets/loading/lottie_loading.dart';
import 'package:hexco_app/src/add_post/domain/entities/add_post_entity.dart';
import 'package:hexco_app/src/add_post/presentation/post_bloc.dart';
import 'package:hexco_app/common/widgets/interactions/like_button.dart';
import 'package:hexco_app/common/widgets/text/expandable_text.dart';
import 'package:hexco_app/src/comments/presentation/widgets/comment_bottom_sheet.dart';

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
    return Container(
      margin: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: User Info
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.grey,
                    child:
                        const Icon(Icons.person, size: 20, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () {
                        context.push(
                          '/user-profile/${post.userId}/${Uri.encodeComponent(post.userName ?? 'User')}',
                        );
                      },
                      child: Text(
                        post.userName ?? 'Anonymous',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    Text(
                      _formatTimestamp(post.timestamp),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                if (post.userId == userId)
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _showDeleteConfirmation(context),
                  ),
              ],
            ),
          ),

          // Content: Media
          if (post.mediaUrl != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: _DoubleTapLikeWrapper(
                postId: post.id,
                isLiked: post.likes.contains(userId),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: post.mediaType == 'image'
                      ? Container(
                          height: 350,
                          width: double.infinity,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              // Background (Blurred)
                              Image.network(
                                post.mediaUrl!,
                                fit: BoxFit.cover,
                              ),
                              ClipRect(
                                child: BackdropFilter(
                                  filter:
                                      ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                                  child: Container(
                                    color: Colors.black.withOpacity(0.5),
                                  ),
                                ),
                              ),
                              // Foreground (Full Content)
                              Image.network(
                                post.mediaUrl!,
                                fit: BoxFit.contain,
                                loadingBuilder:
                                    (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return Container(
                                    height: 350,
                                    color: Colors.white.withOpacity(0.05),
                                    child: const Center(
                                        child: LottieLoading(size: 60)),
                                  );
                                },
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    height: 350,
                                    color: Colors.grey[900],
                                    child: const Center(
                                        child: Icon(Icons.error,
                                            color: Colors.white)),
                                  );
                                },
                              ),
                            ],
                          ),
                        )
                      : Container(
                          height: 350,
                          width: double.infinity,
                          color: Colors.black,
                          child: VideoPlayerWidget(url: post.mediaUrl!),
                        ),
                ),
              ),
            ),

          const SizedBox(height: 12),

          // Actions Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                BlocBuilder<PostBloc, PostState>(
                  builder: (context, state) {
                    final updatedPost = state.posts
                        .firstWhere((p) => p.id == post.id, orElse: () => post);

                    return ModernLikeButton(
                      isLiked: updatedPost.likes.contains(userId),
                      likeCount: updatedPost.likes.length,
                      onTap: () {
                        context
                            .read<PostBloc>()
                            .add(ToggleLikeEvent(postId: post.id));
                      },
                    );
                  },
                ),
                const SizedBox(width: 8),
                // Message/Comment Button
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) =>
                            CommentBottomSheet(postId: post.id),
                      );
                    },
                    customBorder: const CircleBorder(),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.mode_comment_outlined,
                            color: Colors.white,
                            size: 22,
                          ),
                          if (post.comments > 0) ...[
                            const SizedBox(width: 6),
                            Text(
                              post.comments.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Caption
          if (post.text != null && post.text!.isNotEmpty)
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
              child: ExpandableText(
                text: post.text!,
                userName: post.userName ?? 'User',
                maxLines: 4,
              ),
            ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xff563E72),
                Color(0xff2D1747),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withOpacity(0.1),
              width: 1,
            ),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                  size: 40,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Delete Post',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Are you sure you want to delete this post? This action cannot be undone.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: Colors.white.withOpacity(0.1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        print('🗑️ Delete confirmed for post: ${post.id}');
                        Navigator.pop(
                            dialogContext, true); // Return true for confirmed
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Delete',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    // If user confirmed deletion
    if (confirmed == true) {
      print('✅ Delete confirmation received');
      final bloc = context.read<PostBloc>();

      // Dispatch delete event
      bloc.add(DeletePostEvent(post.id));
      print('✅ DeletePostEvent dispatched');

      // Close main post dialog
      Navigator.of(context).pop(true);
      print('✅ Post dialog closed with result: true');
    }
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
          return const LottieLoading(size: 60);
        }
      },
    );
  }
}

class _DoubleTapLikeWrapper extends StatefulWidget {
  final Widget child;
  final String postId;
  final bool isLiked;

  const _DoubleTapLikeWrapper({
    required this.child,
    required this.postId,
    required this.isLiked,
  });

  @override
  State<_DoubleTapLikeWrapper> createState() => _DoubleTapLikeWrapperState();
}

class _DoubleTapLikeWrapperState extends State<_DoubleTapLikeWrapper> {
  void _handleDoubleTap() {
    // Toggle like/unlike on every double tap
    context.read<PostBloc>().add(ToggleLikeEvent(postId: widget.postId));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: _handleDoubleTap,
      child: widget.child,
    );
  }
}
