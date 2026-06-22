class User {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String studentId;
  final List<String> registeredCourseIds;

  const User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.studentId,
    this.registeredCourseIds = const [],
  });

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : '?';
  }

  String get qrData => 'ESEV|$studentId|$fullName';

  User copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? studentId,
    List<String>? registeredCourseIds,
  }) {
    return User(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      studentId: studentId ?? this.studentId,
      registeredCourseIds: registeredCourseIds ?? this.registeredCourseIds,
    );
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      studentId: json['studentId'] as String,
      registeredCourseIds: (json['registeredCourseIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'studentId': studentId,
      'registeredCourseIds': registeredCourseIds,
    };
  }
}

class UserCredentials {
  final String email;
  final String password;

  const UserCredentials({required this.email, required this.password});
}
