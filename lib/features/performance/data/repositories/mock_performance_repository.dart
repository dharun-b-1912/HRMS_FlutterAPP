import 'package:hrms_app/features/performance/domain/models/performance_model.dart';
import 'package:hrms_app/features/performance/domain/repositories/performance_repository.dart';

class MockPerformanceRepository implements PerformanceRepository {
  SelfReviewModel _currentSelfReview = const SelfReviewModel(
    id: 'sr_2026_h1',
    cycleId: 'cycle_h1_2026',
    status: 'Self Review Required',
    achievements: 'Migrated mobile ESS modules to Clean Architecture & Supabase REST.',
    challenges: 'Balancing multi-role bottom sheet account switching across offline states.',
    learnings: 'Advanced Riverpod state invalidation patterns and custom widget composition.',
  );

  final List<PerformanceGoal> _goals = [
    const PerformanceGoal(
      id: 'goal-1',
      title: 'Migrate Core Mobile ESS Architecture',
      description: 'Refactor Flutter app data layer to Supabase REST and decoupling contracts for AWS readiness.',
      category: 'Engineering & Delivery',
      progress: 0.85,
      weightagePercent: 40,
      status: 'In Progress',
      dueDate: '30 Sep 2026',
    ),
    const PerformanceGoal(
      id: 'goal-2',
      title: 'Implement Slate & Teal Design System Tokens',
      description: 'Roll out modern Slate & Teal corporate palette and core component tokens app-wide.',
      category: 'UI/UX & Quality',
      progress: 1.0,
      weightagePercent: 30,
      status: 'Completed',
      dueDate: '31 May 2026',
    ),
    const PerformanceGoal(
      id: 'goal-3',
      title: 'Technical Leadership & Mentorship',
      description: 'Mentor junior devs on Riverpod state management and Clean Architecture patterns.',
      category: 'Leadership & Team',
      progress: 0.60,
      weightagePercent: 30,
      status: 'In Progress',
      dueDate: '15 Dec 2026',
    ),
  ];

  @override
  Future<PerformanceDataModel> getPerformanceData() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return PerformanceDataModel(
      activeCycle: const ReviewCycle(
        id: 'cycle_h1_2026',
        name: 'H1 2026 Annual Performance Review',
        status: 'Self Review Required',
        startDate: '01 Jan 2026',
        endDate: '31 Dec 2026',
        selfReviewDueDate: '15 Dec 2026',
      ),
      goals: List.from(_goals),
      pastReviews: const [
        PerformanceReview(
          id: 'rev-2025-h2',
          cycleName: 'H2 2025 Review Cycle',
          score: 4.6,
          ratingLabel: 'Exceeds Expectations',
          summary: 'Exceptional delivery on mobile core architecture and offline-first data sync.',
          reviewerName: 'Rajesh Kumar (Engineering Manager)',
          reviewDate: '15 Jan 2026',
        ),
        PerformanceReview(
          id: 'rev-2025-h1',
          cycleName: 'H1 2025 Review Cycle',
          score: 4.4,
          ratingLabel: 'Exceeds Expectations',
          summary: 'Consistently high code quality, proactive problem-solving, and domain leadership.',
          reviewerName: 'Rajesh Kumar (Engineering Manager)',
          reviewDate: '10 Jul 2025',
        ),
      ],
      selfReview: _currentSelfReview,
    );
  }

  @override
  Future<void> updateGoalProgress(String goalId, double progress) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _goals.indexWhere((g) => g.id == goalId);
    if (index != -1) {
      final old = _goals[index];
      final newStatus = progress >= 1.0 ? 'Completed' : 'In Progress';
      _goals[index] = old.copyWith(progress: progress, status: newStatus);
    }
  }

  @override
  Future<void> submitSelfReview(String cycleId, String achievements, String challenges, String learnings) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _currentSelfReview = _currentSelfReview.copyWith(
      status: 'Submitted',
      achievements: achievements,
      challenges: challenges,
      learnings: learnings,
      updatedDate: 'Today',
    );
  }
}
