import 'package:cloud_firestore/cloud_firestore.dart';

class Animal {
  final String animalId;
  final String userId;
  final String name;
  final String species; // 'cattle', 'goat', 'sheep', 'poultry', etc.
  final String breed;
  final String gender; // 'male', 'female'
  final DateTime birthDate;
  final String tagNumber;
  final String? imageUrl;
  final String status; // 'active', 'sold', 'deceased'
  final DateTime createdAt;
  final DateTime updatedAt;

  Animal({
    required this.animalId,
    required this.userId,
    required this.name,
    required this.species,
    required this.breed,
    required this.gender,
    required this.birthDate,
    required this.tagNumber,
    this.imageUrl,
    this.status = 'active',
    required this.createdAt,
    required this.updatedAt,
  });

  factory Animal.fromMap(Map<String, dynamic> map, String id) {
    return Animal(
      animalId: id,
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      species: map['species'] ?? '',
      breed: map['breed'] ?? '',
      gender: map['gender'] ?? '',
      birthDate: (map['birthDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      tagNumber: map['tagNumber'] ?? '',
      imageUrl: map['imageUrl'],
      status: map['status'] ?? 'active',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'species': species,
      'breed': breed,
      'gender': gender,
      'birthDate': Timestamp.fromDate(birthDate),
      'tagNumber': tagNumber,
      'imageUrl': imageUrl,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Animal copyWith({
    String? animalId,
    String? userId,
    String? name,
    String? species,
    String? breed,
    String? gender,
    DateTime? birthDate,
    String? tagNumber,
    String? imageUrl,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Animal(
      animalId: animalId ?? this.animalId,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      species: species ?? this.species,
      breed: breed ?? this.breed,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      tagNumber: tagNumber ?? this.tagNumber,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  void register() {
    // Registration logic will be implemented in the animal service
  }

  void updateDetails() {
    // Update logic will be implemented in the animal service
  }

  int get ageInDays {
    return DateTime.now().difference(birthDate).inDays;
  }

  int get ageInMonths {
    final now = DateTime.now();
    int monthsDifference =
        (now.year - birthDate.year) * 12 + now.month - birthDate.month;
    if (now.day < birthDate.day) {
      monthsDifference--;
    }
    return monthsDifference;
  }

  String get ageString {
    final months = ageInMonths;
    if (months < 12) {
      return '$months ${months == 1 ? 'month' : 'months'} old';
    } else {
      final years = months ~/ 12;
      final remainingMonths = months % 12;
      String ageStr = '$years ${years == 1 ? 'year' : 'years'}';
      if (remainingMonths > 0) {
        ageStr +=
            ' $remainingMonths ${remainingMonths == 1 ? 'month' : 'months'}';
      }
      return '$ageStr old';
    }
  }

  // Convenience getters for backward compatibility with task screens
  String get id => animalId;
  String get farmerId => userId;
  String get identificationNumber => tagNumber;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Animal &&
          runtimeType == other.runtimeType &&
          animalId == other.animalId &&
          userId == other.userId &&
          name == other.name &&
          species == other.species;

  @override
  int get hashCode =>
      animalId.hashCode ^ userId.hashCode ^ name.hashCode ^ species.hashCode;
}
