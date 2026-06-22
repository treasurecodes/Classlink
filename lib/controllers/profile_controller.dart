import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  var isLoading = false.obs;

  Future<void> updateProfile({
    required String fullName,
    required String username,
    required String bio,
    required String email,
    required String universityName,
    required String level,
    required String department,
    String? profileImageUrl,
  }) async {
    try {
      isLoading.value = true;

      final uid = _auth.currentUser?.uid;

      await _firestore.collection('users').doc(uid).update({
        'full_name': fullName,
        'username': username,
        'bio': bio,
        'email': email,
        'university_name': universityName,
        'level': level,
        'department_name': department,
        if (profileImageUrl != null) 'profile_image': profileImageUrl,
      });
      Get.snackbar("Success", "Profile updated successfully", );

    } catch (e) {
      Get.snackbar("Error", "Failed to update profile");
    }
  }

    Future<String> uploadImage(String filePath) async {
    final file = File(filePath);

    final ref = FirebaseStorage.instance
        .ref()
        .child('profile_images/${_auth.currentUser!.uid}.jpg');

    await ref.putFile(file);

    return await ref.getDownloadURL(); // MUST be this
  }
}
