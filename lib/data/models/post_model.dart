import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String id;
  final String userId;
  final String fullName;
  final String username;
  final String profileImage;

  final String departmentId;
  final String departmentName;

  final String universityId;
  final String universityName;

  final String content;
  final String imageUrl;
  final String videoUrl;

  final int likesCount;
  final int commentsCount;

  final String visibility; // 'public', 'university', 'department'
  final String mediaType; // 'image' or 'video'
  final Timestamp createdAt;
  final List<Map<String, dynamic>> taggedUsers;

  PostModel({
    required this.id,
    required this.userId,
    required this.fullName,
    required this.username,
    required this.profileImage,
    required this.departmentId,
    required this.departmentName,
    required this.universityId,
    required this.universityName,
    required this.content,
    required this.imageUrl,
    required this.likesCount,
    required this.commentsCount,
    this.visibility = 'public',
    required this.createdAt,
    required this.videoUrl,
    required this.mediaType,
    this.taggedUsers = const [],
  });

  factory PostModel.fromMap(Map<String, dynamic> map) {
    return PostModel(
      id: map['id'] ?? '',
      userId: map['user_id'] ?? '',
      fullName: map['full_name'] ?? '',
      username: map['username'] ?? '',
      profileImage: map['profile_image'] ?? '',
      departmentId: map['department_id'] ?? '',
      departmentName: map['department_name'] ?? '',
      universityId: map['university_id'] ?? '',
      universityName: map['university_name'] ?? '',
      content: map['content'] ?? '',
      imageUrl: map['image_url'] ?? '',
      videoUrl: map['video_url'] ?? '',
      likesCount: map['likes_count'] ?? 0,
      commentsCount: map['comments_count'] ?? 0,
      visibility: map['visibility'] ?? 'public',
      mediaType: map['media_type'] ?? 'image',
      taggedUsers: List<Map<String, dynamic>>.from(map['tagged_users'] ?? []),
      createdAt: map['created_at'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'full_name': fullName,
      'username': username,
      'profile_image': profileImage,
      'department_id': departmentId,
      'department_name': departmentName,
      'university_id': universityId,
      'university_name': universityName,
      'content': content,
      'image_url': imageUrl,
      'video_url': videoUrl,
      'media_type': mediaType,
      'likes_count': likesCount,
      'comments_count': commentsCount,
      'visibility': visibility,
      'created_at': createdAt,
      'tagged_users': taggedUsers,
    };
  }
}
