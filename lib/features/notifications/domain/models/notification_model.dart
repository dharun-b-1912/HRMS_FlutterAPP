class NotificationModel {
  final String id;
  final String companyId;
  final String employeeId;
  final String type;
  final String title;
  final String message;
  final String sourceModule;
  final String? referenceType;
  final String? referenceId;
  final String priority;
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    this.companyId = 'TEST-COMPANY-001',
    this.employeeId = 'EMP001',
    required this.type,
    required this.title,
    required this.message,
    required this.sourceModule,
    this.referenceType,
    this.referenceId,
    this.priority = 'Normal',
    required this.isRead,
    this.readAt,
    required this.createdAt,
  });

  String get dateGroup {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final notifDate = DateTime(createdAt.year, createdAt.month, createdAt.day);

    if (notifDate == today) {
      return 'TODAY';
    } else if (notifDate == yesterday) {
      return 'YESTERDAY';
    } else {
      return 'EARLIER';
    }
  }

  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24 && createdAt.day == now.day) {
      final hour = createdAt.hour.toString().padLeft(2, '0');
      final minute = createdAt.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    } else if (difference.inDays < 2) {
      return 'Yesterday';
    } else {
      return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
    }
  }

  NotificationModel copyWith({
    bool? isRead,
    DateTime? readAt,
  }) {
    return NotificationModel(
      id: id,
      companyId: companyId,
      employeeId: employeeId,
      type: type,
      title: title,
      message: message,
      sourceModule: sourceModule,
      referenceType: referenceType,
      referenceId: referenceId,
      priority: priority,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt,
    );
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String,
      companyId: json['company_id'] as String? ?? '',
      employeeId: json['employee_id'] as String? ?? '',
      type: json['type'] as String? ?? 'System',
      title: json['title'] as String? ?? 'Notification',
      message: json['message'] as String? ?? '',
      sourceModule: json['source_module'] as String? ?? 'System',
      referenceType: json['reference_type'] as String?,
      referenceId: json['reference_id'] as String?,
      priority: json['priority'] as String? ?? 'Normal',
      isRead: json['is_read'] as bool? ?? false,
      readAt: json['read_at'] != null ? DateTime.parse(json['read_at'] as String) : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'employee_id': employeeId,
      'type': type,
      'title': title,
      'message': message,
      'source_module': sourceModule,
      'reference_type': referenceType,
      'reference_id': referenceId,
      'priority': priority,
      'is_read': isRead,
      'read_at': readAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}
