import 'dart:io';

import 'package:classlink/controllers/profile_controller.dart';
import 'package:classlink/controllers/user_controller.dart';
import 'package:classlink/data/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shimmer/shimmer.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key});

  @override
  _EditProfileState createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  final UserController userController = Get.find<UserController>();
  final ProfileController profileController = Get.find<ProfileController>();

  late TextEditingController nameController;
  late TextEditingController usernameController;
  late TextEditingController bioController;
  late TextEditingController emailController;

  final List<String> departments = [
    'Computer Science',
    'Medicine and surgery',
    'Accounting',
    'Business Administration',
    'Electrical Engineering',
    'Mechanical Engineering',
    'Software Engineering',
    'Data Science',
    'Civil Engineering',
    'Psychology',
    'Economics',
    'Political Science',
    'Information Technology',
  ];

  String? selectedDepartment;

  final List<String> universities = [
    "UOE",
    "Ignatius Ajuru University",
    "Michael & Cecilia Ibru University",
    "University of Lagos",
    "University of Ibadan",
    "Obafemi Awolowo University",
    "University of Nigeria, Nsukka",
    "Ahmadu Bello University",
  ];

  String? selectedUniversity;
  String? selectedLevel;
  String? existingImage;
  String? pickedImage;

  @override
  void initState() {
    super.initState();
    final user = userController.user.value;

    nameController = TextEditingController(text: user?.fullName ?? '');
    usernameController = TextEditingController(text: user?.username ?? '');
    bioController = TextEditingController(text: user?.bio ?? '');
    emailController = TextEditingController(text: user?.email ?? '');
    selectedDepartment = user?.departmentName;
    selectedUniversity = user?.universityName;
    selectedLevel = user?.level;
    existingImage = user?.profileImage;
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        pickedImage = picked.path;
      });
    }
  }

  Future<void> _saveProfile() async {
    String? finalImageUrl = userController.user.value?.profileImage;

    // if user picked a new image, upload it
    if (pickedImage != null) {
      finalImageUrl = await profileController.uploadImage(pickedImage!);
    }
    await profileController.updateProfile(
      fullName: nameController.text.trim(),
      username: usernameController.text.trim(),
      bio: bioController.text.trim(),
      email: emailController.text.trim(),
      universityName: selectedUniversity ?? '',
      level: selectedLevel ?? '',
      department: selectedDepartment ?? '',
      profileImageUrl: finalImageUrl,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    usernameController.dispose();
    bioController.dispose();
    emailController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
        toolbarHeight: 40,
        title: Text("Edit Profile"),
      ),
      body: Obx(() {
        final user = userController.user.value;

        if (user == null) {
          return Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              margin: const EdgeInsets.only(bottom: 15),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.white,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 10,
                              width: 120,
                              color: Colors.white,
                            ),
                            const SizedBox(height: 6),
                            Container(
                              height: 10,
                              width: 80,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    height: 10,
                    width: double.infinity,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 10,
                    width: double.infinity * 0.7,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    height: 200,
                    width: double.infinity,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          );
        }
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: pickImage,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundImage: pickedImage != null
                            ? FileImage(File(pickedImage!))
                            : (user.profileImage.isNotEmpty &&
                                  user.profileImage.startsWith('http'))
                            ? NetworkImage(user.profileImage)
                            : const NetworkImage(
                                "https://heroesvillains.com/cdn/shop/files/TSAALYDMPU_2.jpg?v=1774549267",
                              ),
                      ),
                      Positioned(
                        top: 25,
                        right: 25,
                        child: Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(184, 19, 109, 182),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.edit,
                            size: 23,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),
                Text('Name'),
                TextFormField(
                  controller: nameController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: Colors.red),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text('Username'),
                TextFormField(
                  controller: usernameController,
                  autocorrect: false,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: Colors.red),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text('Bio'),
                TextFormField(
                  controller: bioController,
                  maxLines: 4,
                  minLines: 3,
                  maxLength: 250,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    hintText: 'Tell us about yourself',
                  ),
                ),
                const SizedBox(height: 9),
                Text('Email'),
                TextFormField(
                  controller: emailController,
                  autocorrect: false,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: Colors.red),
                    ),
                    hintText: 'enter your email address',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your email address';
                    }
                    return null;
                  },
                  onSaved: (val) {},
                ),
                const SizedBox(height: 12),
                Text('University'),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),

                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                  ),
                  value: universities.contains(selectedUniversity)
                      ? selectedUniversity
                      : null,
                  items: universities.map((university) {
                    return DropdownMenuItem<String>(
                      value: university,
                      child: Text(university),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedUniversity = value;
                    });
                  },
                ),
                const SizedBox(height: 12),
                Text('Level'),
                const SizedBox(height: 6),
                LayoutBuilder(
                  builder: (context, constraints) {
                    return SizedBox(
                      width: constraints.maxWidth,
                      child: DropdownButtonFormField<String>(
                        value: selectedLevel,
                        isExpanded: true,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),

                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.grey),
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: '100',
                            child: Text('100 Level'),
                          ),
                          DropdownMenuItem(
                            value: '200',
                            child: Text('200 Level'),
                          ),
                          DropdownMenuItem(
                            value: '300',
                            child: Text('300 Level'),
                          ),
                          DropdownMenuItem(
                            value: '400',
                            child: Text('400 Level'),
                          ),
                          DropdownMenuItem(
                            value: '500',
                            child: Text('500 Level'),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            selectedLevel = value;
                          });
                        },
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                Text('Department'),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                  ),
                  value: selectedDepartment,
                  items: departments.map((department) {
                    return DropdownMenuItem<String>(
                      value: department,
                      child: Text(department),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedDepartment = value;
                    });
                  },
                ),
                const SizedBox(height: 20),
                Center(
                  child: ElevatedButton(
                    onPressed: _saveProfile,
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
        );
      }),
    );
  }
}
