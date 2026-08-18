import '../models/learning_model.dart';

abstract class LearningRepository {
  Future<List<LearningCourse>> getAssignedCourses();
  Future<LearningDataModel> getLearningData();
  Future<void> markCourseComplete(String courseId);
}
