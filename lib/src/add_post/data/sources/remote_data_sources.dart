import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloudinary/cloudinary.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hexco_app/src/add_post/domain/entities/add_post_entity.dart';

import '../../../../common/failure.dart';
import '../models/post_model.dart';

abstract class PostRemoteDataSource {
  Future<String> uploadMedia({
    required String filePath,
    required String userId,
    required bool isVideo,
  });

  Future<void> createPost(PostModel post);

  Stream<List<PostEntity>> getApprovedPosts();
  Stream<List<PostEntity>> getUserPosts(String userId);

  Future<void> toggleLike(String postId, String userId);
  Future<void> deletePost(String postId);
  Future<void> updatePost(String postId, String text);
}

class PostRemoteDataSourceImpl implements PostRemoteDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final Cloudinary _cloudinary;

  PostRemoteDataSourceImpl({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
    required Cloudinary cloudinary,
  })  : _firestore = firestore,
        _auth = auth,
        _cloudinary = cloudinary;

  @override
  Future<String> uploadMedia({
    required String filePath,
    required String userId,
    required bool isVideo,
  }) async {
    try {
      final response = await _cloudinary.upload(
        file: filePath,
        resourceType: isVideo
            ? CloudinaryResourceType.video
            : CloudinaryResourceType.image,
        folder: 'posts/$userId',
      );

      if (response.secureUrl == null) {
        throw const ServerFailure(
            'Upload failed: Cloudinary returned a null URL. Check your connection.');
      }

      return response.secureUrl!;
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Upload failed: ${e.toString()}');
    }
  }

  @override
  Future<void> createPost(PostModel post) async {
    try {
      // Get current user data
      final userDoc =
          await _firestore.collection('users').doc(post.userId).get();
      final userData = userDoc.data() as Map<String, dynamic>;
      final userName = userDoc.data()?['fullName'] ?? 'Unknown';
      // Create post with user name
      final postData = post.toMap()..['userName'] = userName;
      await _firestore.collection('posts').doc(post.id).set(postData);
    } catch (e) {
      throw ServerFailure('Failed to create post: $e');
    }
  }

  @override
  Stream<List<PostEntity>> getApprovedPosts() {
    final currentUserId = _auth.currentUser?.uid ?? '';

    return _firestore
        .collection('posts')
        .where('isApproved', isEqualTo: true)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PostModel.fromFirestore(doc))
            .map((model) => model.toEntity())
            .where((post) =>
                post.userId != currentUserId) // Filter out current user's posts
            .toList())
        .handleError((error) {
      throw ServerFailure(error.toString());
    });
  }

  @override
  Stream<List<PostEntity>> getUserPosts(String userId) {
    return _firestore
        .collection('posts')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => PostModel.fromFirestore(doc)).toList());
  }

  @override
  Future<void> toggleLike(String postId, String userId) async {
    try {
      final postRef = _firestore.collection('posts').doc(postId);
      final post = await postRef.get();
      final likes = List<String>.from(post['likes'] ?? []);

      if (likes.contains(userId)) {
        await postRef.update({
          'likes': FieldValue.arrayRemove([userId]),
        });
      } else {
        await postRef.update({
          'likes': FieldValue.arrayUnion([userId]),
        });
      }
    } catch (e) {
      throw ServerFailure('Failed to toggle like: $e');
    }
  }

  @override
  Future<void> deletePost(String postId) async {
    try {
      await _firestore.collection('posts').doc(postId).delete();
    } catch (e) {
      throw ServerFailure('Failed to delete post: $e');
    }
  }

  @override
  Future<void> updatePost(String postId, String text) async {
    try {
      await _firestore.collection('posts').doc(postId).update({'text': text});
    } catch (e) {
      throw ServerFailure('Failed to update post: $e');
    }
  }
}
