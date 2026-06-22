import 'package:classlink/controllers/post_controller.dart';
import 'package:classlink/controllers/user_controller.dart';
import 'package:classlink/data/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CreatePost extends StatefulWidget {
  const CreatePost({super.key});

  @override
  State<CreatePost> createState() => _CreatePostState();
}

class _CreatePostState extends State<CreatePost> {
  final PostController postControllerX = Get.find<PostController>();

  final UserController userController = Get.find<UserController>();
  final TextEditingController postController = TextEditingController();
  UserModel? user;

  @override
  void initState() {
    super.initState();
    user = userController.user.value;
  }

  void post() async {
    if (postController.text.trim().isEmpty) return;
    if (user == null) return;

    await postControllerX.createPost(
      content: postController.text.trim(),
      imageUrl: postControllerX.mediaType.value == 'image'
          ? postControllerX.mediaUrl.value
          : '',
      videoUrl: postControllerX.mediaType.value == 'video'
          ? postControllerX.mediaUrl.value
          : '',
      user: {
        "id": user!.id,
        "full_name": user!.fullName,
        "username": user!.username,
        "profile_image": user!.profileImage,
        "department_id": user!.departmentId,
        "department_name": user!.departmentName,
        "university_id": user!.universityId,
        "university_name": user!.universityName,
      },
    );

    postController.clear();
    if (!mounted) return;
    Navigator.pop(context);
    Get.snackbar("Success", "Post created successfully");
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final user = userController.user.value;

      if (user == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () {
              Navigator.pop(context); // Navigate back
            },
            icon: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade500, width: 1),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(Icons.arrow_back_ios_outlined),
            ),
          ),
          title: Text("New Post"),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                const SizedBox(height: 16),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundImage:
                          (user.profileImage.isNotEmpty &&
                              user.profileImage.startsWith('http'))
                          ? NetworkImage(user.profileImage)
                          : const NetworkImage(
                              "https://heroesvillains.com/cdn/shop/files/TSAALYDMPU_2.jpg?v=1774549267",
                            ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      user.fullName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: postController,
                        maxLines: 5,
                        minLines: 5,
                        decoration: InputDecoration(
                          hintText: "What's on your mind?",
                          hintStyle: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 18,
                          ),
                          border: InputBorder.none,
                        ),
                      ),

                      Obx(() {
                        final controller = postControllerX;

                        if (controller.mediaUrl.isEmpty) {
                          return const SizedBox();
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Stack(
                              children: [
                                // IMAGE PREVIEW
                                if (controller.mediaType.value == "image")
                                  Image.network(
                                    controller.mediaUrl.value,
                                    height: 200,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),

                                // VIDEO PREVIEW (better UI)
                                if (controller.mediaType.value == "video")
                                  Container(
                                    height: 200,
                                    width: double.infinity,
                                    color: Colors.black,
                                    child: const Center(
                                      child: Icon(
                                        Icons.play_circle_fill,
                                        color: Colors.white,
                                        size: 70,
                                      ),
                                    ),
                                  ),

                                // REMOVE BUTTON (important UX improvement)
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: GestureDetector(
                                    onTap: () {
                                      controller.mediaUrl.value = "";
                                      controller.mediaType.value = "";
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: Colors.black54,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      Row(
                        children: [
                          InkWell(
                            onTap: () {
                              PostController.instance.pickImage();
                            },
                            child: const Row(
                              children: [
                                Icon(Icons.photo, color: Color(0xFF0044FF)),
                                SizedBox(width: 8),
                                Text(
                                  "Gallery",
                                  style: TextStyle(
                                    color: Color(0xFF0044FF),
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 5),

                          InkWell(
                            onTap: () {
                              PostController.instance.pickVideo();
                            },
                            child: const Row(
                              children: [
                                Icon(Icons.videocam, color: Color(0xFF0044FF)),
                                SizedBox(width: 8),
                                Text(
                                  "Video",
                                  style: TextStyle(
                                    color: Color(0xFF0044FF),
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 5),

                          InkWell(
                            onTap: () {
                              // Tag people
                            },
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.local_offer,
                                  color: Color(0xFF0044FF),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  "Tag People",
                                  style: TextStyle(
                                    color: Color(0xFF0044FF),
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 190),
                Center(
                  child: ElevatedButton(
                    onPressed: post,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF0044FF),
                      fixedSize: Size(300, 50),
                    ),
                    child: Text('Save', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
