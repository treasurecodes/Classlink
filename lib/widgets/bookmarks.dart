import 'package:classlink/controllers/user_controller.dart';
import 'package:classlink/data/models/post_model.dart';
import 'package:classlink/data/models/user_model.dart';
import 'package:classlink/widgets/post_card.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Bookmarks extends StatelessWidget {
  Bookmarks({super.key});
  final currentUserId = Get.find<UserController>().user.value!.id;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bookmarks')),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUserId)
            .collection('bookmarks')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No bookmarks yet.'));
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final bookmark = snapshot.data!.docs[index];
              return FutureBuilder(
                future: FirebaseFirestore.instance
                    .collection('posts')
                    .doc(bookmark.id)
                    .get(),
                builder: (context, postSnapshot) {
                  if (!postSnapshot.hasData) {
                    return const SizedBox();
                  }
                  if (!postSnapshot.data!.exists) {
                    return const SizedBox();
                  }
                  final post = PostModel.fromMap(
                    postSnapshot.data!.data() as Map<String, dynamic>,
                  );

                  return FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance
                        .collection('users')
                        .doc(post.userId)
                        .get(),
                    builder: (context, userSnapshot) {
                      if (!userSnapshot.hasData) {
                        return const SizedBox();
                      }
                      final user = UserModel.fromJson(
                        userSnapshot.data!.data() as Map<String, dynamic>,
                      );

                      return PostCard(post: post, user: user);
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
