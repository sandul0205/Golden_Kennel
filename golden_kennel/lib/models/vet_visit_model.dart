// lib/models/vet_visit_model.dart

class VetVisit {
  final int visitId;
  final String visitedReason;
  final DateTime visitDate;
  final double currentWeight;
  final DateTime? nextVisitDate;
  final String? nextVisitReason;
  final DateTime? nextVaccineDate;
  final String? nextVaccineName;

  VetVisit({
    required this.visitId,
    required this.visitedReason,
    required this.visitDate,
    required this.currentWeight,
    this.nextVisitDate,
    this.nextVisitReason,
    this.nextVaccineDate,
    this.nextVaccineName,
  });

  factory VetVisit.fromJson(Map<String, dynamic> json) {
    return VetVisit(
      visitId: json['visitId'] is int
          ? json['visitId']
          : int.tryParse(json['visitId'].toString()) ?? 0,
      visitedReason: json['visitedReason']?.toString() ?? '',
      visitDate: DateTime.parse(json['visitDate'].toString()),
      currentWeight: (json['currentWeight'] is num)
          ? (json['currentWeight'] as num).toDouble()
          : double.tryParse(json['currentWeight'].toString()) ?? 0.0,
      nextVisitDate: json['nextVisitDate'] != null
          ? DateTime.parse(json['nextVisitDate'].toString())
          : null,
      nextVisitReason: json['nextVisitReason']?.toString(),
      nextVaccineDate: json['nextVaccineDate'] != null
          ? DateTime.parse(json['nextVaccineDate'].toString())
          : null,
      nextVaccineName: json['nextVaccineName']?.toString(),
    );
  }
}
