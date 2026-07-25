import 'package:classlink/controllers/feed_controller.dart';
import 'package:classlink/controllers/user_controller.dart';
import 'package:classlink/data/models/user_model.dart';
import 'package:classlink/widgets/mediagrid_widget.dart';
import 'package:classlink/widgets/post_card.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

class OthersProfile extends StatefulWidget {
  final String userId;

  const OthersProfile({super.key, required this.userId});

  @override
  State<OthersProfile> createState() => _OthersProfileState();
}

class _OthersProfileState extends State<OthersProfile> {
  final FeedController feedController = Get.find<FeedController>();
  final currentUser = Get.find<UserController>().user.value;

  Future<UserModel?> getUser() async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.userId)
        .get();
    if (doc.exists) {
      return UserModel.fromJson(doc.data()!);
    }
    return null;
  }

  Future<void> sendFriendRequest(String me, String other) async {
    await FirebaseFirestore.instance
        .collection('friend_requests')
        .doc('${me}_$other')
        .set({
          'senderId': me,
          'recieverId': other,
          'status': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
        });
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = Get.find<UserController>().user.value;
    if (currentUser == null) {
      return const SizedBox.shrink();
    }
    return FutureBuilder(
      future: getUser(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data!;

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            body: CustomScrollView(
              slivers: [
                /// ================= APP BAR =================
                SliverAppBar(
                  pinned: true,
                  title: Text("${user.username}'s Profile"),
                  leading: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade500),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(Icons.arrow_back_ios_outlined),
                    ),
                  ),
                ),

                /// ================= PROFILE HEADER =================
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 40,
                              backgroundImage:
                                  (user.profileImage.isNotEmpty &&
                                      user.profileImage.startsWith('http'))
                                  ? NetworkImage(user.profileImage)
                                  : const NetworkImage(
                                      "https://heroesvillains.com/cdn/shop/files/TSAALYDMPU_2.jpg",
                                    ),
                            ),
                            const SizedBox(width: 15),

                            _statBox("Posts", feedController.posts.where((post) => post.userId == user.id).length.toString()),
                            const SizedBox(width: 15),
                            _statBox(
                              "Followers",
                              user.followersCount.toString(),
                            ),
                            const SizedBox(width: 15),
                            _statBox(
                              "Following",
                              user.followingCount.toString(),
                            ),
                          ],
                        ),

                        const SizedBox(height: 15),

                        Text(
                          user.fullName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          '@${user.username}',
                          style: const TextStyle(
                            color: Color(0xFF0044FF),
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          user.bio.isNotEmpty ? user.bio : "No bio available",
                        ),

                        const SizedBox(height: 10),

                        _infoRow(Icons.email, user.email),
                        _infoRow(Icons.school, user.universityName),
                        _infoRow(Icons.leaderboard, user.level),
                        _infoRow(Icons.account_balance, user.departmentName),

                        Row(
                          children: [
                            Obx(() {
                              final currentUser =
                                  Get.find<UserController>().user.value;

                              if (currentUser == null) {
                                return const SizedBox.shrink();
                              }

                              return StreamBuilder<DocumentSnapshot>(
                                stream: FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(currentUser.id)
                                    .collection('following')
                                    .doc(user.id)
                                    .snapshots(),
                                builder: (context, snapshot) {
                                  final isFollowing =
                                      snapshot.data?.exists ?? false;
                                  return ElevatedButton(
                                    onPressed: () async {
                                      if (isFollowing) {
                                        await Get.find<UserController>()
                                            .unfollowUser(
                                              currentUser.id,
                                              user.id,
                                            );
                                      } else {
                                        await Get.find<UserController>()
                                            .followUser(
                                              currentUser.id,
                                              user.id,
                                            );
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isFollowing
                                          ? Colors.grey
                                          : const Color(0xFF0044FF),
                                    ),
                                    child: Text(
                                      isFollowing ? 'Following' : 'Follow',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  );
                                },
                              );
                            }),

                            const SizedBox(width: 12),
                            StreamBuilder<DocumentSnapshot>(
                              stream: FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(currentUser.id)
                                  .collection('friends')
                                  .doc(user.id)
                                  .snapshots(),
                              builder: (context, friendSnapshot) {
                                final isFriend =
                                    friendSnapshot.data?.exists ?? false;
                                if (isFriend) {
                                  return ElevatedButton(
                                    onPressed: () {},
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                    ),
                                    child: const Text(
                                      "Friends",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  );
                                }

                                return StreamBuilder<DocumentSnapshot>(
                                  stream: FirebaseFirestore.instance
                                      .collection('friend_requests')
                                      .doc("${currentUser.id}_${user.id}")
                                      .snapshots(),
                                  builder: (context, snapshot) {
                                    final requestExists =
                                        snapshot.data?.exists ?? false;

                                    return ElevatedButton(
                                      onPressed: () async {
                                        if (!requestExists) {
                                          await sendFriendRequest(
                                            currentUser.id,
                                            user.id,
                                          );
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: requestExists
                                            ? Colors.grey
                                            : const Color(0xFF0044FF),
                                      ),
                                      child: Text(
                                        requestExists
                                            ? "Request Sent"
                                            : "Send Request",
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 15),
                      ],
                    ),
                  ),
                ),

                /// ================= STICKY TAB BAR =================
                /// ================= STICKY TAB BAR =================
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverTabBarDelegate(
                    const TabBar(
                      labelColor: Colors.black,
                      unselectedLabelColor: Colors.grey,
                      indicatorColor: Color(0xFF0044FF),
                      tabs: [
                        Tab(text: 'Posts'),
                        Tab(text: 'Media'),
                      ],
                    ),
                  ),
                ),

                /// ================= TAB CONTENT =================
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height,
                    child: TabBarView(
                      children: [
                        /// POSTS
                        Obx(() {
                          final posts = feedController.posts
                              .where((post) => post.userId == user.id)
                              .toList();

                          if (posts.isEmpty) {
                            return const Center(child: Text("No posts yet"));
                          }

                          return ListView.builder(
                            padding: EdgeInsets.zero,
                            physics: const ClampingScrollPhysics(),
                            itemCount: posts.length,
                            itemBuilder: (context, index) {
                              return PostCard(post: posts[index], user: user);
                            },
                          );
                        }),

                        /// MEDIA
                        MediaGridWidget(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _statBox(String label, String count) {
    return Column(
      children: [
        Text(count, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.black)),
      ],
    );
  }

  Widget _infoRow(IconData icon, String text) {
    if (text.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(color: Colors.grey.shade800)),
        ],
      ),
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _SliverTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: Colors.white, child: tabBar);
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return false;
  }
}
