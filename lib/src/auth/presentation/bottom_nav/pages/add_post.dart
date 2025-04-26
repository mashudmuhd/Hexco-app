import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

class AddPostPage extends StatefulWidget {
  const AddPostPage({super.key});

  @override
  State<AddPostPage> createState() => _AddPostPageState();
}

class _AddPostPageState extends State<AddPostPage> {
  final ImagePicker _imagePicker = ImagePicker();
  final FilePicker _filePicker = FilePicker.platform;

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
        // Handle image upload
        debugPrint('Image path: ${image.path}');
        _showUploadSuccess('Image uploaded successfully');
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
        // Handle video upload
        debugPrint('Video path: ${video.path}');
        _showUploadSuccess('Video uploaded successfully');
      }
    } catch (e) {
      _showUploadError('Failed to pick video: ${e.toString()}');
    }
  }

  Future<void> _pickDocument() async {
    try {
      final FilePickerResult? result = await _filePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.path != null) {
          // Handle PDF upload
          debugPrint('PDF path: ${file.path}');
          _showUploadSuccess('PDF uploaded successfully');
        }
      }
    } on PlatformException catch (e) {
      _showUploadError('Platform error: ${e.toString()}');
    } catch (e) {
      _showUploadError('Failed to pick document: ${e.toString()}');
    }
  }

  void _showUploadSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _showUploadError(String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.only(bottom: 80),
          children: [
            // Your main content
          ],
        ),
        Positioned(
          bottom: 20,
          right: 20,
          child: FloatingActionButton(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            backgroundColor: Colors.blue,
            elevation: 4,
            onPressed: _showUploadOptions,
            child: const Icon(Icons.add, size: 30),
          ),
        ),
      ],
    );
  }
}