import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/course.dart';
import '../services/esev_scraper_service.dart';

/// Loads courses from the live ESEV site, falling back to bundled JSON.
class CourseDataSource {
  static const _assetPath = 'assets/data/courses.json';

  final EsevScraperService _scraper;

  CourseDataSource({EsevScraperService? scraper})
      : _scraper = scraper ?? EsevScraperService();

  Future<List<Course>> loadCourses() async {
    try {
      final scraped = await _scraper.fetchCourses();
      return scraped.map(_toCourse).toList();
    } catch (error, stackTrace) {
      debugPrint('ESEV scraper failed, using local fallback: $error');
      debugPrint('$stackTrace');
      return _loadFromAssets();
    }
  }

  Future<List<Course>> _loadFromAssets() async {
    final jsonString = await rootBundle.loadString(_assetPath);
    final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
    return jsonList
        .map((item) => Course.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Course _toCourse(EsevScrapedCourse scraped) {
    return Course(
      id: scraped.courseId,
      title: scraped.title,
      category: scraped.category,
      image: scraped.imageUrl,
      instructor: const CourseInstructor(name: 'ESEV Eğitmen Kadrosu'),
      capacity: const CourseCapacity(enrolled: 0, total: 20),
      description:
          '${scraped.title} kursu Esenler Belediyesi Sanat Evi (ESEV) bünyesinde '
          'verilmektedir. Detaylı bilgi ve kayıt için esev.org adresini ziyaret edebilirsiniz.',
    );
  }
}
