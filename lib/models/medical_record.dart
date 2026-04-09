import 'package:cloud_firestore/cloud_firestore.dart';

class MedicalRecord {
  final String medicalId;
  final String animalId;
  final DateTime treatmentDate;
  final String description;
  final String medication;
  final String vetName;
  final String
  treatmentType; // 'vaccination', 'treatment', 'checkup', 'surgery'
  final double? cost;
  final String? diagnosis;
  final String? prescription;
  final DateTime? nextAppointment;
  final String status; // 'completed', 'ongoing', 'scheduled'
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  MedicalRecord({
    required this.medicalId,
    required this.animalId,
    required this.treatmentDate,
    required this.description,
    required this.medication,
    required this.vetName,
    required this.treatmentType,
    this.cost,
    this.diagnosis,
    this.prescription,
    this.nextAppointment,
    this.status = 'completed',
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MedicalRecord.fromMap(Map<String, dynamic> map, String id) {
    return MedicalRecord(
      medicalId: id,
      animalId: map['animalId'] ?? '',
      treatmentDate:
          (map['treatmentDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      description: map['description'] ?? '',
      medication: map['medication'] ?? '',
      vetName: map['vetName'] ?? '',
      treatmentType: map['treatmentType'] ?? 'treatment',
      cost: map['cost']?.toDouble(),
      diagnosis: map['diagnosis'],
      prescription: map['prescription'],
      nextAppointment: (map['nextAppointment'] as Timestamp?)?.toDate(),
      status: map['status'] ?? 'completed',
      notes: map['notes'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'animalId': animalId,
      'treatmentDate': Timestamp.fromDate(treatmentDate),
      'description': description,
      'medication': medication,
      'vetName': vetName,
      'treatmentType': treatmentType,
      'cost': cost,
      'diagnosis': diagnosis,
      'prescription': prescription,
      'nextAppointment': nextAppointment != null
          ? Timestamp.fromDate(nextAppointment!)
          : null,
      'status': status,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  MedicalRecord copyWith({
    String? medicalId,
    String? animalId,
    DateTime? treatmentDate,
    String? description,
    String? medication,
    String? vetName,
    String? treatmentType,
    double? cost,
    String? diagnosis,
    String? prescription,
    DateTime? nextAppointment,
    String? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MedicalRecord(
      medicalId: medicalId ?? this.medicalId,
      animalId: animalId ?? this.animalId,
      treatmentDate: treatmentDate ?? this.treatmentDate,
      description: description ?? this.description,
      medication: medication ?? this.medication,
      vetName: vetName ?? this.vetName,
      treatmentType: treatmentType ?? this.treatmentType,
      cost: cost ?? this.cost,
      diagnosis: diagnosis ?? this.diagnosis,
      prescription: prescription ?? this.prescription,
      nextAppointment: nextAppointment ?? this.nextAppointment,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  void logTreatment() {
    // Log treatment logic will be implemented in the medical service
  }

  void updateTreatment() {
    // Update treatment logic will be implemented in the medical service
  }

  bool get isVaccination {
    return treatmentType.toLowerCase() == 'vaccination';
  }

  bool get hasNextAppointment {
    return nextAppointment != null && nextAppointment!.isAfter(DateTime.now());
  }

  int get daysUntilNextAppointment {
    if (nextAppointment == null) return -1;
    return nextAppointment!.difference(DateTime.now()).inDays;
  }

  bool get isUpcoming {
    return hasNextAppointment && daysUntilNextAppointment <= 7;
  }

  String get treatmentSummary {
    return '$treatmentType: $description';
  }
}
