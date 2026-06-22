class UserModel {
  final String id;
  final String fullName;
  final String username;
  final String email;
  final String universityId;
  final String universityName;
  final String faculty;
  final String departmentId;
  final String departmentName;
  final String departmentKey; // same department matching across schools
  final String level;
  final String bio;
  final String profileImage;
  final int followersCount;
  final int followingCount;
  final bool isOnline;
  final DateTime createdAt;

  final String schoolIdImageUrl;
  final String verificationStatus;
  final bool needsVerificationReminder;
  final bool isAcademicProfileComplete;  

  UserModel({
    required this.id,
    required this.fullName,
    required this.username,
    required this.email,
    required this.universityId,
    required this.universityName,
    required this.faculty,
    required this.departmentId,
    required this.departmentName,
    required this.departmentKey,
    required this.level,
    required this.bio,
    required this.profileImage,
    required this.followersCount,
    required this.followingCount,
    required this.isOnline,
    required this.createdAt,
     required this.schoolIdImageUrl,
    required this.verificationStatus,
    required this.needsVerificationReminder,
    required this.isAcademicProfileComplete,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'username': username,
      'email': email,
      'university_id': universityId,
      'university_name': universityName,
      'faculty': faculty,
      'department_id': departmentId,
      'department_name': departmentName,
      'department_key': departmentKey,
      'level': level,
      'bio': bio,
      'profile_image': profileImage,
      'followers_count': followersCount,
      'following_count': followingCount,
      'is_online': isOnline,
      'created_at': createdAt.toIso8601String(),
       'schoolIdImageUrl': schoolIdImageUrl,
      'verificationStatus': verificationStatus,
      'needsVerificationReminder': needsVerificationReminder,
      'isAcademicProfileComplete': isAcademicProfileComplete,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      fullName: json['full_name'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      universityId: json['university_id'] ?? '',
      universityName: json['university_name'] ?? '',
      faculty: json['faculty'] ?? '',
      departmentId: json['department_id'] ?? '',
      departmentName: json['department_name'] ?? '',
      departmentKey: json['department_key'] ?? '',
      level: json['level'] ?? '',
      bio: json['bio'] ?? '',
      profileImage: json['profile_image'] ?? '',
      followersCount: json['followers_count'] ?? 0,
      followingCount: json['following_count'] ?? 0,
      isOnline: json['is_online'] ?? false,
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
       schoolIdImageUrl: json['schoolIdImageUrl'] ?? '',
      verificationStatus: json['verificationStatus'] ?? 'unverified',
      needsVerificationReminder:
          json['needsVerificationReminder'] ?? true,
      isAcademicProfileComplete:
          json['isAcademicProfileComplete'] ?? false,
    );
  }
}
