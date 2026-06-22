class CourseInstructor {
  final String name;

  const CourseInstructor({required this.name});

  factory CourseInstructor.fromJson(Map<String, dynamic> json) {
    return CourseInstructor(name: json['name'] as String);
  }
}

class CourseCapacity {
  final int enrolled;
  final int total;

  const CourseCapacity({required this.enrolled, required this.total});

  double get fillRatio => total > 0 ? enrolled / total : 0;

  bool get isFull => enrolled >= total;

  factory CourseCapacity.fromJson(Map<String, dynamic> json) {
    return CourseCapacity(
      enrolled: json['enrolled'] as int,
      total: json['total'] as int,
    );
  }
}

class Course {
  final String id;
  final String title;
  final String category;
  final String image;
  final CourseInstructor instructor;
  final CourseCapacity capacity;
  final String description;

  const Course({
    required this.id,
    required this.title,
    required this.category,
    required this.image,
    required this.instructor,
    required this.capacity,
    required this.description,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      image: json['image'] as String,
      instructor: CourseInstructor.fromJson(
        json['instructor'] as Map<String, dynamic>,
      ),
      capacity: CourseCapacity.fromJson(
        json['capacity'] as Map<String, dynamic>,
      ),
      description: json['description'] as String,
    );
  }
}
