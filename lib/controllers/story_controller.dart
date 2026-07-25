import 'dart:io';

import 'package:classlink/data/models/post_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';

class StoryController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  final isPosting = false.obs;

  String getContentType(String mediaType, String ext) {
    final lowerExt = ext.toLowerCase();

    if (mediaType == 'video') {
      switch (lowerExt) {
        case 'mp4':
          return 'video/mp4';
        case 'mov':
          return 'video/quicktime';
        case 'm4v':
          return 'video/x-m4v';
        case 'webm':
          return 'video/webm';
        default:
          return 'video/mp4';
      }
    } else {
      switch (lowerExt) {
        case 'jpg':
        case 'jpeg':
          return 'image/jpeg';
        case 'png':
          return 'image/png';
        case 'webp':
          return 'image/webp';
        default:
          return 'image/jpeg';
      }
    }
  }

  Stream<bool> hasActiveStory(String userId) {
    final now = DateTime.now().toIso8601String();

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('stories')
        .where('expires_at', isGreaterThan: now)
        .limit(1)
        .snapshots()
        .map((snapshot) => snapshot.docs.isNotEmpty);
  }

  Future<bool> postMediaStory({
    File? mediaFile,
    String? mediaType,
    required String text,
    String backgroundColor = '0xFF1E4ED8',
  }) async {
    try {
      final trimmedText = text.trim();

      if (mediaFile == null && trimmedText.isEmpty) {
        Get.snackbar('Empty Story', 'Please add text, image, or video');
        return false;
      }

      if (mediaFile != null && mediaType == null) {
        Get.snackbar('Error', 'Media type is missing');
        return false;
      }

      isPosting.value = true;

      final user = _auth.currentUser;
      if (user == null) {
        Get.snackbar('Error', 'No logged in user found');
        return false;
      }

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists) {
        Get.snackbar('Error', 'User profile not found');
        return false;
      }

      final userData = userDoc.data()!;
      final storyRef = _firestore
          .collection('users')
          .doc(user.uid)
          .collection('stories')
          .doc();

      String storyType = 'text';
      String mediaUrl = '';

      if (mediaFile != null && mediaType != null) {
        storyType = mediaType;
        final ext = mediaFile.path.split('.').last.toLowerCase();

        final storageRef = _storage
            .ref()
            .child('stories')
            .child(user.uid)
            .child('${storyRef.id}.$ext');

        final contentType = getContentType(mediaType, ext);
        await storageRef.putFile(
          mediaFile,
          SettableMetadata(contentType: contentType),
        );

        mediaUrl = await storageRef.getDownloadURL();
      }

      await storyRef.set({
        'id': storyRef.id,
        'user_id': user.uid,
        'full_name': userData['full_name'] ?? '',
        'username': userData['username'] ?? '',
        'profile_image': userData['profile_image'] ?? '',
        'type': storyType,
        'text': trimmedText,
        'media_url': mediaUrl,
        'background_color': backgroundColor,
        'created_at': DateTime.now().toIso8601String(),
        'expires_at': DateTime.now()
            .add(const Duration(hours: 24))
            .toIso8601String(),
        'views_count': 0,
      });

      return true;
    } catch (e) {
      Get.snackbar('Error', e.toString());
      return false;
    } finally {
      isPosting.value = false;
    }
  }

  Future<bool> shareToStory({required PostModel post}) async {
    try {
      isPosting.value = true;
      final user = _auth.currentUser;
      if (user == null) {
        Get.snackbar('Error', 'No logged in user found');
        return false;
      }

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists) {
        Get.snackbar('Error', 'User profile not found');
        return false;
      }
      final userData = userDoc.data()!;
      final storyRef = _firestore
          .collection('users')
          .doc(user.uid)
          .collection('stories')
          .doc();

    String storyType;
    String mediaUrl;

    if (post.videoUrl.isNotEmpty) {
      storyType = 'video';
      mediaUrl = post.videoUrl;
    } else if (post.imageUrl.isNotEmpty) {
      storyType = 'image';
      mediaUrl = post.imageUrl;
    } else {
      storyType = 'text';
      mediaUrl = '';
    }

      await storyRef.set({
        'id': storyRef.id,
        'user_id': user.uid,
        'full_name': userData['full_name'] ?? '',
        'username': userData['username'] ?? '',
        'profile_image': userData['profile_image'] ?? '',
        'type': storyType,
        'text': post.content,
        'media_url': mediaUrl,
        'shared_post_id': post.id,
        'shared_post_owner_id': post.userId,
        'shared_post_owner_name': post.username,
        'is_shared_post': true,
        'background_color': '0xFF1E4ED8',
        'created_at': DateTime.now().toIso8601String(),
        'expires_at': DateTime.now()
            .add(const Duration(hours: 24))
            .toIso8601String(),
        'views_count': 0,
      });
      return true;
    } catch (e) {
      Get.snackbar('Error', e.toString());
      return false;
    } finally {
      isPosting.value = false;
    }
  }
}
