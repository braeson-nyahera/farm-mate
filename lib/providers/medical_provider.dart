import 'package:flutter/material.dart';
import '../models/medical_record.dart';
import '../services/medical_service.dart';

class MedicalProvider with ChangeNotifier {
  final MedicalService _medicalService = MedicalService();

  List<MedicalRecord> _medicalRecords = [];
  List<MedicalRecord> _upcomingVaccinations = [];
  List<MedicalRecord> _overdueTreatments = [];
  Map<String, int> _medicalStats = {};

  bool _isLoading = false;
  String? _error;

  // Getters
  List<MedicalRecord> get medicalRecords => _medicalRecords;
  List<MedicalRecord> get upcomingVaccinations => _upcomingVaccinations;
  List<MedicalRecord> get overdueTreatments => _overdueTreatments;
  Map<String, int> get medicalStats => _medicalStats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load all medical records
  Future<void> loadMedicalRecords() async {
    _setLoading(true);
    try {
      _medicalRecords = await _medicalService.getAllMedicalRecords();
      _error = null;
    } catch (e) {
      _error = e.toString();
      print('Error loading medical records: $e');
    }
    _setLoading(false);
  }

  /// Load medical records for a specific animal
  Future<void> loadMedicalRecordsByAnimal(String animalId) async {
    _setLoading(true);
    try {
      _medicalRecords = await _medicalService.getMedicalRecordsByAnimal(
        animalId,
      );
      _error = null;
    } catch (e) {
      _error = e.toString();
      print('Error loading medical records for animal: $e');
    }
    _setLoading(false);
  }

  /// Load medical records by treatment type
  Future<void> loadMedicalRecordsByType(String treatmentType) async {
    _setLoading(true);
    try {
      _medicalRecords = await _medicalService.getMedicalRecordsByType(
        treatmentType,
      );
      _error = null;
    } catch (e) {
      _error = e.toString();
      print('Error loading medical records by type: $e');
    }
    _setLoading(false);
  }

  /// Create a new medical record
  Future<bool> createMedicalRecord(MedicalRecord record) async {
    _setLoading(true);
    try {
      await _medicalService.createMedicalRecord(record);

      // Emit medical notification based on treatment type
      if (record.treatmentType.contains('vaccine') ||
          record.treatmentType.contains('Vaccine')) {
        print('💉 Vaccination record created for animal ${record.animalId}');
      } else if (record.treatmentType.contains('medication') ||
          record.treatmentType.contains('Medication')) {
        print('💊 Medication record created for animal ${record.animalId}');
      } else if (record.treatmentType.contains('health') ||
          record.treatmentType.contains('Health')) {
        print('🏥 Health check recorded for animal ${record.animalId}');
      }

      await loadMedicalRecords(); // Refresh the list
      _error = null;
      return true;
    } catch (e) {
      _error = e.toString();
      print('Error creating medical record: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Update an existing medical record
  Future<bool> updateMedicalRecord(
    String recordId,
    MedicalRecord record,
  ) async {
    _setLoading(true);
    try {
      await _medicalService.updateMedicalRecord(recordId, record);
      await loadMedicalRecords(); // Refresh the list
      _error = null;
      return true;
    } catch (e) {
      _error = e.toString();
      print('Error updating medical record: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Delete a medical record
  Future<bool> deleteMedicalRecord(String recordId) async {
    _setLoading(true);
    try {
      await _medicalService.deleteMedicalRecord(recordId);
      _medicalRecords.removeWhere((record) => record.medicalId == recordId);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      print('Error deleting medical record: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Load upcoming vaccinations
  Future<void> loadUpcomingVaccinations() async {
    try {
      _upcomingVaccinations = await _medicalService.getUpcomingVaccinations();
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      print('Error loading upcoming vaccinations: $e');
    }
  }

  /// Load overdue treatments
  Future<void> loadOverdueTreatments() async {
    try {
      _overdueTreatments = await _medicalService.getOverdueTreatments();
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      print('Error loading overdue treatments: $e');
    }
  }

  /// Load medical statistics
  Future<void> loadMedicalStatistics() async {
    try {
      _medicalStats = await _medicalService.getMedicalStatistics();
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      print('Error loading medical statistics: $e');
    }
  }

  /// Get medical record by ID
  Future<MedicalRecord?> getMedicalRecordById(String recordId) async {
    try {
      return await _medicalService.getMedicalRecordById(recordId);
    } catch (e) {
      _error = e.toString();
      print('Error getting medical record by ID: $e');
      return null;
    }
  }

  /// Filter medical records by date range
  List<MedicalRecord> getRecordsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) {
    return _medicalRecords.where((record) {
      return record.treatmentDate.isAfter(
            startDate.subtract(const Duration(days: 1)),
          ) &&
          record.treatmentDate.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  /// Filter medical records by status
  List<MedicalRecord> getRecordsByStatus(String status) {
    return _medicalRecords.where((record) => record.status == status).toList();
  }

  /// Get records for a specific veterinarian
  List<MedicalRecord> getRecordsByVet(String vetName) {
    return _medicalRecords
        .where(
          (record) =>
              record.vetName.toLowerCase().contains(vetName.toLowerCase()),
        )
        .toList();
  }

  /// Search medical records
  List<MedicalRecord> searchRecords(String query) {
    final lowerQuery = query.toLowerCase();
    return _medicalRecords.where((record) {
      return record.description.toLowerCase().contains(lowerQuery) ||
          record.medication.toLowerCase().contains(lowerQuery) ||
          record.vetName.toLowerCase().contains(lowerQuery) ||
          record.treatmentType.toLowerCase().contains(lowerQuery) ||
          (record.diagnosis?.toLowerCase().contains(lowerQuery) ?? false) ||
          (record.prescription?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  /// Get total treatment cost
  double getTotalCost() {
    return _medicalRecords
        .where((record) => record.cost != null)
        .fold(0.0, (sum, record) => sum + (record.cost ?? 0.0));
  }

  /// Get cost by treatment type
  Map<String, double> getCostByTreatmentType() {
    final costMap = <String, double>{};

    for (final record in _medicalRecords) {
      if (record.cost != null) {
        final type = record.treatmentType;
        costMap[type] = (costMap[type] ?? 0.0) + record.cost!;
      }
    }

    return costMap;
  }

  /// Clear all data
  void clearData() {
    _medicalRecords.clear();
    _upcomingVaccinations.clear();
    _overdueTreatments.clear();
    _medicalStats.clear();
    _error = null;
    _isLoading = false;
    notifyListeners();
  }

  /// Refresh all medical data
  Future<void> refreshAllData() async {
    await Future.wait([
      loadMedicalRecords(),
      loadUpcomingVaccinations(),
      loadOverdueTreatments(),
      loadMedicalStatistics(),
    ]);
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    // Use post-frame callback to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }
}
