class CourseModule {
  final String id;
  final String title;
  final int durationMinutes;
  final bool isCompleted;

  const CourseModule({
    required this.id,
    required this.title,
    required this.durationMinutes,
    required this.isCompleted,
  });

  factory CourseModule.fromJson(Map<String, dynamic> json) {
    return CourseModule(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Module',
      durationMinutes: json['duration_minutes'] as int? ?? 15,
      isCompleted: json['is_completed'] as bool? ?? false,
    );
  }
}

class CertificationModel {
  final String id;
  final String title;
  final String issuingAuthority;
  final String issueDate;
  final String? expiryDate;
  final String? credentialId;

  const CertificationModel({
    required this.id,
    required this.title,
    required this.issuingAuthority,
    required this.issueDate,
    this.expiryDate,
    this.credentialId,
  });
}

class LearningCourse {
  final String id;
  final String companyId;
  final String employeeId;
  final String title;
  final String category;
  final String description;
  final String instructor;
  final double durationHours;
  final double progress; // 0.0 to 1.0
  final String status; // "Not Started", "In Progress", "Completed", "Overdue"
  final String dueDate;
  final List<CourseModule> modules;

  const LearningCourse({
    required this.id,
    this.companyId = 'TEST-COMPANY-001',
    this.employeeId = 'EMP001',
    required this.title,
    required this.category,
    required this.description,
    required this.instructor,
    required this.durationHours,
    required this.progress,
    required this.status,
    this.dueDate = '30 Sep 2026',
    required this.modules,
  });

  LearningCourse copyWith({
    double? progress,
    String? status,
    List<CourseModule>? modules,
  }) {
    return LearningCourse(
      id: id,
      companyId: companyId,
      employeeId: employeeId,
      title: title,
      category: category,
      description: description,
      instructor: instructor,
      durationHours: durationHours,
      progress: progress ?? this.progress,
      status: status ?? this.status,
      dueDate: dueDate,
      modules: modules ?? this.modules,
    );
  }

  factory LearningCourse.fromJson(Map<String, dynamic> json) {
    return LearningCourse(
      id: json['id'] as String,
      companyId: json['company_id'] as String? ?? '',
      employeeId: json['employee_id'] as String? ?? '',
      title: json['title'] as String? ?? 'Learning Course',
      category: json['category'] as String? ?? 'Compliance',
      description: json['description'] as String? ?? '',
      instructor: json['instructor'] as String? ?? 'Training Team',
      durationHours: (json['duration_hours'] as num?)?.toDouble() ?? 1.0,
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'In Progress',
      dueDate: json['due_date'] as String? ?? '30 Sep 2026',
      modules: json['modules'] != null
          ? (json['modules'] as List).map((m) => CourseModule.fromJson(m as Map<String, dynamic>)).toList()
          : const [],
    );
  }

  static const defaultCourse = LearningCourse(
    id: 'course-1',
    title: 'InfoSec & Data Privacy Compliance 2026',
    category: 'Compliance',
    description: 'Mandatory annual cybersecurity and data privacy training for all employees.',
    instructor: 'Security & Compliance Team',
    durationHours: 1.5,
    progress: 0.75,
    status: 'In Progress',
    dueDate: '30 Sep 2026',
    modules: [
      CourseModule(id: 'm1', title: 'Data Handling & Classification', durationMinutes: 20, isCompleted: true),
      CourseModule(id: 'm2', title: 'Phishing Awareness & Password Hygiene', durationMinutes: 25, isCompleted: true),
      CourseModule(id: 'm3', title: 'Incident Response Reporting', durationMinutes: 15, isCompleted: false),
    ],
  );
}

class LearningDataModel {
  final List<LearningCourse> courses;
  final List<CertificationModel> certifications;

  const LearningDataModel({
    required this.courses,
    required this.certifications,
  });

  List<LearningCourse> get inProgress => courses.where((c) => c.status == 'In Progress').toList();
  List<LearningCourse> get completed => courses.where((c) => c.status == 'Completed').toList();
  List<LearningCourse> get available => courses.where((c) => c.status == 'Not Started' || c.status == 'Assigned').toList();
}
