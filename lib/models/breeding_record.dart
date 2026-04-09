import 'package:cloud_firestore/cloud_firestore.dart';

class BreedingRecord {
  final String breedingId;
  final String animalId;
  final DateTime serviceDate;
  final DateTime expectedDueDate;
  final DateTime? actualDeliveryDate;
  final String method; // 'natural', 'ai' (artificial insemination)
  final String? maleParentId; // ID of the male animal used for breeding
  final String? maleParentName;
  final String status; // 'bred', 'confirmed_pregnant', 'delivered', 'failed'
  final int? numberOfOffspring;
  final List<String> offspringIds;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  BreedingRecord({
    required this.breedingId,
    required this.animalId,
    required this.serviceDate,
    required this.expectedDueDate,
    this.actualDeliveryDate,
    required this.method,
    this.maleParentId,
    this.maleParentName,
    this.status = 'bred',
    this.numberOfOffspring,
    this.offspringIds = const [],
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BreedingRecord.fromMap(Map<String, dynamic> map, String id) {
    return BreedingRecord(
      breedingId: id,
      animalId: map['animalId'] ?? '',
      serviceDate:
          (map['serviceDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      expectedDueDate:
          (map['expectedDueDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      actualDeliveryDate: (map['actualDeliveryDate'] as Timestamp?)?.toDate(),
      method: map['method'] ?? 'natural',
      maleParentId: map['maleParentId'],
      maleParentName: map['maleParentName'],
      status: map['status'] ?? 'bred',
      numberOfOffspring: map['numberOfOffspring'],
      offspringIds: List<String>.from(map['offspringIds'] ?? []),
      notes: map['notes'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'animalId': animalId,
      'serviceDate': Timestamp.fromDate(serviceDate),
      'expectedDueDate': Timestamp.fromDate(expectedDueDate),
      'actualDeliveryDate': actualDeliveryDate != null
          ? Timestamp.fromDate(actualDeliveryDate!)
          : null,
      'method': method,
      'maleParentId': maleParentId,
      'maleParentName': maleParentName,
      'status': status,
      'numberOfOffspring': numberOfOffspring,
      'offspringIds': offspringIds,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  BreedingRecord copyWith({
    String? breedingId,
    String? animalId,
    DateTime? serviceDate,
    DateTime? expectedDueDate,
    DateTime? actualDeliveryDate,
    String? method,
    String? maleParentId,
    String? maleParentName,
    String? status,
    int? numberOfOffspring,
    List<String>? offspringIds,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BreedingRecord(
      breedingId: breedingId ?? this.breedingId,
      animalId: animalId ?? this.animalId,
      serviceDate: serviceDate ?? this.serviceDate,
      expectedDueDate: expectedDueDate ?? this.expectedDueDate,
      actualDeliveryDate: actualDeliveryDate ?? this.actualDeliveryDate,
      method: method ?? this.method,
      maleParentId: maleParentId ?? this.maleParentId,
      maleParentName: maleParentName ?? this.maleParentName,
      status: status ?? this.status,
      numberOfOffspring: numberOfOffspring ?? this.numberOfOffspring,
      offspringIds: offspringIds ?? this.offspringIds,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  void addRecord() {
    // Add record logic will be implemented in the breeding service
  }

  void updateRecord() {
    // Update record logic will be implemented in the breeding service
  }

  int get gestationDaysRemaining {
    if (actualDeliveryDate != null) return 0;
    return expectedDueDate.difference(DateTime.now()).inDays;
  }

  bool get isOverdue {
    if (actualDeliveryDate != null) return false;
    return DateTime.now().isAfter(expectedDueDate);
  }

  int get gestationProgress {
    if (actualDeliveryDate != null) return 100;
    final totalDays = expectedDueDate.difference(serviceDate).inDays;
    final daysPassed = DateTime.now().difference(serviceDate).inDays;
    return ((daysPassed / totalDays) * 100).clamp(0, 100).round();
  }

  static DateTime calculateExpectedDueDate(
    DateTime serviceDate,
    String species,
  ) {
    // Gestation periods by species (in days)
    final gestationPeriods = {
      'cattle': 283,
      'goat': 150,
      'sheep': 147,
      'pig': 114,
      'horse': 340,
    };

    final gestationDays = gestationPeriods[species.toLowerCase()] ?? 283;
    return serviceDate.add(Duration(days: gestationDays));
  }
}
