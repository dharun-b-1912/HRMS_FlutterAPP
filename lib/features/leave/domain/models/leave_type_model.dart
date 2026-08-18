class LeaveTypeModel {
  final String id;
  final String companyId;
  final String name;
  final String code;
  final String description;
  final bool allowsHalfDay;
  final bool requiresAttachment;

  const LeaveTypeModel({
    required this.id,
    required this.companyId,
    required this.name,
    required this.code,
    required this.description,
    this.allowsHalfDay = true,
    this.requiresAttachment = false,
  });

  factory LeaveTypeModel.fromJson(Map<String, dynamic> json) {
    return LeaveTypeModel(
      id: json['id'] as String,
      companyId: json['company_id'] as String? ?? '',
      name: json['name'] as String,
      code: json['code'] as String,
      description: json['description'] as String? ?? '',
      allowsHalfDay: json['allows_half_day'] as bool? ?? true,
      requiresAttachment: json['requires_attachment'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'name': name,
      'code': code,
      'description': description,
      'allows_half_day': allowsHalfDay,
      'requires_attachment': requiresAttachment,
    };
  }
}
