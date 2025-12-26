import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hexco_app/core/configs/theme/app_colors.dart';
import 'package:hexco_app/src/chat/domain/entities/conversation_entity.dart';
import 'package:hexco_app/src/chat/presentation/bloc/messaging_bloc_bloc.dart';
import 'package:intl/intl.dart';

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
    // Ensure we reload if we come back and state is wrong
    final state = context.read<MessagingBloc>().state;
    if (state is! ConversationsLoadedStream && state is! MessagingLoading) {
      context.read<MessagingBloc>().add(LoadConversationsEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MessagingBloc, MessagingState>(
      builder: (context, state) {
        if (state is MessagingLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is ConversationsLoadedStream) {
          return StreamBuilder<List<ConversationEntity>>(
            stream: state.conversationsStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              final conversations = snapshot.data ?? [];
              if (conversations.isEmpty) {
                return const Center(child: Text('No messages yet'));
              }
              return Padding(
                padding: const EdgeInsets.only(top: 20),
                child: ListView.builder(
                  itemCount: conversations.length,
                  itemBuilder: (context, index) {
                    return _buildConversationCard(conversations[index]);
                  },
                ),
              );
            },
          );
        } else if (state is MessagingError) {
          // Retry button?
          return Center(
              child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error: ${state.message}'),
              ElevatedButton(
                  onPressed: () {
                    context.read<MessagingBloc>().add(LoadConversationsEvent());
                  },
                  child: const Text('Retry'))
            ],
          ));
        }

        // Fallback (e.g. if state is MessagesLoadedStream from chat screen)
        // We trigger reload in didChangeDependencies/postFrame, so shows loading here
        // Or we can manually force load here to be safe
        if (state is MessagesLoadedStream) {
          // Do nothing, let the ChatPage handle this state.
          // We keep the spinner or an empty container to avoid building invalid UI here
          return const Center(child: CircularProgressIndicator());
        }

        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  Widget _buildConversationCard(ConversationEntity conversation) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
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
        leading: CircleAvatar(
          radius: 24,
          backgroundImage: conversation.otherUserProfilePic != null &&
                  conversation.otherUserProfilePic!.isNotEmpty
              ? NetworkImage(conversation.otherUserProfilePic!)
              : null,
          backgroundColor: AppColors.primaryColor,
          child: (conversation.otherUserProfilePic == null ||
                  conversation.otherUserProfilePic!.isEmpty)
              ? const Icon(Icons.person, color: Colors.white)
              : null,
        ),
        title: Text(
          conversation.otherUserName ?? 'Unknown',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          conversation.lastMessage,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: conversation.unreadCount > 0 ? Colors.black : Colors.grey,
            fontWeight: conversation.unreadCount > 0
                ? FontWeight.bold
                : FontWeight.normal,
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              DateFormat('hh:mm a').format(conversation.lastTimestamp),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            if (conversation.unreadCount > 0)
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.backgroundColor, // WhatsApp Green
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${conversation.unreadCount}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
