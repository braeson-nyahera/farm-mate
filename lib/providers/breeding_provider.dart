import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/breeding_service.dart';

class BreedingProvider extends ChangeNotifier {
  final BreedingService _breedingService = BreedingService();

  List<BreedingRecord> _breedingRecords = [];
  BreedingRecord? _selectedBreedingRecord;
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic> _statistics = {};
  List<Map<String, dynamic>> _animalsDueSoon = [];

  // Getters
  List<BreedingRecord> get breedingRecords => _breedingRecords;
  BreedingRecord? get selectedBreedingRecord => _selectedBreedingRecord;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic> get statistics => _statistics;
  List<Map<String, dynamic>> get animalsDueSoon => _animalsDueSoon;

  // Load breeding records by user ID
  Future<void> loadBreedingRecords(String userId) async {
    _setLoading(true);
    _clearError();

    try {
      _breedingRecords = await _breedingService.getBreedingRecordsByUserId(
        userId,
      );
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Load breeding records for a specific animal
  Future<void> loadBreedingRecordsForAnimal(String animalId) async {
    _setLoading(true);
    _clearError();

    try {
      _breedingRecords = await _breedingService.getBreedingRecordsByAnimalId(
        animalId,
      );
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Create breeding record
  Future<bool> createBreedingRecord(BreedingRecord record) async {
    _setLoading(true);
    _clearError();

    try {
      final recordId = await _breedingService.createBreedingRecord(record);
      final newRecord = record.copyWith(breedingId: recordId);
      _breedingRecords.insert(0, newRecord);

      // Emit breeding notification based on status
      if (record.status == 'bred') {
        print('🐄 Breeding record created for animal ${record.animalId}');
      } else if (record.status == 'confirmed_pregnant') {
        print('🤰 Pregnancy confirmed for animal ${record.animalId}');
      } else if (record.status == 'delivered') {
        print('👶 Delivery recorded for animal ${record.animalId}');
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Update breeding record
  Future<bool> updateBreedingRecord(
    String recordId,
    BreedingRecord record,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      await _breedingService.updateBreedingRecord(recordId, record);

      // Update local list
      final index = _breedingRecords.indexWhere(
        (r) => r.breedingId == recordId,
      );
      if (index != -1) {
        _breedingRecords[index] = record.copyWith(breedingId: recordId);
      }

      // Update selected record if it's the same
      if (_selectedBreedingRecord?.breedingId == recordId) {
        _selectedBreedingRecord = record.copyWith(breedingId: recordId);
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Delete breeding record
  Future<bool> deleteBreedingRecord(String recordId) async {
    _setLoading(true);
    _clearError();

    try {
      await _breedingService.deleteBreedingRecord(recordId);

      // Remove from local list
      _breedingRecords.removeWhere((record) => record.breedingId == recordId);

      // Clear selected record if it's the same
      if (_selectedBreedingRecord?.breedingId == recordId) {
        _selectedBreedingRecord = null;
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Confirm pregnancy
  Future<bool> confirmPregnancy(String recordId, {String? notes}) async {
    _setLoading(true);
    _clearError();

    try {
      await _breedingService.confirmPregnancy(recordId, notes: notes);

      // Update local record
      final index = _breedingRecords.indexWhere(
        (r) => r.breedingId == recordId,
      );
      if (index != -1) {
        _breedingRecords[index] = _breedingRecords[index].copyWith(
          status: 'confirmed_pregnant',
          notes: notes ?? _breedingRecords[index].notes,
          updatedAt: DateTime.now(),
        );
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Record delivery
  Future<bool> recordDelivery(
    String recordId, {
    required DateTime deliveryDate,
    required int numberOfOffspring,
    List<String>? offspringIds,
    String? notes,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      await _breedingService.recordDelivery(
        recordId,
        deliveryDate: deliveryDate,
        numberOfOffspring: numberOfOffspring,
        offspringIds: offspringIds,
        notes: notes,
      );

      // Update local record
      final index = _breedingRecords.indexWhere(
        (r) => r.breedingId == recordId,
      );
      if (index != -1) {
        _breedingRecords[index] = _breedingRecords[index].copyWith(
          status: 'delivered',
          actualDeliveryDate: deliveryDate,
          numberOfOffspring: numberOfOffspring,
          offspringIds: offspringIds ?? _breedingRecords[index].offspringIds,
          notes: notes ?? _breedingRecords[index].notes,
          updatedAt: DateTime.now(),
        );
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Mark breeding as failed
  Future<bool> markBreedingFailed(String recordId, {String? notes}) async {
    _setLoading(true);
    _clearError();

    try {
      await _breedingService.markBreedingFailed(recordId, notes: notes);

      // Update local record
      final index = _breedingRecords.indexWhere(
        (r) => r.breedingId == recordId,
      );
      if (index != -1) {
        _breedingRecords[index] = _breedingRecords[index].copyWith(
          status: 'failed',
          notes: notes ?? _breedingRecords[index].notes,
          updatedAt: DateTime.now(),
        );
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Load breeding statistics
  Future<void> loadBreedingStatistics(String userId) async {
    _clearError();

    try {
      _statistics = await _breedingService.getBreedingStatistics(userId);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  // Load animals due soon
  Future<void> loadAnimalsDueSoon(String userId, {int days = 7}) async {
    _clearError();

    try {
      _animalsDueSoon = await _breedingService.getAnimalsDueSoon(
        userId,
        days: days,
      );
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  // Set selected breeding record
  void setSelectedBreedingRecord(BreedingRecord? record) {
    _selectedBreedingRecord = record;
    notifyListeners();
  }

  // Get breeding records by status
  List<BreedingRecord> getRecordsByStatus(String status) {
    return _breedingRecords.where((record) => record.status == status).toList();
  }

  // Get active pregnancies
  List<BreedingRecord> get activePregnancies {
    return getRecordsByStatus('confirmed_pregnant');
  }

  // Get pending confirmations
  List<BreedingRecord> get pendingConfirmations {
    return getRecordsByStatus('bred');
  }

  // Get recent deliveries
  List<BreedingRecord> get recentDeliveries {
    final delivered = getRecordsByStatus('delivered');
    delivered.sort(
      (a, b) => b.actualDeliveryDate!.compareTo(a.actualDeliveryDate!),
    );
    return delivered.take(10).toList();
  }

  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
