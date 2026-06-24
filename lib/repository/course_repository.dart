// Repository — the single source of truth.
// Decides whether to fetch from network or fall back to local cache.
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/course.dart';
import '../services/course_service.dart';
import '../local/course_local_datasource.dart';

class CourseRepository {
  final CourseService _apiService;
  final CourseLocalDataSource _localDataSource;

  CourseRepository({
    CourseService? apiService,
    CourseLocalDataSource? localDataSource,
  })  : _apiService = apiService ?? CourseService(),
        _localDataSource = localDataSource ?? CourseLocalDataSource();

  // ── Connectivity helper ──────────────────────────────────────────────────
  Future<bool> _isOnline() async {
    final result = await Connectivity().checkConnectivity();
    return result != ConnectivityResult.none;
  }

  // ── READ ─────────────────────────────────────────────────────────────────
  // Returns (courses, isFromCache)
  Future<(List<Course>, bool)> getCourses() async {
    if (await _isOnline()) {
      try {
        final courses = await _apiService.fetchCourses();
        // Sync fresh data to local storage
        await _localDataSource.cacheCourses(courses);
        return (courses, false);
      } catch (_) {
        // Network call failed; fall through to cache
      }
    }
    // Offline or API failed: load from Hive
    final cached = await _localDataSource.getCachedCourses();
    return (cached, true);
  }

  // ── CREATE ────────────────────────────────────────────────────────────────
  Future<Course> addCourse(Course course) async {
    final created = await _apiService.addCourse(course);
    await _localDataSource.addCourse(created);
    return created;
  }

  // ── UPDATE ────────────────────────────────────────────────────────────────
  Future<Course> updateCourse(Course course) async {
    final updated = await _apiService.updateCourse(course);
    await _localDataSource.updateCourse(updated);
    return updated;
  }

  // ── DELETE ────────────────────────────────────────────────────────────────
  Future<void> deleteCourse(int id) async {
    await _apiService.deleteCourse(id);
    await _localDataSource.deleteCourse(id);
  }
}
