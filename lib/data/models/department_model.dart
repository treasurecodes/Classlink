class DepartmentModel {
  final String id;
  final String name;
  final String faculty;
  final String universityId;
  final String departmentKey;
  final String description;

  DepartmentModel({
    required this.id,
    required this.name,
    required this.faculty,
    required this.universityId,
    required this.departmentKey,
    required this.description,
  });

  factory DepartmentModel.fromJson(Map<String, dynamic> json) {
    return DepartmentModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      faculty: json['faculty'] ?? '',
      universityId: json['university_id'] ?? '',
      departmentKey: json['department_key'] ?? '',
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson(){
    return {
      'id': id,
      'name': name,
      'faculty': faculty,
      'university_id': universityId,
      'department_key': departmentKey,
      'description': description,
    };
  }
}
