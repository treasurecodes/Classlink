import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';

class CommentController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final isSending = false.obs;

  Future<void> addCommennt({
    required String postId,
    required String text,
  }) async {
    final trimmedText = text.trim();
    if (trimmedText.isEmpty) return;
    try {
      isSending.value = true;

      final user = _auth.currentUser;
      if (user == null) {
        Get.snackbar('Error', 'You must be logged in to comment.');
        return;
      }

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists) {
        Get.snackbar('Error', 'User profile not found.');
        return;
      }
      final userData = userDoc.data()!;
      final postRef = _firestore.collection('posts').doc(postId);
      final commentRef = postRef.collection('comments').doc();

      await _firestore.runTransaction((transaction) async {
        transaction.set(commentRef, {
          'id': commentRef.id,
          'user_id': user.uid,
          'full_name': userData['full_name'],
          'username': userData['username'],
          'profile_image': userData['profile_image'],
          'text': trimmedText,
          'created_at': DateTime.now().toIso8601String(),
        });
        transaction.update(postRef, {
          'comments_count': FieldValue.increment(1),
        });
      });

      // Notify the post owner — fire-and-forget, never notify yourself
      final postDoc = await postRef.get();
      final postOwnerId = postDoc.data()?['user_id'] as String?;

      if (postOwnerId != null && postOwnerId != user.uid) {
        final notifRef = _firestore
            .collection('users')
            .doc(postOwnerId)
            .collection('notifications')
            .doc(); // each comment is distinct, so auto-ID is correct here

        await notifRef.set({
          'id': notifRef.id,
          'type': 'comment',
          'post_id': postId,
          'from_user_id': user.uid,
          'from_user_name': userData['full_name'],
          'from_user_image': userData['profile_image'],
          'preview_text': trimmedText.length > 80
              ? '${trimmedText.substring(0, 80)}...'
              : trimmedText,
          'is_read': false,
          'created_at': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isSending.value = false;
    }
  }
}