class NotificationModel {
  final String image;
  final String username;
  final String message;
  final String time;
  final bool showFollowButton;
  final bool isFollowing;

  NotificationModel({
    required this.image,
    required this.username,
    required this.message,
    required this.time,
    this.showFollowButton = false,
    this.isFollowing = false,
  });

}
