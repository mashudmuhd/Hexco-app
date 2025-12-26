import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hexco_app/src/skills/domain/entities/skill_user_entity.dart';

class UserResultCard extends StatelessWidget {
  final SkillUserEntity user;

  const UserResultCard({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: GestureDetector(
        onTap: () {
          context.push('/user-profile/${user.userId}', extra: user);
        },
        child: Row(
          children: [
            // User Avatar
            CircleAvatar(
              radius: 25,
              backgroundColor: Colors.purple.shade700,
              child: const Icon(
                Icons.person,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: 12),
            // User Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.fullName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.skill,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            // Message Icon
            IconButton(
              onPressed: () {
                // Navigate to chat with this user
                context.push('/chat-screen', extra: {
                  'receiverId': user.userId,
                  'receiverName': user.fullName,
                  'receiverProfile': '',
                });
              },
              icon: const Icon(
                Icons.chat_bubble_outline,
                color: Colors.purple,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
