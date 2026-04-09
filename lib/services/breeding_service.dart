import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class BreedingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create breeding record
  Future<String> createBreedingRecord(BreedingRecord record) async {
    try {
      final docRef = await _firestore
          .collection('breeding_records')
          .add(record.toMap());
      print('Breeding record created with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('Error creating breeding record: $e');
      throw Exception('Failed to create breeding record: $e');
    }
  }

  // Get breeding records by animal ID
  Future<List<BreedingRecord>> getBreedingRecordsByAnimalId(
    String animalId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection('breeding_records')
          .where('animalId', isEqualTo: animalId)
          .orderBy('serviceDate', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => BreedingRecord.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      print('Error fetching breeding records: $e');
      throw Exception('Failed to fetch breeding records: $e');
    }
  }

  // Get breeding records by user ID (through animal ownership)
  Future<List<BreedingRecord>> getBreedingRecordsByUserId(String userId) async {
    try {
      // First get all animals owned by the user
      final animalsSnapshot = await _firestore
          .collection('animals')
          .where('userId', isEqualTo: userId)
          .get();

      final animalIds = animalsSnapshot.docs.map((doc) => doc.id).toList();

      if (animalIds.isEmpty) {
        return [];
      }

      // Then get all breeding records for these animals
      final breedingSnapshot = await _firestore
          .collection('breeding_records')
          .where('animalId', whereIn: animalIds)
          .orderBy('serviceDate', descending: true)
          .get();

      return breedingSnapshot.docs
          .map((doc) => BreedingRecord.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      print('Error fetching user breeding records: $e');
      throw Exception('Failed to fetch breeding records: $e');
    }
  }

  // Update breeding record
  Future<void> updateBreedingRecord(
    String recordId,
    BreedingRecord record,
  ) async {
    try {
      await _firestore
          .collection('breeding_records')
          .doc(recordId)
          .update(record.toMap());
      print('Breeding record updated: $recordId');
    } catch (e) {
      print('Error updating breeding record: $e');
      throw Exception('Failed to update breeding record: $e');
    }
  }

  // Delete breeding record
  Future<void> deleteBreedingRecord(String recordId) async {
    try {
      await _firestore.collection('breeding_records').doc(recordId).delete();
      print('Breeding record deleted: $recordId');
    } catch (e) {
      print('Error deleting breeding record: $e');
      throw Exception('Failed to delete breeding record: $e');
    }
  }

  // Stream breeding records by animal ID for real-time updates
  Stream<List<BreedingRecord>> streamBreedingRecordsByAnimalId(
    String animalId,
  ) {
    return _firestore
        .collection('breeding_records')
        .where('animalId', isEqualTo: animalId)
        .orderBy('serviceDate', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => BreedingRecord.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // Stream breeding records by user ID for real-time updates
  Stream<List<BreedingRecord>> streamBreedingRecordsByUserId(String userId) {
    // Note: This is a simplified approach. In a production app, you might want to
    // use a compound query or maintain a user-specific breeding records collection
    return _firestore
        .collection('breeding_records')
        .orderBy('serviceDate', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
          // Filter records by checking if the animal belongs to the user
          List<BreedingRecord> userRecords = [];

          for (var doc in snapshot.docs) {
            final record = BreedingRecord.fromMap(doc.data(), doc.id);

            // Check if this animal belongs to the user
            try {
              final animalDoc = await _firestore
                  .collection('animals')
                  .doc(record.animalId)
                  .get();

              if (animalDoc.exists && animalDoc.data()?['userId'] == userId) {
                userRecords.add(record);
              }
            } catch (e) {
              print('Error checking animal ownership: $e');
            }
          }

          return userRecords;
        });
  }

  // Get breeding statistics for a user
  Future<Map<String, dynamic>> getBreedingStatistics(String userId) async {
    try {
      final records = await getBreedingRecordsByUserId(userId);

      final stats = {
        'totalBreedings': records.length,
        'activePregnancies': records
            .where((r) => r.status == 'confirmed_pregnant')
            .length,
        'successfulDeliveries': records
            .where((r) => r.status == 'delivered')
            .length,
        'pendingConfirmations': records.where((r) => r.status == 'bred').length,
        'overdueDeliveries': records
            .where((r) => r.isOverdue && r.status == 'confirmed_pregnant')
            .length,
        'totalOffspring': records.fold<int>(
          0,
          (sum, r) => sum + (r.numberOfOffspring ?? 0),
        ),
        'successRate': records.isEmpty
            ? 0.0
            : (records.where((r) => r.status == 'delivered').length /
                  records.length *
                  100),
      };

      return stats;
    } catch (e) {
      print('Error calculating breeding statistics: $e');
      throw Exception('Failed to calculate breeding statistics: $e');
    }
  }

  // Get animals due for delivery soon (within specified days)
  Future<List<Map<String, dynamic>>> getAnimalsDueSoon(
    String userId, {
    int days = 7,
  }) async {
    try {
      final records = await getBreedingRecordsByUserId(userId);
      final dueSoon = <Map<String, dynamic>>[];

      for (var record in records) {
        if (record.status == 'confirmed_pregnant' &&
            record.gestationDaysRemaining <= days &&
            record.gestationDaysRemaining >= 0) {
          // Get animal details
          try {
            final animalDoc = await _firestore
                .collection('animals')
                .doc(record.animalId)
                .get();

            if (animalDoc.exists) {
              final animal = Animal.fromMap(animalDoc.data()!, animalDoc.id);
              dueSoon.add({
                'animal': animal,
                'breedingRecord': record,
                'daysRemaining': record.gestationDaysRemaining,
              });
            }
          } catch (e) {
            print('Error fetching animal details: $e');
          }
        }
      }

      // Sort by days remaining (most urgent first)
      dueSoon.sort((a, b) => a['daysRemaining'].compareTo(b['daysRemaining']));

      return dueSoon;
    } catch (e) {
      print('Error fetching animals due soon: $e');
      throw Exception('Failed to fetch animals due soon: $e');
    }
  }

  // Mark breeding as confirmed pregnant
  Future<void> confirmPregnancy(String recordId, {String? notes}) async {
    try {
      final updateData = {
        'status': 'confirmed_pregnant',
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      };

      if (notes != null) {
        updateData['notes'] = notes;
      }

      await _firestore
          .collection('breeding_records')
          .doc(recordId)
          .update(updateData);

      print('Pregnancy confirmed for record: $recordId');
    } catch (e) {
      print('Error confirming pregnancy: $e');
      throw Exception('Failed to confirm pregnancy: $e');
    }
  }

  // Record delivery
  Future<void> recordDelivery(
    String recordId, {
    required DateTime deliveryDate,
    required int numberOfOffspring,
    List<String>? offspringIds,
    String? notes,
  }) async {
    try {
      final updateData = {
        'status': 'delivered',
        'actualDeliveryDate': Timestamp.fromDate(deliveryDate),
        'numberOfOffspring': numberOfOffspring,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      };

      if (offspringIds != null) {
        updateData['offspringIds'] = offspringIds;
      }

      if (notes != null) {
        updateData['notes'] = notes;
      }

      await _firestore
          .collection('breeding_records')
          .doc(recordId)
          .update(updateData);

      print('Delivery recorded for record: $recordId');
    } catch (e) {
      print('Error recording delivery: $e');
      throw Exception('Failed to record delivery: $e');
    }
  }

  // Mark breeding as failed
  Future<void> markBreedingFailed(String recordId, {String? notes}) async {
    try {
      final updateData = {
        'status': 'failed',
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      };

      if (notes != null) {
        updateData['notes'] = notes;
      }

      await _firestore
          .collection('breeding_records')
          .doc(recordId)
          .update(updateData);

      print('Breeding marked as failed for record: $recordId');
    } catch (e) {
      print('Error marking breeding as failed: $e');
      throw Exception('Failed to mark breeding as failed: $e');
    }
  }
}
