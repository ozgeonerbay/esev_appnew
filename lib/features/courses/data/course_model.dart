class CourseModel {
  final String title;          // Kursun Adı 
  final String instructor;     // Eğitmen 
  final String category;       // Kategori 
  final String imageUrl;       // Kursun kapak görseli internet linki
  final int quota;            // Toplam Kontenjan
  final int currentEnrolled;   // Kayıtlı Kişi Sayısı 
  final String duration;       // Kurs Süresi 
  final String days;           // Ders Günleri 
  final String hours;          // Ders Saatleri 
  final String location;       // Konum 

  CourseModel({
    required this.title,
    required this.instructor,
    required this.category,
    required this.imageUrl,
    required this.quota,
    required this.currentEnrolled,
    required this.duration,
    required this.days,
    required this.hours,
    required this.location,
  });
}