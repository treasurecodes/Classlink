import 'dart:io';

import 'package:classlink/controllers/story_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

class WriteStory extends StatefulWidget {
  const WriteStory({super.key});

  @override
  State<WriteStory> createState() => _WriteStoryState();
}

class _WriteStoryState extends State<WriteStory> {
  final FocusNode _focusNode = FocusNode();
  final TextEditingController captionController = TextEditingController();
  final StoryController storyController = Get.find<StoryController>();
  final ImagePicker _picker = ImagePicker();

  File? selectedMediaFile;
  String? mediaType; // 'image' or 'video'
  VideoPlayerController? _videoController;

  @override
  void dispose() {
    _focusNode.dispose();
    captionController.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _setupVideoPreview(File file) async {
    await _videoController?.dispose();
    _videoController = VideoPlayerController.file(file);
    await _videoController!.initialize();
    await _videoController!.setLooping(true);
    await _videoController!.play();
    if (mounted) setState(() {});
  }

  Future<void> pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (pickedFile == null) return;

    await _videoController?.dispose();
    _videoController = null;

    setState(() {
      selectedMediaFile = File(pickedFile.path);
      mediaType = 'image';
    });
  }

  Future<void> pickVideo() async {
    final XFile? pickedFile = await _picker.pickVideo(
      source: ImageSource.gallery,
    );

    if (pickedFile == null) return;

    final file = File(pickedFile.path);

    setState(() {
      selectedMediaFile = file;
      mediaType = 'video';
    });

    await _setupVideoPreview(file);
  }

  Future<void> submitStory() async {
    final success = await storyController.postMediaStory(
      mediaFile: selectedMediaFile,
      mediaType: mediaType,
      text: captionController.text,
    );

    if (success) {
      Get.back();
      Get.snackbar('Success', 'Story posted successfully');
    }
  }

  Widget _buildPreview() {
    if (selectedMediaFile == null) {
      return GestureDetector(
        onTap: () => _focusNode.requestFocus(),
        child: Container(
          color: const Color(0xFF1E4ED8),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: TextField(
            controller: captionController,
            focusNode: _focusNode,
            maxLines: null,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              height: 1.5,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: "Type here...",
              hintStyle: TextStyle(color: Colors.white70, fontSize: 22),
            ),
          ),
        ),
      );
    }
    if (mediaType == 'image') {
      return SizedBox.expand(
        child: Image.file(selectedMediaFile!, fit: BoxFit.cover),
      );
    }

    if (mediaType == 'video') {
      if (_videoController == null || !_videoController!.value.isInitialized) {
        return Container(
          color: Colors.black,
          child: const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        );
      }

      return GestureDetector(
        onTap: () {
          if (_videoController!.value.isPlaying) {
            _videoController!.pause();
          } else {
            _videoController!.play();
          }
          setState(() {});
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _videoController!.value.size.width,
                  height: _videoController!.value.size.height,
                  child: VideoPlayer(_videoController!),
                ),
              ),
            ),
            if (!_videoController!.value.isPlaying)
              Container(
                decoration: const BoxDecoration(
                  color: Colors.black45,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(14),
                child: const Icon(
                  Icons.play_arrow,
                  color: Colors.white,
                  size: 40,
                ),
              ),
          ],
        ),
      );
    }
    return Container(color: const Color(0xFF1E4ED8));
  }

  @override
  Widget build(BuildContext context) {
    final bool hasMedia = selectedMediaFile != null;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(toolbarHeight: 1, backgroundColor: Colors.white),
      body: Stack(
        children: [
          Positioned.fill(child: _buildPreview()),
          Positioned(
            top: 10,
            left: 20,
            child: CircleAvatar(
              backgroundColor: Colors.black,
              child: IconButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ),
          ),

          Positioned(
            bottom: 90,
            left: 25,
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: IconButton(
                    onPressed: pickImage,
                    icon: Icon(Icons.image),
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: IconButton(
                    onPressed: pickVideo,
                    icon: Icon(Icons.videocam, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            bottom: 30,
            left: 20,
            right: 90,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(28),
              ),
              child: TextField(
                controller: captionController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: hasMedia ? 'Add a caption...' : 'Type here...',
                  hintStyle: const TextStyle(color: Colors.white70),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 30,
            right: 25,
            child: Obx(() {
              return Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white),
                ),
                child: IconButton(
                  onPressed: storyController.isPosting.value
                      ? null
                      : submitStory,
                  icon: storyController.isPosting.value
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send, color: Colors.white),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
