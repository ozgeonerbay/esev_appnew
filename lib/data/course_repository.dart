import '../data/course_data_source.dart';
import '../models/course.dart';

class CourseRepository {
  final CourseDataSource _dataSource;

  List<Course>? _cache;

  CourseRepository({CourseDataSource? dataSource})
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

  void clearCache() => _cache = null;
}
