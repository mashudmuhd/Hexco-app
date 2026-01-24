import 'dart:io';
import 'dart:ui' as ui;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hexco_app/core/configs/style_manager/font_style.dart';
import 'package:image_picker/image_picker.dart';

import 'package:hexco_app/service_locator.dart';
import 'package:hexco_app/src/add_post/domain/use_case/get_user_posts_usecase.dart';
import 'package:hexco_app/src/add_post/domain/entities/add_post_entity.dart';
import 'package:hexco_app/src/add_post/presentation/user_posts_cubit.dart';
import 'package:hexco_app/src/add_post/presentation/user_posts_state.dart';
import 'package:hexco_app/core/configs/theme/app_colors.dart';
import 'package:hexco_app/common/bloc/connectivity/connectivity_bloc.dart';
import 'package:hexco_app/common/widgets/loading/lottie_loading.dart';
import 'package:hexco_app/common/widgets/notifications/app_notifications.dart';
import 'package:hexco_app/common/widgets/empty_state/modern_empty_state.dart';
import 'package:hexco_app/common/widgets/error/modern_error_screen.dart';

import '../../../../add_post/presentation/post_bloc.dart';

class AddPostPage extends StatefulWidget {
  const AddPostPage({super.key});

  @override
  State<AddPostPage> createState() => _AddPostPageState();
}

class _AddPostPageState extends State<AddPostPage> {
  final ImagePicker _imagePicker = ImagePicker();
  final TextEditingController _captionController = TextEditingController();

  String? _pickedFilePath;
  bool _isVideo = false;
  bool _showFabText = false;

  @override
  void initState() {
    super.initState();
    // Animation delay for the FAB
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _showFabText = true;
        });
      }
    });
  }

  Future<void> _showUploadOptions() async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (context) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              color: AppColors.backgroundColor.withOpacity(0.8),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(30)),
              border:
                  Border.all(color: Colors.white.withOpacity(0.1), width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                _buildUploadOption(
                  icon: Icons.image_rounded,
                  color: Colors.blueAccent,
                  label: 'Upload Image',
                  onTap: () => _pickImage(ImageSource.gallery),
                ),
                _buildUploadOption(
                  icon: Icons.videocam_rounded,
                  color: Colors.redAccent,
                  label: 'Upload Video',
                  onTap: () => _pickVideo(ImageSource.gallery),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      foregroundColor: Colors.white60,
                    ),
                    child: const Text('Cancel', style: TextStyle(fontSize: 16)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUploadOption({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded,
            color: Colors.white24, size: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onTap: () {
          Navigator.pop(context);
          onTap();
        },
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          _pickedFilePath = image.path;
          _isVideo = false;
        });
      }
    } catch (e) {
      _showUploadError('Failed to pick image: ${e.toString()}');
    }
  }

  Future<void> _pickVideo(ImageSource source) async {
    try {
      final XFile? video = await _imagePicker.pickVideo(
        source: source,
        maxDuration: const Duration(minutes: 5),
      );
      if (video != null) {
        setState(() {
          _pickedFilePath = video.path;
          _isVideo = true;
        });
      }
    } catch (e) {
      _showUploadError('Failed to pick video: ${e.toString()}');
    }
  }

  void _clearPickedFile() {
    setState(() {
      _pickedFilePath = null;
      _isVideo = false;
      _captionController.clear();
    });
  }

  void _uploadPost() {
    final connectivityState = context.read<ConnectivityBloc>().state;
    if (connectivityState.status == ConnectivityStatus.disconnected) {
      // Return and let the global connectivity overlay handle the UI
      return;
    }

    final userId = FirebaseAuth.instance.currentUser?.uid;
    final caption = _captionController.text;

    if (_pickedFilePath != null && caption.isNotEmpty) {
      context.read<PostBloc>().add(CreatePostEvent(
            userId: userId ?? '',
            filePath: _pickedFilePath!,
            text: caption,
            isVideo: _isVideo,
          ));

      _showUploadSuccess('Uploading...');
      _clearPickedFile();
    } else {
      _showUploadError('Pick a file and enter caption!');
    }
  }

  void _showUploadSuccess(String message) {
    AppNotifications.showPremiumSnackBar(context, message);
  }

  void _showUploadError(String error) {
    AppNotifications.showPremiumSnackBar(context, error, isError: true);
  }

  Widget _buildUserPostsList(List<PostEntity> posts) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final post = posts[index];
          final isApproved = post.isApproved;
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: Row(
              children: [
                // Thumbnail
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 60,
                    height: 60,
                    child: post.mediaUrl != null
                        ? (post.mediaType == 'video'
                            ? Container(
                                color: Colors.black26,
                                child: const Icon(Icons.videocam,
                                    color: Colors.white),
                              )
                            : Image.network(post.mediaUrl!, fit: BoxFit.cover))
                        : Container(
                            color: Colors.white.withOpacity(0.1),
                            child: const Icon(Icons.text_fields,
                                color: Colors.white54),
                          ),
                  ),
                ),
                const SizedBox(width: 16),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.text != null && post.text!.isNotEmpty
                            ? post.text!
                            : 'No caption',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        post.timestamp.toString().split(' ')[0],
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                // Status Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                      color: isApproved
                          ? Colors.green.withOpacity(0.2)
                          : Colors.orange.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isApproved
                            ? Colors.green.withOpacity(0.5)
                            : Colors.orange.withOpacity(0.5),
                      )),
                  child: Text(
                    isApproved ? "Approved" : "Pending",
                    style: TextStyle(
                      color:
                          isApproved ? Colors.greenAccent : Colors.orangeAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        childCount: posts.length,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => UserPostsCubit(
        getUserPostsUseCase: sl<GetUserPostsUseCase>(),
      )..loadUserPosts(FirebaseAuth.instance.currentUser?.uid ?? ''),
      child: BlocConsumer<PostBloc, PostState>(
        listener: (context, state) {
          if (state.postCreated) {
            _showUploadSuccess('Post Created Successfully!');
            context
                .read<UserPostsCubit>()
                .loadUserPosts(FirebaseAuth.instance.currentUser?.uid ?? '');
          }
          if (state.error != null) {
            _showUploadError(state.error!);
          }
        },
        builder: (context, state) {
          final topPadding = MediaQuery.of(context).padding.top;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
            ),
            child: Scaffold(
              backgroundColor: AppColors.backgroundColor,
              body: Stack(
                children: [
                  CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: BlocBuilder<ConnectivityBloc, ConnectivityState>(
                          builder: (context, connState) {
                            bool isDisconnected = connState.status ==
                                ConnectivityStatus.disconnected;
                            return SizedBox(
                                height: isDisconnected ? 10 : topPadding + 10);
                          },
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 10),
                            if (_pickedFilePath != null)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 20, horizontal: 16),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(24),
                                  child: BackdropFilter(
                                    filter: ui.ImageFilter.blur(
                                        sigmaX: 10, sigmaY: 10),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.4),
                                        borderRadius: BorderRadius.circular(24),
                                        border: Border.all(
                                            color:
                                                Colors.white.withOpacity(0.1)),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          // Media Preview
                                          Stack(
                                            children: [
                                              ClipRRect(
                                                borderRadius: const BorderRadius
                                                    .vertical(
                                                    top: Radius.circular(24)),
                                                child: _isVideo
                                                    ? Container(
                                                        height: 250,
                                                        width: double.infinity,
                                                        color: Colors.black,
                                                        child: const Center(
                                                            child: Icon(
                                                                Icons
                                                                    .play_circle_fill,
                                                                color: Colors
                                                                    .white,
                                                                size: 60)),
                                                      )
                                                    : Image.file(
                                                        File(_pickedFilePath!),
                                                        height: 300,
                                                        width: double.infinity,
                                                        fit: BoxFit.cover,
                                                      ),
                                              ),
                                              Positioned(
                                                top: 12,
                                                right: 12,
                                                child: GestureDetector(
                                                  onTap: _clearPickedFile,
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(8),
                                                    decoration: BoxDecoration(
                                                      color: Colors.black
                                                          .withOpacity(0.6),
                                                      shape: BoxShape.circle,
                                                      border: Border.all(
                                                          color: Colors.white
                                                              .withOpacity(
                                                                  0.2)),
                                                    ),
                                                    child: const Icon(
                                                        Icons.close,
                                                        color: Colors.white,
                                                        size: 20),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(20),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.stretch,
                                              children: [
                                                // Caption Input
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 16,
                                                      vertical: 4),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white
                                                        .withOpacity(0.1),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            16),
                                                  ),
                                                  child: TextField(
                                                    controller:
                                                        _captionController,
                                                    style: const TextStyle(
                                                        color: Colors.white),
                                                    maxLines: 3,
                                                    minLines: 1,
                                                    decoration: InputDecoration(
                                                      hintText:
                                                          'Write a caption...',
                                                      hintStyle: TextStyle(
                                                          color: Colors.white
                                                              .withOpacity(
                                                                  0.5)),
                                                      border: InputBorder.none,
                                                      icon: Icon(Icons.edit,
                                                          color: Colors.white
                                                              .withOpacity(0.5),
                                                          size: 20),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 20),
                                                // Post Button
                                                Container(
                                                  decoration: BoxDecoration(
                                                    gradient:
                                                        const LinearGradient(
                                                      colors: [
                                                        AppColors.primaryColor,
                                                        Color(0xFF9C27B0)
                                                      ],
                                                      begin:
                                                          Alignment.centerLeft,
                                                      end:
                                                          Alignment.centerRight,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            30),
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: AppColors
                                                            .primaryColor
                                                            .withOpacity(0.4),
                                                        blurRadius: 10,
                                                        offset:
                                                            const Offset(0, 4),
                                                      ),
                                                    ],
                                                  ),
                                                  child: ElevatedButton(
                                                    onPressed: _uploadPost,
                                                    style: ElevatedButton
                                                        .styleFrom(
                                                      backgroundColor:
                                                          Colors.transparent,
                                                      shadowColor:
                                                          Colors.transparent,
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          vertical: 16),
                                                      shape:
                                                          RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(30),
                                                      ),
                                                    ),
                                                    child: const Text(
                                                      'Share Post',
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.white,
                                                        letterSpacing: 1,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Text(
                                "My Uploads",
                                style: getCustomTitleText(fontSize: 20),
                              ),
                            ),
                          ],
                        ),
                      ),
                      BlocBuilder<UserPostsCubit, UserPostsState>(
                        builder: (context, userPostState) {
                          if (userPostState is UserPostsLoading) {
                            return const SliverFillRemaining(
                              child: LottieLoading(),
                            );
                          } else if (userPostState is UserPostsError) {
                            if (userPostState.posts.isNotEmpty) {
                              return _buildUserPostsList(userPostState.posts);
                            }

                            final connStatus =
                                context.read<ConnectivityBloc>().state.status;
                            final isOffline =
                                connStatus == ConnectivityStatus.disconnected;

                            return SliverFillRemaining(
                              hasScrollBody: false,
                              child: ModernErrorScreen(
                                title: isOffline
                                    ? 'No Internet'
                                    : 'Something went',
                                isOffline: isOffline,
                                subtitle: isOffline
                                    ? 'Please check your internet connection to see your uploads'
                                    : 'Failed to load your uploads. Please try again.',
                                icon: isOffline
                                    ? Icons.wifi_off_rounded
                                    : Icons.lightbulb_rounded,
                                onRetry: () {
                                  context.read<UserPostsCubit>().loadUserPosts(
                                      FirebaseAuth.instance.currentUser?.uid ??
                                          '');
                                },
                              ),
                            );
                          } else if (userPostState is UserPostsLoaded) {
                            if (userPostState.posts.isEmpty) {
                              return const SliverFillRemaining(
                                hasScrollBody: false,
                                child: ModernEmptyState(
                                  icon: Icons.lightbulb_rounded,
                                  title: 'Share Your Brilliance',
                                  subtitle:
                                      'This is where your ideas live. Upload your first idea to inspire the community!',
                                ),
                              );
                            }
                            return _buildUserPostsList(userPostState.posts);
                          }
                          return const SliverToBoxAdapter(child: SizedBox());
                        },
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 120)),
                    ],
                  ),
                  Positioned(
                    bottom: 140,
                    right: 20,
                    child: AnimatedScale(
                      scale: _showFabText ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutBack,
                      child: InkWell(
                        onTap: _showUploadOptions,
                        borderRadius: BorderRadius.circular(30),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeInOutBack,
                          padding: EdgeInsets.symmetric(
                              horizontal: _showFabText ? 20 : 16, vertical: 12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.primaryColor,
                                Colors.purple.shade400
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryColor.withOpacity(0.5),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.lightbulb_rounded,
                                  color: Colors.white, size: 24),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 500),
                                width: _showFabText ? 10 : 0,
                                child: const SizedBox(),
                              ),
                              ClipRect(
                                child: AnimatedOpacity(
                                  opacity: _showFabText ? 1.0 : 0.0,
                                  duration: const Duration(milliseconds: 400),
                                  child: _showFabText
                                      ? const Text(
                                          "Share Your Idea",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            letterSpacing: 0.5,
                                          ),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (state.isLoading) const LottieLoading(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
