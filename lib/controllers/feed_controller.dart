import 'package:classlink/data/models/post_model.dart';
import 'package:classlink/data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class FeedController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final RxList<PostModel> posts = <PostModel>[].obs;

  late final Stream<QuerySnapshot> _postStream;

  @override
  void onInit() {
    super.onInit();

    _postStream = _firestore
        .collection('posts')
        .orderBy('created_at', descending: true)
        .snapshots();
  }

  void startListening(UserModel user) {
    _postStream.listen((snapshot) {
      final allPosts = snapshot.docs
          .map((doc) => PostModel.fromMap(
                doc.data() as Map<String, dynamic>,
              ))
          .toList();

      posts.value = allPosts.where((post) {
        if (post.userId == user.id) return true;

        if (post.visibility == 'public') return true;

        if (post.visibility == 'department' &&
            post.departmentId == user.departmentId) {
          return true;
        }

        if (post.visibility == 'university' &&
            post.universityId == user.universityId) {
          return true;
        }

        return false;
      }).toList();
    });
  }
}