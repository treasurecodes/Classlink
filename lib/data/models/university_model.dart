class UniversityModel {
  final String id;
  final String name;
  final String shortName;
  final String location;
  final String logoUrl;

  UniversityModel({
    required this.id,
    required this.name,
    required this.shortName,
    required this.location,
    required this.logoUrl,
  });

  factory UniversityModel.fromJson(Map<String, dynamic> json) {
    return UniversityModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      shortName: json['short_name'] ?? '',
      location: json['location'] ?? '',
      logoUrl: json['logo_url'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'short_name': shortName,
      'location': location,
      'logo_url': logoUrl,
    };
  }
}
