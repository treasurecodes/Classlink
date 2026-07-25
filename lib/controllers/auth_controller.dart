import 'dart:io';

import 'package:classlink/data/models/user_model.dart';
import 'package:classlink/screens/home.dart';
import 'package:classlink/screens/login.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:firebase_storage/firebase_storage.dart';

class AuthController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  final isLoading = false.obs;
  final isPasswordHidden = true.obs;
  final isConfirmPasswordHidden = true.obs;

  User? get currentUser => _auth.currentUser;

  Future<void> saveStudentVerification({
    required String universityName,
    required String universityId,
    required String departmentName,
    required String departmentId,
    required String departmentKey,
    required String level,
    File? schoolIdFile,
  }) async {
    try {
      isLoading.value = true;

      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('No logged in user found');
      }

      String schoolIdImageUrl = '';
      String verificationStatus = 'unverified';

      if (schoolIdFile != null) {
        final storageRef = _storage
            .ref()
            .child('school_ids')
            .child(user.uid)
            .child('${DateTime.now().millisecondsSinceEpoch}.jpg');
        await storageRef.putFile(schoolIdFile);
        schoolIdImageUrl = await storageRef.getDownloadURL();
        verificationStatus = 'pending';
      }

      await _firestore.collection('users').doc(user.uid).update({
        'university_name': universityName,
        'university_id': universityId,
        'department_name': departmentName,
        'department_key': departmentKey,
        'level': level,
        'schoolIdImageUrl': schoolIdImageUrl,
        'verificationStatus': verificationStatus,
        'needsVerificationReminder': schoolIdFile == null,
        'isProfileComplete': true,
      });

      Get.snackbar('Success', 'Student details saved successfully');
      Get.offAll(() => const Home());
    } on FirebaseException catch (e) {
      Get.snackbar('Firebsae Error', e.message ?? 'Something went wrong');
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> skipStudentVerification() async {
    try {
      isLoading.value = true;

      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('No logged in user found');
      }

      await _firestore.collection('users').doc(user.uid).update({
        'verificationStatus': 'unverified',
        'needsVerificationReminder': true,
        'isProfileComplete': true,
      });

      Get.offAll(() => const Home());
    } on FirebaseException catch (e) {
      Get.snackbar('Firebase Error', e.message ?? 'Something went wrong');
    } catch (e) {
      Get.snackbar('Firebase Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> signUp({
    required String fullName,
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;

      final UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password.trim(),
          );

      final user = userCredential.user;

      if (user == null) {
        Get.snackbar('Error', 'User was not created');
        return false;
      }

      await user.updateDisplayName(fullName.trim());

      final newUser = UserModel(
        id: user.uid,
        fullName: fullName.trim(),
        username: username.trim(),
        email: email.trim(),
        universityName: '',
        universityId: '',
        faculty: '',
        departmentName: '',
        departmentId: '',
        departmentKey: '',
        level: '',

        // Verification info
        schoolIdImageUrl: '',
        verificationStatus: 'unverified',
        needsVerificationReminder: true,
        isAcademicProfileComplete: false,

        bio: '',
        profileImage: '',
        followersCount: 0,
        followingCount: 0,
        isOnline: true,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(user.uid).set(newUser.toJson());

      Get.offAll(() => const Home());
      Get.snackbar('Success', 'Account created successfully');
      return true;
    } on FirebaseAuthException catch (e) {
      String message = 'Signup failed';

      if (e.code == 'weak-password') {
        message = 'The password is too weak';
      } else if (e.code == 'email-already-in-use') {
        message = 'That email is already in use';
      } else if (e.code == 'invalid-email') {
        message = 'Invalid email address';
      }

      Get.snackbar('Signup Error', e.message.toString());
      return false;
    } catch (e) {
      Get.snackbar('Error', e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> login({required String email, required String password}) async {
    try {
      isLoading.value = true;

      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      Get.snackbar('Success', 'Login successful');
      Get.offAll(() => const Home());
    } on FirebaseAuthException catch (e) {
      String message = 'Login failed';

      if (e.code == 'user-not-found') {
        message = 'No user found for that email';
      } else if (e.code == 'wrong-password') {
        message = 'Incorrect password';
      } else if (e.code == 'invalid-email') {
        message = 'Invalid email address';
      } else if (e.code == 'invalid-credential') {
        message = 'Invalid email or password';
      }

      Get.snackbar('Login Error', message);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

Future<void> signOut() async {
  await _auth.signOut();  // sign out FIRST
  Get.offAll(() => Login());
}
}
