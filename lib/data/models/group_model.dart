class GroupModel {
  final String id;
  final String name;
  final String description;
  final String adminId;
  final List<String> memberIds;
  final String type; // university, department, cross_university_department
  final String? universityId;
  final String? departmentKey;
  final String imageUrl;

  GroupModel({
    required this.id,
    required this.name,
    required this.description,
    required this.adminId,
    required this.memberIds,
    required this.type,
    this.universityId,
    this.departmentKey,
    required this.imageUrl,
  });
}
