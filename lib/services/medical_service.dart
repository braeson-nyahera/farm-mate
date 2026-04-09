import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/medical_record.dart';

class MedicalService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user ID
  String? get _userId => _auth.currentUser?.uid;

  // Collection reference for medical records
  CollectionReference get _medicalCollection =>
      _firestore.collection('medical_records');

  /// Create a new medical record
  Future<String> createMedicalRecord(MedicalRecord record) async {
    try {
      print('Creating medical record for animal: ${record.animalId}');

      if (_userId == null) {
        throw Exception('User not authenticated');
      }

      final docRef = await _medicalCollection.add({
        ...record.toMap(),
        'farmerId': _userId,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('Medical record created successfully with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('Error creating medical record: $e');
      throw Exception('Failed to create medical record: $e');
    }
  }

  /// Get all medical records for a specific animal
  Future<List<MedicalRecord>> getMedicalRecordsByAnimal(String animalId) async {
    try {
      print('Fetching medical records for animal: $animalId');

      if (_userId == null) {
        throw Exception('User not authenticated');
      }

      final querySnapshot = await _medicalCollection
          .where('farmerId', isEqualTo: _userId)
          .where('animalId', isEqualTo: animalId)
          .orderBy('treatmentDate', descending: true)
          .get();

      return querySnapshot.docs
          .map(
            (doc) => MedicalRecord.fromMap(
              doc.data() as Map<String, dynamic>,
              doc.id,
            ),
          )
          .toList();
    } catch (e) {
      print('Error fetching medical records: $e');
      throw Exception('Failed to fetch medical records: $e');
    }
  }

  /// Get all medical records for the current farmer
  Future<List<MedicalRecord>> getAllMedicalRecords() async {
    try {
      if (_userId == null) {
        throw Exception('User not authenticated');
      }

      // First, get all animals for this user
      final animalsSnapshot = await _firestore
          .collection('animals')
          .where('userId', isEqualTo: _userId)
          .get();

      if (animalsSnapshot.docs.isEmpty) {
        return [];
      }

      // Get animal IDs
      final animalIds = animalsSnapshot.docs.map((doc) => doc.id).toList();

      // Now get medical records for these animals
      if (animalIds.isEmpty) {
        return [];
      }

      final List<MedicalRecord> allRecords = [];

      // Process in batches of 10 (Firestore limitation for 'in' queries)
      for (int i = 0; i < animalIds.length; i += 10) {
        final batch = animalIds.skip(i).take(10).toList();
        final querySnapshot = await _medicalCollection
            .where('animalId', whereIn: batch)
            .get();

        final records = querySnapshot.docs
            .map(
              (doc) => MedicalRecord.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ),
            )
            .toList();

        allRecords.addAll(records);
      }

      // Sort by treatment date
      allRecords.sort((a, b) => b.treatmentDate.compareTo(a.treatmentDate));

      return allRecords;
    } catch (e) {
      print('Error fetching all medical records: $e');
      throw Exception('Failed to fetch medical records: $e');
    }
  }

  /// Get medical record by ID
  Future<MedicalRecord?> getMedicalRecordById(String recordId) async {
    try {
      print('Fetching medical record: $recordId');

      final doc = await _medicalCollection.doc(recordId).get();

      if (doc.exists) {
        return MedicalRecord.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }
      return null;
    } catch (e) {
      print('Error fetching medical record: $e');
      throw Exception('Failed to fetch medical record: $e');
    }
  }

  /// Update medical record
  Future<void> updateMedicalRecord(
    String recordId,
    MedicalRecord record,
  ) async {
    try {
      print('Updating medical record: $recordId');

      if (_userId == null) {
        throw Exception('User not authenticated');
      }

      await _medicalCollection.doc(recordId).update({
        ...record.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('Medical record updated successfully');
    } catch (e) {
      print('Error updating medical record: $e');
      throw Exception('Failed to update medical record: $e');
    }
  }

  /// Delete medical record
  Future<void> deleteMedicalRecord(String recordId) async {
    try {
      print('Deleting medical record: $recordId');

      await _medicalCollection.doc(recordId).delete();

      print('Medical record deleted successfully');
    } catch (e) {
      print('Error deleting medical record: $e');
      throw Exception('Failed to delete medical record: $e');
    }
  }

  /// Get upcoming vaccinations (due within next 30 days)
  Future<List<MedicalRecord>> getUpcomingVaccinations() async {
    try {
      print('Fetching upcoming vaccinations');

      if (_userId == null) {
        throw Exception('User not authenticated');
      }

      final now = DateTime.now();
      final thirtyDaysLater = now.add(const Duration(days: 30));

      final querySnapshot = await _medicalCollection
          .where('farmerId', isEqualTo: _userId)
          .where('treatmentType', isEqualTo: 'vaccination')
          .where(
            'nextAppointment',
            isGreaterThanOrEqualTo: Timestamp.fromDate(now),
          )
          .where(
            'nextAppointment',
            isLessThanOrEqualTo: Timestamp.fromDate(thirtyDaysLater),
          )
          .orderBy('nextAppointment')
          .get();

      return querySnapshot.docs
          .map(
            (doc) => MedicalRecord.fromMap(
              doc.data() as Map<String, dynamic>,
              doc.id,
            ),
          )
          .toList();
    } catch (e) {
      print('Error fetching upcoming vaccinations: $e');
      throw Exception('Failed to fetch upcoming vaccinations: $e');
    }
  }

  /// Get overdue treatments
  Future<List<MedicalRecord>> getOverdueTreatments() async {
    try {
      print('Fetching overdue treatments');

      if (_userId == null) {
        throw Exception('User not authenticated');
      }

      final now = DateTime.now();

      final querySnapshot = await _medicalCollection
          .where('farmerId', isEqualTo: _userId)
          .where('nextAppointment', isLessThan: Timestamp.fromDate(now))
          .where('status', isEqualTo: 'scheduled')
          .orderBy('nextAppointment')
          .get();

      return querySnapshot.docs
          .map(
            (doc) => MedicalRecord.fromMap(
              doc.data() as Map<String, dynamic>,
              doc.id,
            ),
          )
          .toList();
    } catch (e) {
      print('Error fetching overdue treatments: $e');
      throw Exception('Failed to fetch overdue treatments: $e');
    }
  }

  /// Get medical records by type (vaccination, treatment, checkup, etc.)
  Future<List<MedicalRecord>> getMedicalRecordsByType(String recordType) async {
    try {
      print('Fetching medical records by type: $recordType');

      if (_userId == null) {
        throw Exception('User not authenticated');
      }

      final querySnapshot = await _medicalCollection
          .where('farmerId', isEqualTo: _userId)
          .where('treatmentType', isEqualTo: recordType)
          .orderBy('treatmentDate', descending: true)
          .get();

      return querySnapshot.docs
          .map(
            (doc) => MedicalRecord.fromMap(
              doc.data() as Map<String, dynamic>,
              doc.id,
            ),
          )
          .toList();
    } catch (e) {
      print('Error fetching medical records by type: $e');
      throw Exception('Failed to fetch medical records by type: $e');
    }
  }

  /// Get medical statistics
  Future<Map<String, int>> getMedicalStatistics() async {
    try {
      print('Fetching medical statistics');

      if (_userId == null) {
        throw Exception('User not authenticated');
      }

      final allRecords = await getAllMedicalRecords();

      final stats = <String, int>{};

      for (final record in allRecords) {
        final type = record.treatmentType;
        stats[type] = (stats[type] ?? 0) + 1;
      }

      // Add some additional useful stats
      final now = DateTime.now();
      final thisMonth = allRecords
          .where(
            (r) =>
                r.treatmentDate.year == now.year &&
                r.treatmentDate.month == now.month,
          )
          .length;

      final pending = allRecords.where((r) => r.status == 'pending').length;
      final completed = allRecords.where((r) => r.status == 'completed').length;

      stats['total'] = allRecords.length;
      stats['thisMonth'] = thisMonth;
      stats['pending'] = pending;
      stats['completed'] = completed;

      print('Medical statistics calculated: $stats');
      return stats;
    } catch (e) {
      print('Error calculating medical statistics: $e');
      return {};
    }
  }

  /// Stream medical records for real-time updates
  Stream<List<MedicalRecord>> streamMedicalRecords() {
    if (_userId == null) {
      return Stream.value([]);
    }

    return _medicalCollection
        .where('farmerId', isEqualTo: _userId)
        .orderBy('treatmentDate', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => MedicalRecord.fromMap(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ),
              )
              .toList(),
        );
  }
}
