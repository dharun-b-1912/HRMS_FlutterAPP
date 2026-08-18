class Company {
  final String id;
  final String name;
  final String code;
  final String? logoUrl;
  final String? domain;

  const Company({
    required this.id,
    required this.name,
    required this.code,
    this.logoUrl,
    this.domain,
  });

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['id'] as String,
      name: json['name'] as String,
      code: json['code'] as String,
      logoUrl: json['logoUrl'] as String?,
      domain: json['domain'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'logoUrl': logoUrl,
      'domain': domain,
    };
  }
}
