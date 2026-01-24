import 'dart:io';
import 'package:cloudinary/cloudinary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hexco_app/core/configs/theme/app_colors.dart';
import 'package:hexco_app/src/user_profile/data/models/profile_model.dart';
import 'package:hexco_app/src/user_profile/presentation/bloc/profile_cubit.dart';
import 'package:hexco_app/common/widgets/notifications/app_notifications.dart';
import 'package:image_picker/image_picker.dart';
import 'package:hexco_app/service_locator.dart';

class EditProfilePage extends StatefulWidget {
  final ProfileModel profile;

  const EditProfilePage({super.key, required this.profile});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController _nameController;
  late TextEditingController _skillController;
  String? _selectedImagePath;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.fullName);
    _skillController = TextEditingController(text: widget.profile.skill);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skillController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _selectedImagePath = image.path;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'EDIT PROFILE',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.greadientBgTop, AppColors.greadientBgBottom],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 40),
                // Profile Picture with Edit Capability
                GestureDetector(
                  onTap: _pickImage,
                  child: Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Colors.white.withOpacity(0.5), width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryColor.withOpacity(0.3),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 60,
                          backgroundColor: Colors.white10,
                          backgroundImage: _selectedImagePath != null
                              ? FileImage(File(_selectedImagePath!))
                              : (widget.profile.profileImage != null &&
                                      widget.profile.profileImage!.isNotEmpty
                                  ? NetworkImage(widget.profile.profileImage!)
                                  : null) as ImageProvider?,
                          child: _selectedImagePath == null &&
                                  (widget.profile.profileImage == null ||
                                      widget.profile.profileImage!.isEmpty)
                              ? const Icon(Icons.person,
                                  size: 70, color: Colors.white)
                              : null,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: AppColors.primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.camera_alt_rounded,
                              color: Colors.white, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 50),

                // Name Field
                _buildTextField(
                  label: 'Full Name',
                  controller: _nameController,
                  icon: Icons.person_outline_rounded,
                ),
                const SizedBox(height: 24),

                // Skill Field
                _buildTextField(
                  label: 'Skill / Expertise',
                  controller: _skillController,
                  icon: Icons.work_outline_rounded,
                ),
                const SizedBox(height: 60),

                // Save Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed:
                        _isUploading ? null : () => _saveProfile(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 5,
                      shadowColor: AppColors.primaryColor.withOpacity(0.5),
                    ),
                    child: _isUploading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'SAVE CHANGES',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: InputDecoration(
              prefixIcon:
                  Icon(icon, color: Colors.white.withOpacity(0.5), size: 22),
              border: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              hintText: 'Enter your $label',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _saveProfile(BuildContext context) async {
    if (_nameController.text.trim().isEmpty) {
      AppNotifications.showPremiumSnackBar(
        context,
        'Name cannot be empty',
        isError: true,
      );
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      String? imageUrl = widget.profile.profileImage;

      if (_selectedImagePath != null) {
        final cloudinary = sl<Cloudinary>();
        final response = await cloudinary.upload(
          file: _selectedImagePath!,
          resourceType: CloudinaryResourceType.image,
          folder: 'profiles/${widget.profile.uid}',
        );
        imageUrl = response.secureUrl;
      }

      final updatedProfile = ProfileModel(
        uid: widget.profile.uid,
        fullName: _nameController.text.trim(),
        email: widget.profile.email,
        skill: _skillController.text.trim(),
        profileImage: imageUrl,
      );

      if (context.mounted) {
        await context.read<ProfileCubit>().updateProfile(updatedProfile);

        AppNotifications.showPremiumSnackBar(
          context,
          'Profile updated successfully!',
        );

        context.pop();
      }
    } catch (e) {
      if (context.mounted) {
        AppNotifications.showPremiumSnackBar(
          context,
          'Failed to update profile: $e',
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }
}
