import 'course_model.dart';

final List<CourseModel> mockCourses = [
  CourseModel(
    title: "Güzel Sanatlara Hazırlık",
    instructor: "Ercan Yılmaz",
    category: "Resim",
    imageUrl: "https://images.unsplash.com/photo-1513364776144-60967b0f800f?q=80&w=600",
    quota: 15,
    currentEnrolled: 12,
    duration: "10 Hafta",
    days: "Pazartesi - Çarşamba",
    hours: "13:00 - 16:00",
    location: "ESEV Merkez Binası",
  ),
  CourseModel(
    title: "Keman Atölyesi",
    instructor: "Feyza Kartopu",
    category: "Müzik",
    imageUrl: "https://images.unsplash.com/photo-1612225330812-01a9c6b355ee?q=80&w=600",
    quota: 15,
    currentEnrolled: 15, // Kontenjan dolu senaryosu için
    duration: "12 Hafta",
    days: "Cumartesi - Pazar",
    hours: "10:00 - 14:00",
    location: "Dr. Kadir Topbaş Kültür Merkezi",
  ),
  CourseModel(
    title: "Temel Oyunculuk",
    instructor: "Erhan İdiz",
    category: "Tiyatro",
    imageUrl: "https://images.unsplash.com/photo-1507676184212-d03ab07a01bf?q=80&w=600",
    quota: 20,
    currentEnrolled: 8,
    duration: "8 Hafta",
    days: "Salı - Perşembe",
    hours: "18:00 - 21:00",
    location: "ESEV Cep Sahnesi",
  ),
];