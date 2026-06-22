import 'dart:async';

import 'package:classlink/data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class UserController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final Rxn<UserModel> user = Rxn<UserModel>();
  final RxBool isLoading = false.obs;

  StreamSubscription<DocumentSnapshot>? _userSubscription;
  StreamSubscription<User?>? _authSubscription;

  @override
  void onInit() {
    super.onInit();

    _authSubscription = _auth.authStateChanges().listen((firebaseUser) {
      if (firebaseUser == null) {
        user.value = null;
        _userSubscription?.cancel();
        return;
      }

      _listenToUserDoc(firebaseUser.uid);
    });
  }

  void _listenToUserDoc(String uid) {
    isLoading.value = true;

    _userSubscription?.cancel();

    _userSubscription = _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .listen((doc) {
          if (doc.exists && doc.data() != null) {
            user.value = UserModel.fromJson(doc.data()!);
          }
          isLoading.value = false;
        });
  }

  Future<void> followUser(String myId, String otherId) async {
    final firestore = FirebaseFirestore.instance;

    final batch = firestore.batch();

    final myFollowingRef = firestore
        .collection('users')
        .doc(myId)
        .collection('following')
        .doc(otherId);

    final theirFollowerRef = firestore
        .collection('users')
        .doc(otherId)
        .collection('followers')
        .doc(myId);

    final myRef = firestore.collection('users').doc(myId);
    final otherRef = firestore.collection('users').doc(otherId);

    batch.set(myFollowingRef, {'createdAt': FieldValue.serverTimestamp()});

    batch.set(theirFollowerRef, {'createdAt': FieldValue.serverTimestamp()});

    // update counters
    batch.update(otherRef, {'followers_count': FieldValue.increment(1)});

    batch.update(myRef, {'following_count': FieldValue.increment(1)});

    await batch.commit();
  }

  Future<void> unfollowUser(String myId, String otherId) async {
    final firestore = FirebaseFirestore.instance;

    final batch = firestore.batch();

    final myFollowingRef = firestore
        .collection('users')
        .doc(myId)
        .collection('following')
        .doc(otherId);

    final theirFollowerRef = firestore
        .collection('users')
        .doc(otherId)
        .collection('followers')
        .doc(myId);

    final myRef = firestore.collection('users').doc(myId);
    final otherRef = firestore.collection('users').doc(otherId);

    batch.delete(myFollowingRef);
    batch.delete(theirFollowerRef);

    // update counters
    batch.update(otherRef, {'followers_count': FieldValue.increment(-1)});

    batch.update(myRef, {'following_count': FieldValue.increment(-1)});

    await batch.commit();
  }

 
  @override
  void onClose() {
    _authSubscription?.cancel();
    _userSubscription?.cancel();
    super.onClose();
  }
}
