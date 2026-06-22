import '../data/course_data_source.dart';
import '../models/course.dart';

/// Course data service backed by the live ESEV website scraper.
class CourseService {
  final CourseDataSource _dataSource;

  List<Course>? _cache;

  CourseService({CourseDataSource? dataSource})
      : _dataSource = dataSource ?? CourseDataSource();

  Future<List<Course>> getCourses() async {
    if (_cache != null) return _cache!;

    _cache = await _dataSource.loadCourses();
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
