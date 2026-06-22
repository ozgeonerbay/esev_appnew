class EsevEvent {
  final String id;
  final String title;
  final DateTime date;
  final String location;
  final String image;
  final String description;
  final bool isUpcoming;

  const EsevEvent({
    required this.id,
    required this.title,
    required this.date,
    required this.location,
    required this.image,
    required this.description,
    required this.isUpcoming,
  });

  factory EsevEvent.fromJson(Map<String, dynamic> json) {
    return EsevEvent(
      id: json['id'] as String,
      title: json['title'] as String,
      date: DateTime.parse(json['date'] as String),
      location: json['location'] as String,
      image: json['image'] as String,
      description: json['description'] as String,
      isUpcoming: json['isUpcoming'] as bool,
    );
  }
}
