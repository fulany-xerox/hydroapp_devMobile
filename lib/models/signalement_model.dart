class SignalementModel {
  final String id;
  final String description;
  final String latitude;
  final String longitude;
  final List<String> images;
  final DateTime date;
  final String lieu;
  final String userId;
  final String status; // 'en_attente', 'pris_en_charge', 'resolu'

  SignalementModel({
    required this.id,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.images,
    required this.date,
    required this.lieu,
    required this.userId,
    required this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'images': images,
      'date': date.toIso8601String(),
      'lieu': lieu,
      'userId': userId,
      'status': status,
    };
  }

  factory SignalementModel.fromJson(Map<String, dynamic> json) {
    return SignalementModel(
      id: json['id'],
      description: json['description'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      images: List<String>.from(json['images']),
      date: DateTime.parse(json['date']),
      lieu: json['lieu'],
      userId: json['userId'] ?? '',
      status: json['status'] ?? 'en_attente',
    );
  }
}
