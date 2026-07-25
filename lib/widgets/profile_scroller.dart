import 'package:cached_network_image/cached_network_image.dart';
import 'package:classlink/screens/story.dart';
import 'package:classlink/screens/write_story.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileScroller extends StatefulWidget {
  const ProfileScroller({Key? key}) : super(key: key);

  @override
  State<ProfileScroller> createState() => _ProfileScrollerState();
}

class _ProfileScrollerState extends State<ProfileScroller> {
  Future<List<Map<String, String>>>? _friendsFuture;
  List<String> _lastFriendIds = [];

  Future<List<Map<String, String>>> _fetchFriendsData(
    List<String> friendIds,
  ) async {
    if (friendIds.isEmpty) return [];

    final futures = friendIds.map(
      (id) => FirebaseFirestore.instance.collection('users').doc(id).get(),
    );

    final docs = await Future.wait(futures);

    return docs
        .where((doc) => doc.exists)
        .map((doc) {
          final data = doc.data() ?? {};
          return {
            'id': doc.id,
            'profile_image': (data['profile_image'] ?? '') as String,
          };
        })
        .where((item) => item['profile_image']!.isNotEmpty)
        .toList();
  }

  void _updateFutureIfNeeded(List<String> friendIds) {
    if (!listEquals(_lastFriendIds, friendIds)) {
      _lastFriendIds = List<String>.from(friendIds);
      _friendsFuture = _fetchFriendsData(friendIds);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return const SizedBox(
        height: 130,
        child: Center(child: Text('No user logged in')),
      );
    }

    return SizedBox(
      height: 130,
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .collection('friends')
            .snapshots(),
        builder: (context, friendSnapshot) {
          if (friendSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (friendSnapshot.hasError) {
            return const Center(child: Text('Failed to load friends'));
          }

          final friendIds =
              friendSnapshot.data?.docs.map((doc) => doc.id).toList() ?? [];

          _updateFutureIfNeeded(friendIds);

          return FutureBuilder<List<Map<String, String>>>(
            future: _friendsFuture,
            builder: (context, imageSnapshot) {
              if (imageSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (imageSnapshot.hasError) {
                return const Center(child: Text('Failed to load images'));
              }

              final friends = imageSnapshot.data ?? [];

              return ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  Container(
                    width: 90,
                    margin: const EdgeInsets.only(right: 10, left: 5),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: InkWell(
                        onTap: () => Get.to(() => const WriteStory()),
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(8),
                          child: const Icon(Icons.add, color: Colors.white),
                        ),
                      ),
                    ),
                  ),

                  if (friends.isEmpty)
                    Container(
                      width: 120,
                      alignment: Alignment.center,
                      child: const Text('No friends yet'),
                    ),

                  ...friends.map((friend) {
                    return GestureDetector(
                      onTap: () {
                        Get.to(() => Story(userId: friend['id']!));
                      },
                      child: Container(
                        width: 90,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          image: DecorationImage(
                            image: CachedNetworkImageProvider(
                              friend['profile_image']!,
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              );
            },
          );
        },
      ),
    );
  }
}