import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hexco_app/core/auth_service.dart';
import 'package:hexco_app/core/configs/theme/app_colors.dart';
import 'package:hexco_app/service_locator.dart';
import 'package:hexco_app/src/chat/presentation/bloc/messaging_bloc_bloc.dart';
import 'package:hexco_app/src/chat/presentation/widgets/chat_bubble.dart';
import 'package:hexco_app/common/widgets/loading/lottie_loading.dart';
import 'package:hexco_app/common/widgets/empty_state/modern_empty_state.dart';
import 'package:hexco_app/common/bloc/connectivity/connectivity_bloc.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ValueNotifier<bool> _canSend = ValueNotifier(false);
  final ScrollController _scrollController = ScrollController();

  late String receiverId;
  late String receiverName;
  late String receiverProfile;
  late String senderId;

  // Flag to ensure we only load messages once per distinct receiver
  bool _isMessagesLoaded = false;

  @override
  void initState() {
    super.initState();
    // Get sender ID
    senderId = sl<AuthService>().getUserId() ?? '';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Only load if not already loaded to prevent reload on keyboard open
    if (!_isMessagesLoaded) {
      final extra = GoRouterState.of(context).extra as Map<String, dynamic>?;
      receiverId = extra?['receiverId'] ?? '';
      receiverName = extra?['receiverName'] ?? 'Unknown';
      receiverProfile = extra?['receiverProfile'] ?? '';

      if (receiverId.isNotEmpty) {
        context
            .read<MessagingBloc>()
            .add(LoadMessagesEvent(otherUserId: receiverId));
        _isMessagesLoaded = true;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: Row(
            children: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: Colors.white, size: 20),
                ),
                onPressed: () => context.pop(),
              ),
              const SizedBox(width: 4),
              CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white.withOpacity(0.1),
                backgroundImage: receiverProfile.isNotEmpty
                    ? NetworkImage(receiverProfile)
                    : null,
                child: receiverProfile.isEmpty
                    ? const Icon(Icons.person, color: Colors.white, size: 20)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  receiverName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<MessagingBloc, MessagingState>(
              builder: (context, state) {
                if (state.isLoading && state.messages.isEmpty) {
                  return const LottieLoading();
                }

                final messages = state.messages;

                if (messages.isEmpty && state.error != null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        state.error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  );
                }

                if (messages.isEmpty) {
                  return const ModernEmptyState(
                    icon: Icons.forum_outlined,
                    title: 'No Messages Yet',
                    subtitle: 'Your conversation starts here. Say hello!',
                  );
                }

                return Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.backgroundColor,
                        AppColors.primaryColor,
                      ],
                    ),
                  ),
                  child: ListView.builder(
                    reverse: true,
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      final isSentByMe = message.senderId == senderId;
                      return ChatBubble(
                        message: message,
                        isSentByMe: isSentByMe,
                        receiverName: receiverName,
                      );
                    },
                  ),
                );
              },
            ),
          ),
          Container(
            color: AppColors.primaryColor,
            child: SafeArea(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: ValueListenableBuilder<bool>(
                  valueListenable: _canSend,
                  builder: (context, canSend, _) {
                    return Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.2),
                                width: 0.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    controller: _messageController,
                                    onChanged: (_) => _listenToInput(),
                                    style: const TextStyle(color: Colors.white),
                                    decoration: const InputDecoration(
                                      hintText: 'Type a message...',
                                      hintStyle:
                                          TextStyle(color: Colors.white54),
                                      border: InputBorder.none,
                                      contentPadding:
                                          EdgeInsets.symmetric(horizontal: 10),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: canSend
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xffAB96F7),
                                      Color(0xff7553A0),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color:
                                canSend ? null : Colors.white.withOpacity(0.1),
                          ),
                          child: IconButton(
                            icon: Icon(
                              Icons.send_rounded,
                              color: canSend ? Colors.white : Colors.white24,
                              size: 20,
                            ),
                            onPressed: canSend
                                ? () => _sendMessage(context, receiverId)
                                : null,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _listenToInput() {
    _canSend.value = _messageController.text.trim().isNotEmpty;
  }

  void _sendMessage(BuildContext context, String receiverId) {
    // Check connectivity before sending
    final connectivityStatus = context.read<ConnectivityBloc>().state.status;
    if (connectivityStatus == ConnectivityStatus.disconnected) {
      // Do nothing, the global overlay will be visible and handle the error UI
      return;
    }

    final text = _messageController.text.trim();
    if (text.isNotEmpty) {
      context.read<MessagingBloc>().add(
            SendMessageEvent(receiverId: receiverId, content: text),
          );
      _messageController.clear();
      _canSend.value = false;
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
