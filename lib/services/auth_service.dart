import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/utils/validators.dart';
import '../models/user.dart';
import 'session_service.dart';

/// Mock authentication service backed by local JSON.
/// Swap [_loadUsersFromAsset] with HTTP calls when API is ready.
class AuthService extends ChangeNotifier {
  static const mockOtp = '123456';
  static const _usersAssetPath = 'assets/data/users.json';

  final SessionService _sessionService;

  User? _currentUser;
  bool _isInitialized = false;
  List<Map<String, dynamic>> _mockUsers = [];

  AuthService({SessionService? sessionService})
      : _sessionService = sessionService ?? SessionService();

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    await _loadUsersFromAsset();
    _currentUser = await _sessionService.loadSession();
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> loginWithEmail({
    required String email,
    required String password,
  }) async {
    await _ensureInitialized();

    final normalizedEmail = email.trim().toLowerCase();
    final matches = _mockUsers.where(
      (user) =>
          (user['email'] as String).toLowerCase() == normalizedEmail &&
          user['password'] == password,
    );

    if (matches.isEmpty) {
      throw AuthException('E-posta veya şifre hatalı');
    }

    await _persistUser(User.fromJson(matches.first));
  }

  Future<void> loginWithPhone({required String phone, required String otp}) async {
    await _ensureInitialized();

    if (otp.trim() != mockOtp) {
      throw AuthException('Doğrulama kodu hatalı');
    }

    final normalizedPhone = Validators.normalizePhone(phone);
    final matches = _mockUsers.where(
      (user) =>
          Validators.normalizePhone(user['phone'] as String) == normalizedPhone,
    );

    if (matches.isEmpty) {
      throw AuthException('Bu telefon numarasına kayıtlı kullanıcı bulunamadı');
    }

    await _persistUser(User.fromJson(matches.first));
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    await _ensureInitialized();

    final normalizedEmail = email.trim().toLowerCase();
    final normalizedPhone = Validators.normalizePhone(phone);

    final emailExists = _mockUsers.any(
      (user) => (user['email'] as String).toLowerCase() == normalizedEmail,
    );
    if (emailExists) {
      throw AuthException('Bu e-posta adresi zaten kayıtlı');
    }

    final phoneExists = _mockUsers.any(
      (user) =>
          Validators.normalizePhone(user['phone'] as String) == normalizedPhone,
    );
    if (phoneExists) {
      throw AuthException('Bu telefon numarası zaten kayıtlı');
    }

    final newUser = User(
      id: 'user-${DateTime.now().millisecondsSinceEpoch}',
      fullName: fullName.trim(),
      email: normalizedEmail,
      phone: normalizedPhone,
      studentId: _generateStudentId(),
      registeredCourseIds: const [],
    );

    _mockUsers.add({
      ...newUser.toJson(),
      'password': password,
    });

    await _persistUser(newUser);
  }

  Future<void> logout() async {
    _currentUser = null;
    await _sessionService.clearSession();
    notifyListeners();
  }

  Future<void> _persistUser(User user) async {
    _currentUser = user;
    await _sessionService.saveSession(user);
    notifyListeners();
  }

  Future<void> _loadUsersFromAsset() async {
    final jsonString = await rootBundle.loadString(_usersAssetPath);
    final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
    _mockUsers = jsonList.map((e) => e as Map<String, dynamic>).toList();
  }

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await initialize();
    }
  }

  String _generateStudentId() {
    final year = DateTime.now().year;
    final random = Random().nextInt(9000) + 1000;
    var candidate = 'ESEV-$year-$random';

    while (_mockUsers.any((user) => user['studentId'] == candidate)) {
      final next = Random().nextInt(9000) + 1000;
      candidate = 'ESEV-$year-$next';
    }

    return candidate;
  }
}

class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}
