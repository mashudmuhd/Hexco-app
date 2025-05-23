import 'package:flutter/material.dart';
import 'package:hexco_app/core/configs/theme/app_colors.dart';

class MessagePage extends StatelessWidget {
  const MessagePage({super.key});

  @override
  Widget build(BuildContext context) {
    return _getMessageWidget();
  }

  Widget _getMessageWidget() {
    return ListView.builder(
      itemCount: 10, 
      itemBuilder: (context, index) {
        return _getMessageCards(index);
      },
    );
  }

  Widget _getMessageCards(int index) {
    return Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: AppColors.primaryColor,
          child: Icon(Icons.person_2_outlined,color: Colors.white,),
            radius: 24,
          ),
          title: Text('User ${index + 1}'),
          subtitle: const Text('Tap to see messages'),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                '12:30 PM',
                
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
                child: const Text(
                  '5',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      );
  }
}