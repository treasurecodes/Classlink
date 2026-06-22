import 'dart:io';

import 'package:classlink/data/models/post_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class PostController extends GetxController {
  static PostController get instance => Get.find();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage storage = FirebaseStorage.instance;

  RxBool isLoading = false.obs;

  RxString mediaUrl = ''.obs;
  RxString mediaType = ''.obs; // image or video

  final ImagePicker _picker = ImagePicker();

  Future<void> createPost({
    required String content,
    required String imageUrl,
    required String videoUrl,
    required Map<String, dynamic> user,
    String visibility = 'public',
  }) async {
    try {
      isLoading.value = true;
      String postId = _firestore.collection('posts').doc().id;

      String mediaType = 'none';
      if (imageUrl.isNotEmpty) {
        mediaType = 'image';
      } else if (videoUrl.isNotEmpty) {
        mediaType = 'video';
      }

      PostModel post = PostModel(
        id: postId,
        userId: user['id'],
        fullName: user['full_name'],
        username: user['username'],
        profileImage: user['profile_image'],
        departmentId: user['department_id'],
        departmentName: user['department_name'],
        universityId: user['university_id'],
        universityName: user['university_name'],
        content: content,
        imageUrl: imageUrl,
        videoUrl: videoUrl,
        likesCount: 0,
        commentsCount: 0,
        visibility: visibility,
        createdAt: Timestamp.now(),
        mediaType: mediaType,
      );

      await _firestore.collection('posts').doc(postId).set(post.toMap());
    } catch (e) {
      Get.snackbar("Error", e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pickImage() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if(file == null) return;

    await uploadFile(File(file.path), "image");
  }

  Future<void> pickVideo() async{
    final XFile? file = await _picker.pickVideo(source: ImageSource.gallery);

    if(file == null) return;
    await uploadFile(File(file.path), "video");
  }

  Future<void> uploadFile(File file, String type) async{
    try{
      isLoading.value = true;

      String fileName = "${DateTime.now().millisecondsSinceEpoch}.${type == "image" ? "jpg" : "mp4"}";

      Reference ref = storage.ref().child("posts/$type/$fileName");

      UploadTask uploadTask = ref.putFile(file);
      TaskSnapshot snapshot = await uploadTask;

      String downloadUrl = await snapshot.ref.getDownloadURL();
      mediaUrl.value = downloadUrl;
      mediaType.value = type;
    }catch(e){
      Get.snackbar("Error", e.toString());
  }finally{
      isLoading.value = false;
    }
  }



}
