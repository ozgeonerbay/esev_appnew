import 'package:flutter/foundation.dart';

import '../models/course.dart';
import '../models/event.dart';
import '../services/auth_service.dart';
import '../services/course_service.dart';
import '../services/event_service.dart';

/// Base class for async ViewModels with loading/error state.
abstract class BaseViewModel extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;

  @protected
  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @protected
  void setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  @protected
  Future<void> runAsync(Future<void> Function() action) async {
    setLoading(true);
    setError(null);
    try {
      await action();
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
    }
  }
}

class AuthViewModel extends BaseViewModel {
  final AuthService _authService;

  AuthViewModel(this._authService);

  AuthService get authService => _authService;

  Future<bool> loginWithEmail({
    required String email,
    required String password,
  }) async {
    var success = false;
    await runAsync(() async {
      await _authService.loginWithEmail(email: email, password: password);
      success = true;
    });
    return success;
  }

  Future<bool> loginWithPhone({
    required String phone,
    required String otp,
  }) async {
    var success = false;
    await runAsync(() async {
      await _authService.loginWithPhone(phone: phone, otp: otp);
      success = true;
    });
    return success;
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    var success = false;
    await runAsync(() async {
      await _authService.register(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
      );
      success = true;
    });
    return success;
  }

  Future<void> logout() async {
    await _authService.logout();
  }
}

class CourseListViewModel extends BaseViewModel {
  final CourseService _courseService;

  CourseListViewModel(this._courseService);

  List<String> categories = ['Hepsi'];
  String selectedCategory = 'Hepsi';
  String searchQuery = '';
  List<Course> _allCourses = [];

  List<Course> get filteredCourses {
    var result = _allCourses;

    if (selectedCategory != 'Hepsi') {
      final selected = selectedCategory.toLowerCase();
      result = result.where((course) {
        final category = course.category.toLowerCase();
        return category.contains(selected) || selected.contains(category);
      }).toList();
    }

    if (searchQuery.trim().isNotEmpty) {
      final query = searchQuery.trim().toLowerCase();
      result = result.where((course) {
        return course.title.toLowerCase().contains(query) ||
            course.instructor.name.toLowerCase().contains(query) ||
            course.category.toLowerCase().contains(query);
      }).toList();
    }

    return result;
  }

  Future<void> loadCourses() async {
    await runAsync(() async {
      _allCourses = await _courseService.getCourses();
      categories = await _courseService.getCategories();
    });
  }

  void setCategory(String category) {
    selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }
}

class CourseDetailViewModel extends BaseViewModel {
  final CourseService _courseService;
  final String courseId;

  CourseDetailViewModel(this._courseService, this.courseId);

  Course? course;

  Future<void> loadCourse() async {
    await runAsync(() async {
      course = await _courseService.getCourseById(courseId);
      if (course == null) {
        throw CourseServiceException('Kurs bulunamadı');
      }
    });
  }
}

class EventListViewModel extends BaseViewModel {
  final EventService _eventService;

  EventListViewModel(this._eventService);

  List<EsevEvent> upcomingEvents = [];
  List<EsevEvent> pastEvents = [];

  Future<void> loadEvents() async {
    await runAsync(() async {
      upcomingEvents = await _eventService.getUpcomingEvents();
      pastEvents = await _eventService.getPastEvents();
    });
  }
}

class EventDetailViewModel extends BaseViewModel {
  final EventService _eventService;
  final String eventId;

  EventDetailViewModel(this._eventService, this.eventId);

  EsevEvent? event;

  Future<void> loadEvent() async {
    await runAsync(() async {
      event = await _eventService.getEventById(eventId);
      if (event == null) {
        throw EventServiceException('Etkinlik bulunamadı');
      }
    });
  }
}

class HomeViewModel extends BaseViewModel {
  final EventService _eventService;

  HomeViewModel(this._eventService);

  List<EsevEvent> upcomingEvents = [];

  Future<void> loadUpcomingEvents() async {
    await runAsync(() async {
      upcomingEvents = await _eventService.getUpcomingEvents(limit: 3);
    });
  }
}

class ProfileViewModel extends BaseViewModel {
  final AuthService _authService;
  final CourseService _courseService;

  ProfileViewModel(this._authService, this._courseService);

  List<Course> registeredCourses = [];

  Future<void> loadProfile() async {
    await runAsync(() async {
      final user = _authService.currentUser;
      if (user == null) {
        throw AuthException('Oturum bulunamadı');
      }
      registeredCourses =
          await _courseService.getCoursesByIds(user.registeredCourseIds);
    });
  }
}
