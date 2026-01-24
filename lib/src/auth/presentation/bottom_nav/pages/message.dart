import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hexco_app/core/configs/style_manager/font_style.dart';
import 'package:hexco_app/core/configs/theme/app_colors.dart';
import 'package:hexco_app/src/chat/domain/entities/conversation_entity.dart';
import 'package:hexco_app/src/chat/presentation/bloc/messaging_bloc_bloc.dart';
import 'package:intl/intl.dart';
import 'package:hexco_app/common/widgets/loading/lottie_loading.dart';
import 'package:hexco_app/common/widgets/empty_state/modern_empty_state.dart';
import 'package:hexco_app/common/bloc/connectivity/connectivity_bloc.dart';
import 'package:hexco_app/common/widgets/error/modern_error_screen.dart';

class MessagePage extends StatefulWidget {
  const MessagePage({super.key});

  @override
  State<MessagePage> createState() => _MessagePageState();
}

class _MessagePageState extends State<MessagePage> {
  @override
  void initState() {
    super.initState();
    // Initial load
    context.read<MessagingBloc>().add(LoadConversationsEvent());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ensure we reload if we come back and state is empty
    final state = context.read<MessagingBloc>().state;
    if (state.conversations.isEmpty && !state.isLoading) {
      context.read<MessagingBloc>().add(LoadConversationsEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MessagingBloc, MessagingState>(
      builder: (context, state) {
        if (state.isLoading && state.conversations.isEmpty) {
          return const LottieLoading();
        }

        final conversations = state.conversations;

        if (conversations.isEmpty && state.error != null) {
          final connStatus = context.read<ConnectivityBloc>().state.status;
          final isOffline = connStatus == ConnectivityStatus.disconnected;

          return ModernErrorScreen(
            title: isOffline ? 'No Internet' : 'Something went',
            isOffline: isOffline,
            subtitle: isOffline
                ? 'Please check your internet connection and try again'
                : 'Failed to load your conversations. Please try again.',
            icon: isOffline
                ? Icons.wifi_off_rounded
                : Icons.chat_bubble_outline_rounded,
            onRetry: () {
              context.read<MessagingBloc>().add(LoadConversationsEvent());
            },
          );
        }

        if (conversations.isEmpty && !state.isLoading) {
          return const ModernEmptyState(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'Silence is Golden',
            subtitle:
                'But talking is better. Start a conversation with someone today!',
          );
        }

        if (conversations.isNotEmpty) {
          return _buildConversationList(conversations);
        }

        return const LottieLoading();
      },
    );
  }

  Widget _buildConversationList(List<ConversationEntity> conversations) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Messages",
            style: getCustomTitleText(fontSize: 24).copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.2),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.separated(
              itemCount: conversations.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return _buildConversationCard(conversations[index]);
              },
            ),
          ),
          const SizedBox(height: 80), // Bottom padding for nav bar
        ],
      ),
    );
  }

  Widget _buildConversationCard(ConversationEntity conversation) {
    return InkWell(
      onTap: () {
        final currentUser = FirebaseAuth.instance.currentUser;
        final otherUserId = conversation.participants.firstWhere(
          (id) => id != currentUser?.uid,
          orElse: () => '',
        );

        if (otherUserId.isNotEmpty) {
          context.push('/chat-screen', extra: {
            'receiverId': otherUserId,
            'receiverName': conversation.otherUserName ?? 'Unknown',
            'receiverProfile': conversation.otherUserProfilePic ?? '',
          }).then((_) {
            if (context.mounted) {
              context.read<MessagingBloc>().add(LoadConversationsEvent());
            }
          });
        }
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primaryColor, width: 1.5),
              ),
              child: CircleAvatar(
                radius: 26,
                backgroundImage: conversation.otherUserProfilePic != null &&
                        conversation.otherUserProfilePic!.isNotEmpty
                    ? NetworkImage(conversation.otherUserProfilePic!)
                    : null,
                backgroundColor: Colors.grey[800],
                child: (conversation.otherUserProfilePic == null ||
                        conversation.otherUserProfilePic!.isEmpty)
                    ? const Icon(Icons.person, color: Colors.white70)
                    : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conversation.otherUserName ?? 'Unknown',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    conversation.lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: conversation.unreadCount > 0
                          ? Colors.white
                          : Colors.white60,
                      fontWeight: conversation.unreadCount > 0
                          ? FontWeight.w600
                          : FontWeight.normal,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  DateFormat('hh:mm a').format(conversation.lastTimestamp),
                  style: TextStyle(
                      fontSize: 12, color: Colors.white.withOpacity(0.5)),
                ),
                const SizedBox(height: 8),
                if (conversation.unreadCount > 0)
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${conversation.unreadCount}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
