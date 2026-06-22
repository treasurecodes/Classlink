import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

class SchoolId extends StatefulWidget {
  final Function(File file) onFileSelected;
  const SchoolId({super.key, required this.onFileSelected});

  @override
  State<SchoolId> createState() => _SchoolIdState();
}

class _SchoolIdState extends State<SchoolId> {
  File? selectedFile;
  final ImagePicker picker = ImagePicker();


  Widget buildPreview() {
  if (selectedFile == null) return const SizedBox();

  final filePath = selectedFile!.path.toLowerCase();

  /// IMAGE PREVIEW
  if (filePath.endsWith('.jpg') ||
      filePath.endsWith('.jpeg') ||
      filePath.endsWith('.png')) {
    return Image.file(
      selectedFile!,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
    );
  }

  /// PDF PREVIEW
      return Container(
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.picture_as_pdf, size: 50, color: Colors.red),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                selectedFile!.path.split('/').last,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }

  // pick image from camera or gallery
  Future<void> pickImage(ImageSource source) async {
    final XFile? image = await picker.pickImage(source: source);

    if (image != null) {
      setState(() {
        selectedFile = File(image.path);
      });

      widget.onFileSelected(selectedFile!);
    }
  }

  // pick  pdf or image
  Future<void> pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'png', 'jpeg', 'pdf'],
    );

    if (result != null) {
      setState(() {
        selectedFile = File(result.files.single.path!);
      });
    }

    widget.onFileSelected(selectedFile!);
  }

  void showPickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Take Photo"),
                onTap: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo),
                title: const Text("Choose from gallery"),
                onTap: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.picture_as_pdf),
                title: const Text("Upload PDF"),
                onTap: () {
                  Navigator.pop(context);
                  pickFile();
                },
              ),
            ],
          ),
        );
      },
    );
    

    
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 29),
        const Text("Upload School ID"),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: showPickerOptions,
          child: Container(
            height: 240,
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(12),
            ),
            child: selectedFile == null
                ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.upload_file, size: 35),
                      SizedBox(height: 8),
                      Text("Tap to upload School Id"),
                    ],
                  )
                : Stack(
                    children: [
                      ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: buildPreview(),
          ),
          Positioned(
            right: 5,
            top: 5,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.red),
              onPressed: () {
                setState(() {
                  selectedFile = null;
                });
              },
            ),
          )
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

