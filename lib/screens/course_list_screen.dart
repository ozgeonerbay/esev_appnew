import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../data/course_repository.dart';
import '../models/course.dart';
import '../widgets/course_card.dart';

class CourseListScreen extends StatefulWidget {
  const CourseListScreen({super.key});

  @override
  State<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends State<CourseListScreen> {
  final _courseRepository = CourseRepository();

  static const _categories = [
    'Hepsi',
    'Akademi ve Okullar',
    'Atölyeler',
    'El Sanatları',
    'Engelsiz Sanat',
    'Geleneksel Sanatlar',
    'Kişisel Gelişim ve Akademik Eğitimler',
    'Korolar',
    'Müzik',
    'Sahne Sanatları',
    'SanaTatil Yaz Okulu',
  ];

  String _selectedCategory = 'Hepsi';
  late Future<List<Course>> _coursesFuture;

  @override
  void initState() {
    super.initState();
    _coursesFuture = _courseRepository.getCourses();
  }

  List<Course> _filterCourses(List<Course> courses) {
    if (_selectedCategory == 'Hepsi') return courses;

    final selected = _selectedCategory.toLowerCase();
    return courses.where((course) {
      return course.category.toLowerCase().contains(selected) ||
          selected.contains(course.category.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kurslar')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = category == _selectedCategory;
                return FilterChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() => _selectedCategory = category);
                  },
                  showCheckmark: false,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? AppColors.primaryOrange
                        : AppColors.textDark,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Course>>(
              future: _coursesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Kurslar yüklenemedi: ${snapshot.error}'),
                  );
                }

                final filtered = _filterCourses(snapshot.data ?? []);

                if (filtered.isEmpty) {
                  return const Center(
                    child: Text('Bu kategoride kurs bulunamadı.'),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.72,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    return CourseCard(course: filtered[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
