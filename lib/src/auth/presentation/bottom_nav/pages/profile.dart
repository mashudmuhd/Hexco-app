import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hexco_app/common/widgets/rounded_container_card/rounded_container_card.dart';
import 'package:hexco_app/core/configs/style_manager/font_style.dart';
import 'package:hexco_app/core/configs/theme/app_colors.dart';
import '../../../../../core/auth_service.dart';
import '../../../../../service_locator.dart';
import '../../../../user_profile/data/models/profile_model.dart';
import '../../../../user_profile/presentation/bloc/profile_cubit.dart';
import '../../../data/sources/auth_firebase_service.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});


  Future<void> _logout(BuildContext context) async {
    try {
      // Show confirmation dialog
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) =>
            AlertDialog(
              title: const Text('Confirm Logout'),
              content: const Text('Are you sure you want to logout?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Logout'),
                ),
              ],
            ),
      );

      if (confirm == true) {
        await sl<AuthFirebaseService>().logout();
        if (context.mounted) {
          // Navigate to splash which will redirect based on auth state
          context.go('/splash');
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logout failed: $e')),
        );
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    // Get the user ID from AuthService
    final authService = sl<AuthService>();
    final userId = authService.getUserId();
    print("currect user$userId");
  
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: BlocProvider(
        create: (context) =>
        ProfileCubit()
          ..getProfile(userId!),
        child: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            if (state is ProfileLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is ProfileError) {
              return Center(child: Text(state.message));
            } else if (state is ProfileLoaded) {
              return _buildProfileContent(context, state.profile);
            }
            return _buildProfileContent(context, null);
          },
        ),
      ),
    );
  }
  Widget _buildProfileContent(BuildContext context, ProfileModel? profile) {
    String profileName =profile!.fullName;
    String skill =profile!.skill;
    return ListView(
      children: [
        Text("PROFILE", style: getCustomTitleText(fontSize: 30),),
        const SizedBox(height: 70,),
        Row(
          children: [
            const CircleAvatar(
              radius: 40,
              child: Icon(Icons.person_outline),
            ),
            const SizedBox(width: 30.0),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profileName, style: getRegularTextStyle(),),
                Text(skill, style: getRegularTextStyle(),),
              ],
            )
          ],
        ),
        const SizedBox(height: 30,),
        const RoundedContainerCard(child: Text("data")),
        const SizedBox(height: 20,),
        Text("Phone Number : 00000000", style: getRegularTextStyle(),),
        const SizedBox(height: 10,),
        Text("Address : 00000000", style: getRegularTextStyle(),),
        const SizedBox(height: 20,),
        RoundedContainerCard(child: Text("Skills",
          style: getCustomTitleText(
              fontSize: 20, fontColor: AppColors.primaryColor),)),
        const SizedBox(height: 10,),
        Text(skill, style: getRegularTextStyle(),),
        const SizedBox(height: 10,),
        InkWell(
            onTap: () => _logout(context),
            child: Text("Logout", style: getRegularTextStyle(),)),


      ],
    );
  }
}