// lib/models/appointment_model.dart

class AppointmentModel {
  final int appointmentId;
  final String service;
  final String serviceType;
  final DateTime date;
  final String? notes;
  final String status;

  AppointmentModel({
    required this.appointmentId,
    required this.service,
    required this.serviceType,
    required this.date,
    this.notes,
    required this.status,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      appointmentId: json['appointmentId'] as int,
      service: json['service'] as String,
      serviceType: json['serviceType'] as String,
      date: DateTime.parse(json['date'] as String),
      notes: json['notes'] as String?,
      status: json['status'] as String,
    );
  }
}
