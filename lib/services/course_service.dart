import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/course.dart';

class CourseService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com/posts';

  // GET - Fetch all courses (limited to 10 for readability)
  Future<List<Course>> fetchCourses() async {
    final response = await http.get(Uri.parse('$_baseUrl?_limit=10'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Course.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load courses (${response.statusCode})');
    }
  }

  // POST - Add a new course
  Future<Course> addCourse(Course course) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(course.toJson()),
    );
    if (response.statusCode == 201) {
      return Course.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to add course (${response.statusCode})');
    }
  }

  // PUT - Update an existing course
  Future<Course> updateCourse(Course course) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/${course.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(course.toJson()),
    );
    if (response.statusCode == 200) {
      return Course.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update course (${response.statusCode})');
    }
  }

  // DELETE - Delete a course
  Future<void> deleteCourse(int id) async {
    final response = await http.delete(Uri.parse('$_baseUrl/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete course (${response.statusCode})');
    }
  }
}
