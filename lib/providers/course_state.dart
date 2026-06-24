// Sealed state class — all possible UI states in one place.
import '../models/course.dart';

enum CourseStatus { initial, loading, success, error }

class CourseState {
  final CourseStatus status;
  final List<Course> courses;
  final String? errorMessage;
  final bool isFromCache;

  const CourseState({
    this.status = CourseStatus.initial,
    this.courses = const [],
    this.errorMessage,
    this.isFromCache = false,
  });

  bool get isLoading => status == CourseStatus.loading;
  bool get hasError => status == CourseStatus.error;
  bool get isEmpty => status == CourseStatus.success && courses.isEmpty;

  CourseState copyWith({
    CourseStatus? status,
    List<Course>? courses,
    String? errorMessage,
    bool? isFromCache,
  }) {
    return CourseState(
      status: status ?? this.status,
      courses: courses ?? this.courses,
      errorMessage: errorMessage,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }
}
