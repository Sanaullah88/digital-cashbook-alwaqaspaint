class SiteSettingsModel {
  final String id;
  final String siteName;
  final String phone;
  final String logo;
  final String updatedAt;

  SiteSettingsModel({
    required this.id,
    required this.siteName,
    required this.phone,
    required this.logo,
    required this.updatedAt,
  });

  factory SiteSettingsModel.fromJson(Map<String, dynamic> json) {
    return SiteSettingsModel(
      id: json['_id'] as String? ?? '',
      siteName: json['siteName'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      logo: json['logo'] as String? ?? '',
      updatedAt: json['updatedAt'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'siteName': siteName,
      'phone': phone,
      'logo': logo,
      'updatedAt': updatedAt,
    };
  }
}
