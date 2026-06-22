import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/course.dart';

/// Course data service with local mock JSON.
/// Replace asset loading with API client when backend is ready.
class CourseService {
  static const _assetPath = 'assets/data/courses.json';

  List<Course>? _cache;

  Future<List<Course>> getCourses() async {
    if (_cache != null) return _cache!;

    try {
      final jsonString = await rootBundle.loadString(_assetPath);
      final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
      _cache = jsonList
          .map((item) => Course.fromJson(item as Map<String, dynamic>))
          .toList();
      return _cache!;
    } catch (e) {
      throw CourseServiceException('Kurslar yüklenemedi: $e');
    }
  }

  Future<Course?> getCourseById(String id) async {
    final courses = await getCourses();
    try {
      return courses.firstWhere((course) => course.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<List<Course>> getCoursesByIds(List<String> ids) async {
    final courses = await getCourses();
    return courses.where((course) => ids.contains(course.id)).toList();
  }

  Future<List<String>> getCategories() async {
    final courses = await getCourses();
    final categories = courses.map((course) => course.category).toSet().toList()
      ..sort();
    return ['Hepsi', ...categories];
  }

  void clearCache() => _cache = null;
}

class CourseServiceException implements Exception {
  final String message;

  const CourseServiceException(this.message);

  @override
  String toString() => message;
}
