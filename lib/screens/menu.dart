import 'package:classlink/controllers/auth_controller.dart';
import 'package:classlink/controllers/user_controller.dart';
import 'package:classlink/screens/my_profile.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Menu extends StatelessWidget {
  const Menu({super.key});

  @override
  Widget build(BuildContext context) {
    final UserController userController = Get.find<UserController>();
    final AuthController  authController = Get.find<AuthController>();

    return Obx(() {
      final user = userController.user.value;

      if (user == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return Scaffold(
        appBar: AppBar(toolbarHeight: 10),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15.0),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14.0),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundImage:
                              (user.profileImage.isNotEmpty &&
                                  user.profileImage.startsWith('http'))
                              ? NetworkImage(user.profileImage)
                              : const NetworkImage(
                                  "https://heroesvillains.com/cdn/shop/files/TSAALYDMPU_2.jpg?v=1774549267",
                                ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          user.fullName,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () {
                            authController.signOut();
                          },
                          label: Text(
                            'Logout',
                            style: TextStyle(color: Colors.red),
                          ),
                          icon: const Icon(
                            Icons.exit_to_app,
                            size: 18,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Row(
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (ctx) => MyProfile()),
                        );
                      },
                      child:  Expanded(
                      child: buildMenuItem(
                        Icons.account_circle_outlined,
                        'My Profile',
                      ),
                    ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: buildMenuItem(
                        Icons.bookmark_border,
                        'Bookmarks',
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: buildMenuItem(
                        Icons.groups_rounded,
                        'Groups',
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10.0,
                            vertical: 14.0,
                          ),
                          child: Column(
                            children: [Icon(Icons.settings), Text('Settings')],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: buildMenuItem(
                        Icons.policy_outlined,
                        'Help & Support',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: buildMenuItem(
                        Icons.policy_outlined,
                        'Terms & Policies',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget buildMenuItem(IconData icon, String text) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon),
            const SizedBox(height: 5),
            Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
