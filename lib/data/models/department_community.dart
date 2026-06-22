class DepartmentCommunityModel {
  final String id;
  final String departmentKey;
  final String title;
  final String description;
  final List<String> memberIds;

  DepartmentCommunityModel({
    required this.id,
    required this.departmentKey,
    required this.title,
    required this.description,
    required this.memberIds,
  });
}
