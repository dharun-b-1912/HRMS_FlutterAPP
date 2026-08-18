class PerformanceGoal {
  final String id;
  final String companyId;
  final String employeeId;
  final String title;
  final String description;
  final String category;
  final double progress; // 0.0 to 1.0
  final int weightagePercent;
  final String status; // Not Started, In Progress, Completed, At Risk, Overdue
  final String dueDate;

  const PerformanceGoal({
    required this.id,
    this.companyId = 'TEST-COMPANY-001',
    this.employeeId = 'EMP001',
    required this.title,
    required this.description,
    required this.category,
    required this.progress,
    required this.weightagePercent,
    this.status = 'In Progress',
    required this.dueDate,
  });

  PerformanceGoal copyWith({
    double? progress,
    String? status,
  }) {
    return PerformanceGoal(
      id: id,
      companyId: companyId,
      employeeId: employeeId,
      title: title,
      description: description,
      category: category,
      progress: progress ?? this.progress,
      weightagePercent: weightagePercent,
      status: status ?? this.status,
      dueDate: dueDate,
    );
  }

  factory PerformanceGoal.fromJson(Map<String, dynamic> json) {
    return PerformanceGoal(
      id: json['id'] as String,
      companyId: json['company_id'] as String? ?? '',
      employeeId: json['employee_id'] as String? ?? '',
      title: json['title'] as String? ?? 'Performance Goal',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'Engineering',
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      weightagePercent: (json['weightage_percent'] as num?)?.toInt() ?? 20,
      status: json['status'] as String? ?? 'In Progress',
      dueDate: json['due_date'] as String? ?? '30 Jun 2026',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'employee_id': employeeId,
      'title': title,
      'description': description,
      'category': category,
      'progress': progress,
      'weightage_percent': weightagePercent,
      'status': status,
      'due_date': dueDate,
    };
  }
}

class PerformanceReview {
  final String id;
  final String cycleName;
  final double score;
  final String ratingLabel;
  final String summary;
  final String reviewerName;
  final String reviewDate;

  const PerformanceReview({
    required this.id,
    required this.cycleName,
    required this.score,
    required this.ratingLabel,
    required this.summary,
    required this.reviewerName,
    required this.reviewDate,
  });

  factory PerformanceReview.fromJson(Map<String, dynamic> json) {
    return PerformanceReview(
      id: json['id'] as String,
      cycleName: json['cycle_name'] as String? ?? 'Review Cycle',
      score: (json['score'] as num?)?.toDouble() ?? 4.0,
      ratingLabel: json['rating_label'] as String? ?? 'Meets Expectations',
      summary: json['summary'] as String? ?? '',
      reviewerName: json['reviewer_name'] as String? ?? 'Reporting Manager',
      reviewDate: json['review_date'] as String? ?? '',
    );
  }
}

class ReviewCycle {
  final String id;
  final String name;
  final String status;
  final String startDate;
  final String endDate;
  final String selfReviewDueDate;

  const ReviewCycle({
    this.id = 'cycle_h1_2026',
    required this.name,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.selfReviewDueDate,
  });

  factory ReviewCycle.fromJson(Map<String, dynamic> json) {
    return ReviewCycle(
      id: json['id'] as String? ?? 'cycle_h1_2026',
      name: json['name'] as String? ?? 'H1 2026 Performance Cycle',
      status: json['status'] as String? ?? 'Self Review Required',
      startDate: json['start_date'] as String? ?? '01 Jan 2026',
      endDate: json['end_date'] as String? ?? '30 Jun 2026',
      selfReviewDueDate: json['self_review_due_date'] as String? ?? '15 Dec 2026',
    );
  }
}

class SelfReviewModel {
  final String id;
  final String cycleId;
  final String status; // Not Started, Draft, Submitted, Completed
  final String achievements;
  final String challenges;
  final String learnings;
  final String? updatedDate;

  const SelfReviewModel({
    required this.id,
    required this.cycleId,
    this.status = 'Self Review Required',
    this.achievements = '',
    this.challenges = '',
    this.learnings = '',
    this.updatedDate,
  });

  SelfReviewModel copyWith({
    String? status,
    String? achievements,
    String? challenges,
    String? learnings,
    String? updatedDate,
  }) {
    return SelfReviewModel(
      id: id,
      cycleId: cycleId,
      status: status ?? this.status,
      achievements: achievements ?? this.achievements,
      challenges: challenges ?? this.challenges,
      learnings: learnings ?? this.learnings,
      updatedDate: updatedDate ?? this.updatedDate,
    );
  }
}

class PerformanceDataModel {
  final ReviewCycle activeCycle;
  final List<PerformanceGoal> goals;
  final List<PerformanceReview> pastReviews;
  final SelfReviewModel selfReview;

  const PerformanceDataModel({
    required this.activeCycle,
    required this.goals,
    required this.pastReviews,
    required this.selfReview,
  });

  double get overallProgress {
    if (goals.isEmpty) return 0.0;
    final totalProgress = goals.fold<double>(0.0, (sum, item) => sum + item.progress);
    return totalProgress / goals.length;
  }

  int get completedGoalsCount => goals.where((g) => g.progress >= 1.0 || g.status == 'Completed').length;
}
