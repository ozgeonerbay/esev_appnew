import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/course.dart';

class CourseRepository {
  static const _assetPath = 'assets/data/courses.json';

  List<Course>? _cache;

  Future<List<Course>> getCourses() async {
    if (_cache != null) return _cache!;

    final jsonString = await rootBundle.loadString(_assetPath);
    final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
    _cache = jsonList
        .map((item) => Course.fromJson(item as Map<String, dynamic>))
        .toList();
    return _cache!;
  }

  Future<Course?> getCourseById(String id) async {
    final courses = await getCourses();
    try {
      return courses.firstWhere((course) => course.id == id);
    } catch (_) {
      return null;
    }
  }
}
