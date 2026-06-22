import 'dart:io';

import 'package:classlink/controllers/auth_controller.dart';
import 'package:classlink/widgets/school_id.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StudentVerification extends StatefulWidget {
  const StudentVerification({super.key});

  @override
  State<StudentVerification> createState() => _StudentVerificationState();
}

class _StudentVerificationState extends State<StudentVerification> {
  final AuthController authController = Get.find<AuthController>();
  String? selectedUniversity;
  String? selectedDepartment;
  String? selectedLevel;
  File? schoolIdFile;

  final List<String> universities = [
    "University of Lagos",
    "University of Ibadan",
    "Obafemi Awolowo University",
    "University of Nigeria, Nsukka",
    "Ahmadu Bello University",
  ];

  final List<String> departments = [
    "Computer Science",
    "Law",
    "Medicine and surgery",
    "Accounting",
    "Mass Communication",
    "Business Administration",
    "Electrical Engineering",
    "Mechanical Engineering",
  ];

  final List<String> levels = [
    '100',
    '200',
    '300',
    '400',
    '500',
    '600',
    '700',
    '800',
    'Postgraduate',
  ];

  String generateStableId(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll('&', 'and')
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
  }

  Future<void> _submit() async {
    if (selectedUniversity == null || selectedUniversity!.trim().isEmpty) {
      Get.snackbar('Required', 'Please select your university');
      return;
    }

    if (selectedDepartment == null || selectedDepartment!.trim().isEmpty) {
      Get.snackbar('Required', 'Please select your department');
      return;
    }

    if (selectedLevel == null || selectedLevel!.trim().isEmpty) {
    Get.snackbar('Required', 'Please select your level');
    return;
  }


    final universityId = generateStableId(selectedUniversity!);
    final departmentId = generateStableId(selectedDepartment!);
    final departmentKey = departmentId;

    await authController.saveStudentVerification(
      universityName: selectedUniversity!,
      universityId: universityId,
      departmentName: selectedDepartment!,
      departmentId: departmentId,
      departmentKey: departmentKey,
      level: selectedLevel!,
      schoolIdFile: schoolIdFile,
    );
  }

  Future<void> _skip() async {
    await authController.skipStudentVerification();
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
            child: Icon(Icons.arrow_back),
          ),
        ),
        title: Text('Student Verification'),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: Center(
              child: GestureDetector(
                onTap: _skip,
                child: Text(
                  "Skip",
                  style: TextStyle(fontSize: 16, color: Color(0xFF0044FF)),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(top: 16.0, left: 25, right: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Text('Please fill and upload required documents'),
              const SizedBox(height: 24),
              Text('Select University / Institution'),
              const SizedBox(height: 3),
              DropdownButtonFormField(
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                value: selectedUniversity,
                items: universities.map((String university) {
                  return DropdownMenuItem(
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

              const SizedBox(height: 20),

              const Text('Select Department'),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                value: selectedDepartment,
                hint: const Text('Choose your department'),
                items: departments.map((String department) {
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

              const Text('Select Level'),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                value: selectedLevel,
                hint: const Text('Choose your level'),
                items: levels.map((String level) {
                  return DropdownMenuItem<String>(
                    value: level,
                    child: Text(level),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedLevel = value;
                  });
                },
              ),

              const SizedBox(height: 10),

              SchoolId(
                onFileSelected: (file) {
                  schoolIdFile = file;
                },
              ),
              const SizedBox(height: 10),
               Center(
                child: Obx(() {
                  return ElevatedButton(
                    onPressed: authController.isLoading.value ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF0044FF),
                      fixedSize: Size(320, 60),
                    ),
                    child: authController.isLoading.value
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            "Continue",
                            style: TextStyle(color: Colors.white),
                          ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
