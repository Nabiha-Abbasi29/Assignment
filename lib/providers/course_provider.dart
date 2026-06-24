// Provider — manages all business logic and exposes state to the UI.
// Implements optimistic updates with rollback on failure.
import 'package:flutter/foundation.dart';
import '../models/course.dart';
import '../repository/course_repository.dart';
import 'course_state.dart';

class CourseProvider extends ChangeNotifier {
  final CourseRepository _repository;

  CourseProvider({CourseRepository? repository})
      : _repository = repository ?? CourseRepository();

  CourseState _state = const CourseState();
  CourseState get state => _state;

  // Search/filter
  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  List<Course> get filteredCourses {
    if (_searchQuery.isEmpty) return _state.courses;
    final q = _searchQuery.toLowerCase();
    return _state.courses.where((c) {
      return c.title.toLowerCase().contains(q) ||
          c.body.toLowerCase().contains(q);
    }).toList();
  }

  void _emit(CourseState newState) {
    _state = newState;
    notifyListeners();
  }

  // ── SEARCH ────────────────────────────────────────────────────────────────
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // ── READ ─────────────────────────────────────────────────────────────────
  Future<void> loadCourses() async {
    _emit(_state.copyWith(status: CourseStatus.loading, errorMessage: null));
    try {
      final (courses, isFromCache) = await _repository.getCourses();
      _emit(_state.copyWith(
        status: CourseStatus.success,
        courses: courses,
        isFromCache: isFromCache,
        errorMessage: null,
      ));
    } catch (e) {
      _emit(_state.copyWith(
        status: CourseStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // ── CREATE ─────────────────────────────────────────────────────────────
  Future<String?> addCourse(String title, String body) async {
    try {
      final newCourse = Course(id: 0, title: title, body: body, userId: 1);
      final created = await _repository.addCourse(newCourse);
      final updated = [created, ..._state.courses];
      _emit(_state.copyWith(courses: updated));
      return null; // success
    } catch (e) {
      return e.toString(); // error message
    }
  }

  // ── UPDATE (Optimistic) ──────────────────────────────────────────────────
  Future<String?> updateCourse(Course course, String title, String body) async {
    final optimisticCourse = course.copyWith(title: title, body: body);
    final oldCourses = List<Course>.from(_state.courses);

    // Apply immediately to UI
    final optimistic = _state.courses.map((c) {
      return c.id == course.id ? optimisticCourse : c;
    }).toList();
    _emit(_state.copyWith(courses: optimistic));

    try {
      final updated = await _repository.updateCourse(optimisticCourse);
      final confirmed = _state.courses.map((c) {
        return c.id == updated.id ? updated : c;
      }).toList();
      _emit(_state.copyWith(courses: confirmed));
      return null;
    } catch (e) {
      // Rollback
      _emit(_state.copyWith(courses: oldCourses));
      return e.toString();
    }
  }

  // ── DELETE (Optimistic) ──────────────────────────────────────────────────
  Future<String?> deleteCourse(int id) async {
    final oldCourses = List<Course>.from(_state.courses);

    // Remove immediately from UI
    _emit(_state.copyWith(
      courses: _state.courses.where((c) => c.id != id).toList(),
    ));

    try {
      await _repository.deleteCourse(id);
      return null;
    } catch (e) {
      // Rollback
      _emit(_state.copyWith(courses: oldCourses));
      return e.toString();
    }
  }
}
