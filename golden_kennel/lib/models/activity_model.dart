// lib/models/activity_model.dart
// Single source of truth for the Activity entity + helper extension.

class Activity {
  final int activityId;
  final int petId;
  final String activityType;
  final int duration;
  final DateTime date;

  Activity({
    required this.activityId,
    required this.petId,
    required this.activityType,
    required this.duration,
    required this.date,
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      activityId: json['activityId'] ?? 0,
      petId: json['petId'] ?? 0,
      activityType: json['activityType'] ?? '',
      duration: json['duration'] ?? 0,
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
    );
  }
}

extension StringCaps on String {
  String capitalize() => isEmpty ? this : this[0].toUpperCase() + substring(1);
}
