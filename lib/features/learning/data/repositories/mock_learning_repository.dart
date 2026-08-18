import 'package:hrms_app/features/learning/domain/models/learning_model.dart';
import 'package:hrms_app/features/learning/domain/repositories/learning_repository.dart';

class MockLearningRepository implements LearningRepository {
  List<LearningCourse> _courses = [
    const LearningCourse(
      id: 'course-101',
      title: 'Information Security & POSH Compliance 2026',
      category: 'Mandatory Compliance',
      description: 'Annual mandatory training covering ISO 27001 data protection standards, workplace ethics, and POSH guidelines.',
      instructor: 'Compliance & Legal Team',
      durationHours: 1.5,
      progress: 0.75,
      status: 'In Progress',
      dueDate: '30 Sep 2026',
      modules: [
        CourseModule(id: 'm1', title: 'Data Protection & Phishing Prevention', durationMinutes: 30, isCompleted: true),
        CourseModule(id: 'm2', title: 'Workplace Ethics & Code of Conduct', durationMinutes: 30, isCompleted: true),
        CourseModule(id: 'm3', title: 'POSH Prevention & Grievance Policy', durationMinutes: 30, isCompleted: false),
      ],
    ),
    const LearningCourse(
      id: 'course-102',
      title: 'Advanced Flutter State Management with Riverpod 2.0',
      category: 'Technical Engineering',
      description: 'Master clean architecture, code generation, reactive state control, and provider overrides in enterprise Flutter applications.',
      instructor: 'Google Deepmind Tech Guild',
      durationHours: 4.0,
      progress: 1.0,
      status: 'Completed',
      dueDate: '31 May 2026',
      modules: [
        CourseModule(id: 'm1', title: 'StateNotifier vs NotifierProvider', durationMinutes: 60, isCompleted: true),
        CourseModule(id: 'm2', title: 'AsyncValue & Error Handling', durationMinutes: 90, isCompleted: true),
        CourseModule(id: 'm3', title: 'Family & AutoDispose Modifiers', durationMinutes: 90, isCompleted: true),
      ],
    ),
    const LearningCourse(
      id: 'course-103',
      title: 'AWS Cloud Native Serverless Architecture',
      category: 'Cloud & Infrastructure',
      description: 'Learn AWS Lambda, API Gateway, DynamoDB, and Cognito integrations for enterprise SaaS backends.',
      instructor: 'AWS Certified Solutions Architects',
      durationHours: 6.0,
      progress: 0.0,
      status: 'Not Started',
      dueDate: '15 Dec 2026',
      modules: [
        CourseModule(id: 'm1', title: 'Serverless Fundamentals & API Gateway', durationMinutes: 120, isCompleted: false),
        CourseModule(id: 'm2', title: 'DynamoDB Data Modeling', durationMinutes: 120, isCompleted: false),
        CourseModule(id: 'm3', title: 'Lambda Performance Optimization', durationMinutes: 120, isCompleted: false),
      ],
    ),
  ];

  final List<CertificationModel> _certifications = const [
    CertificationModel(
      id: 'cert_001',
      title: 'AWS Certified Solutions Architect – Associate',
      issuingAuthority: 'Amazon Web Services',
      issueDate: '15 Jan 2025',
      expiryDate: '15 Jan 2028',
      credentialId: 'AWS-ASA-99201',
    ),
    CertificationModel(
      id: 'cert_002',
      title: 'Information Security & Data Protection 2025',
      issuingAuthority: 'Joy Corporate Solutions HR',
      issueDate: '10 Feb 2025',
      credentialId: 'JCS-ISDP-2025',
    ),
  ];

  @override
  Future<List<LearningCourse>> getAssignedCourses() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List.from(_courses);
  }

  @override
  Future<LearningDataModel> getLearningData() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return LearningDataModel(
      courses: List.from(_courses),
      certifications: _certifications,
    );
  }

  @override
  Future<void> markCourseComplete(String courseId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _courses = _courses.map((c) {
      if (c.id == courseId) {
        return c.copyWith(
          progress: 1.0,
          status: 'Completed',
          modules: c.modules.map((m) => CourseModule(id: m.id, title: m.title, durationMinutes: m.durationMinutes, isCompleted: true)).toList(),
        );
      }
      return c;
    }).toList();
  }
}
