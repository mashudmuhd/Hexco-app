import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/comment_model.dart';

abstract class CommentRemoteDataSource {
  Future<void> addComment(CommentModel comment);
  Stream<List<CommentModel>> getComments(String postId);
}

class CommentRemoteDataSourceImpl implements CommentRemoteDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<void> addComment(CommentModel comment) async {
    final postRef = _firestore.collection('posts').doc(comment.postId);

    // Use an atomic transaction to add comment and increment count
    return _firestore.runTransaction((transaction) async {
      // 1. Add comment to subcollection
      final commentRef = postRef.collection('comments').doc();
      transaction.set(commentRef, comment.toFirestore());

      // 2. Increment comment count on post
      transaction.update(postRef, {
        'comments': FieldValue.increment(1),
      });
    });
  }

  @override
  Stream<List<CommentModel>> getComments(String postId) {
    return _firestore
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => CommentModel.fromFirestore(doc, postId))
          .toList();
    });
  }
}
