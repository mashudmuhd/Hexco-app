import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hexco_app/core/auth_service.dart';
import 'package:hexco_app/service_locator.dart';
import 'package:hexco_app/src/chat/domain/entities/message_entity.dart';
import 'package:hexco_app/src/chat/presentation/bloc/messaging_bloc_bloc.dart';

class ChatScreen extends StatelessWidget {
  ChatScreen({super.key});

  final TextEditingController _messageController = TextEditingController();
  final ValueNotifier<bool> _canSend = ValueNotifier(false);
  final ScrollController _scrollController = ScrollController();

  void _listenToInput() {
    _canSend.value = _messageController.text.trim().isNotEmpty;
  }

  void _sendMessage(BuildContext context, String receiverId) {
    final text = _messageController.text.trim();
    if (text.isNotEmpty) {
      context.read<MessagingBloc>().add(
            SendMessageEvent(receiverId: receiverId, content: text),
          );
      _messageController.clear();
      _canSend.value = false;

      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Get receiver info from GoRouter extra
    final extra = GoRouterState.of(context).extra as Map<String, dynamic>?;
    final receiverId = extra?['receiverId'] ?? '';
    final receiverName = extra?['receiverName'] ?? 'Unknown';
    final receiverProfile = extra?['receiverProfile'] ?? '';

    // Get sender ID from GetIt (not Provider!)
    final senderId = sl<AuthService>().getUserId() ?? '';

    // Load messages on build
    context.read<MessagingBloc>().add(LoadMessagesEvent(otherUserId: receiverId));

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: receiverProfile.isNotEmpty
                  ? NetworkImage(receiverProfile)
                  : null,
              child: receiverProfile.isEmpty
                  ? const Icon(Icons.person)
                  : null,
            ),
            const SizedBox(width: 12),
            Text(receiverName),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<MessagingBloc, MessagingState>(
              builder: (context, state) {
                if (state is MessagingLoading) {
                  return Center(child: CircularProgressIndicator());
                } else if (state is MessagingError) {
                  return Center(child: Text(state.message));
                } else if (state is MessagesLoadedStream) {
                  return StreamBuilder<List<MessageEntity>>(
                    stream: state.messagesStream,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      } else if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return Center(child: Text('No messages.'));
                      } else {
                        final messages = snapshot.data!;
                        return ListView.builder(
                          controller: _scrollController,
                          itemCount: messages.length,
                          itemBuilder: (context, index) {
                            final message = messages[index];
                            return ListTile(
                              title: Text(message.content),
                              subtitle: Text('Sent by: ${message.senderId}'),
                            );
                          },
                        );
                      }
                    },
                  );
                } else {
                  return Container();
                }
              },
            ),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: _canSend,
            builder: (context, canSend, _) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                color: Colors.grey[200],
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        onChanged: (_) => _listenToInput(),
                        decoration: InputDecoration(
                          hintText: 'Type a message...',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      backgroundColor: canSend ? Colors.blue : Colors.grey,
                      child: IconButton(
                        icon: const Icon(Icons.send, color: Colors.white),
                        onPressed: canSend
                            ? () => _sendMessage(context, receiverId)
                            : null,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
