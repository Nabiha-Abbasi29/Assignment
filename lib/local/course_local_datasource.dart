// Local Data Source — wraps Hive box for course storage.
import 'package:hive_flutter/hive_flutter.dart';
import '../models/course.dart';

class CourseLocalDataSource {
  static const String boxName = 'courses';

  Future<Box<Course>> _openBox() async {
    if (Hive.isBoxOpen(boxName)) return Hive.box<Course>(boxName);
    return await Hive.openBox<Course>(boxName);
  }

  Future<List<Course>> getCachedCourses() async {
    final box = await _openBox();
    return box.values.toList();
  }

  Future<void> cacheCourses(List<Course> courses) async {
    final box = await _openBox();
    await box.clear();
    final map = {for (var c in courses) c.id: c};
    await box.putAll(map);
  }

  Future<void> addCourse(Course course) async {
    final box = await _openBox();
    await box.put(course.id, course);
  }

  Future<void> updateCourse(Course course) async {
    final box = await _openBox();
    await box.put(course.id, course);
  }

  Future<void> deleteCourse(int id) async {
    final box = await _openBox();
    await box.delete(id);
  }

  Future<bool> hasCache() async {
    final box = await _openBox();
    return box.isNotEmpty;
  }
}
