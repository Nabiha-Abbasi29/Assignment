// API Service — only handles HTTP requests, nothing else.
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/course.dart';

class CourseService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com/posts';

  Future<List<Course>> fetchCourses() async {
    final response = await http.get(Uri.parse('$_baseUrl?_limit=10'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Course.fromJson(json)).toList();
    }
    throw Exception('Failed to load courses (${response.statusCode})');
  }

  Future<Course> addCourse(Course course) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(course.toJson()),
    );
    if (response.statusCode == 201) {
      return Course.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to add course (${response.statusCode})');
  }

  Future<Course> updateCourse(Course course) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/${course.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(course.toJson()),
    );
    if (response.statusCode == 200) {
      return Course.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to update course (${response.statusCode})');
  }

  Future<void> deleteCourse(int id) async {
    final response = await http.delete(Uri.parse('$_baseUrl/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete course (${response.statusCode})');
    }
  }
}
