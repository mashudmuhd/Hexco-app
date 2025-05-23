import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hexco_app/core/configs/style_manager/font_style.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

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

  Future<void> _showUploadOptions() async {
    await showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildUploadOption(
              icon: Icons.image,
              color: Colors.blue,
              label: 'Upload Image',
              onTap: () => _pickImage(ImageSource.gallery),
            ),
            _buildUploadOption(
              icon: Icons.videocam,
              color: Colors.red,
              label: 'Upload Video',
              onTap: () => _pickVideo(ImageSource.gallery),
            ),
            const SizedBox(height: 8),
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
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
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(label),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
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
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _showUploadError(String error) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PostBloc, PostState>(
      listener: (context, state) {
        if (state is PostCreated) {
          _showUploadSuccess('Post Created Successfully!');
        }
        if (state is PostError) {
          _showUploadError(state.message);
        }
      },
      builder: (context, state) {
        return Stack(
          children: [
            ListView(
              padding: const EdgeInsets.only(bottom: 100),
              children: [
                if (_pickedFilePath != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 80),
                    child: Card(
                      margin: const EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            Stack(
                              children: [
                                _isVideo
                                    ? Container(
                                  height: 200,
                                  width: double.infinity,
                                  color: Colors.black26,
                                  child: const Center(child: Icon(Icons.videocam, size: 50)),
                                )
                                    : Image.file(
                                  File(_pickedFilePath!),
                                  height: 200,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: GestureDetector(
                                    onTap: _clearPickedFile,
                                    child: const CircleAvatar(
                                      backgroundColor: Colors.black54,
                                      child: Icon(Icons.close, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _captionController,
                              decoration: const InputDecoration(
                                hintText: 'Enter caption...',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: _uploadPost,
                              child:  Text('Post',style: getRegularTextStyle(fontColor: Colors.white),),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
              ],
            ),
            Positioned(
              bottom: 20,
              right: 20,
              child: FloatingActionButton(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                backgroundColor: Colors.white,
                elevation: 4,
                onPressed: _showUploadOptions,
                child: const Icon(Icons.add, size: 30),
              ),
            ),
            if (state is PostLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),
          ],
        );
      },
    );
  }
}


