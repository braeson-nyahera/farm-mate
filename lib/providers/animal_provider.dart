import 'package:flutter/material.dart';
import 'dart:io';
import '../models/models.dart';
import '../services/animal_service.dart';

class AnimalProvider extends ChangeNotifier {
  final AnimalService _animalService = AnimalService();

  List<Animal> _animals = [];
  Animal? _selectedAnimal;
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic> _statistics = {};

  // Getters
  List<Animal> get animals => _animals;
  Animal? get selectedAnimal => _selectedAnimal;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic> get statistics => _statistics;

  // Load animals by user ID
  Future<void> loadAnimals(String userId) async {
    print('🔄 AnimalProvider: Loading animals for user: $userId');
    _setLoading(true);
    _clearError();

    try {
      _animals = await _animalService.getAnimalsByUserId(userId);
      print('✅ AnimalProvider: Loaded ${_animals.length} animals');
      _setLoading(false);
    } catch (e) {
      print('❌ AnimalProvider: Error loading animals: $e');
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Create animal
  Future<bool> createAnimal(Animal animal) async {
    _setLoading(true);
    _clearError();

    try {
      final animalId = await _animalService.createAnimal(animal);
      final newAnimal = animal.copyWith(animalId: animalId);
      _animals.insert(0, newAnimal);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Update animal
  Future<bool> updateAnimal(String animalId, Animal animal) async {
    _setLoading(true);
    _clearError();

    try {
      await _animalService.updateAnimal(animalId, animal);

      // Update local list
      final index = _animals.indexWhere((a) => a.animalId == animalId);
      if (index != -1) {
        _animals[index] = animal.copyWith(animalId: animalId);
      }

      // Update selected animal if it's the same
      if (_selectedAnimal?.animalId == animalId) {
        _selectedAnimal = animal.copyWith(animalId: animalId);
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Delete animal
  Future<bool> deleteAnimal(String animalId) async {
    _setLoading(true);
    _clearError();

    try {
      await _animalService.deleteAnimal(animalId);

      // Remove from local list
      _animals.removeWhere((animal) => animal.animalId == animalId);

      // Clear selected animal if it's the same
      if (_selectedAnimal?.animalId == animalId) {
        _selectedAnimal = null;
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Upload animal image
  Future<String?> uploadAnimalImage(String animalId, File imageFile) async {
    _setLoading(true);
    _clearError();

    try {
      final imageUrl = await _animalService.uploadAnimalImage(
        animalId,
        imageFile,
      );
      _setLoading(false);
      return imageUrl;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return null;
    }
  }

  // Get animal by ID
  Future<void> getAnimalById(String animalId) async {
    _setLoading(true);
    _clearError();

    try {
      _selectedAnimal = await _animalService.getAnimalById(animalId);
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Search animals
  Future<void> searchAnimals(String userId, String query) async {
    _setLoading(true);
    _clearError();

    try {
      _animals = await _animalService.searchAnimals(userId, query);
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Filter animals by species
  Future<void> filterBySpecies(String userId, String species) async {
    _setLoading(true);
    _clearError();

    try {
      _animals = await _animalService.getAnimalsBySpecies(userId, species);
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Filter animals by gender
  Future<void> filterByGender(String userId, String gender) async {
    _setLoading(true);
    _clearError();

    try {
      _animals = await _animalService.getAnimalsByGender(userId, gender);
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Load animal statistics
  Future<void> loadStatistics(String userId) async {
    try {
      _statistics = await _animalService.getAnimalStatistics(userId);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  // Set selected animal
  void setSelectedAnimal(Animal? animal) {
    _selectedAnimal = animal;
    notifyListeners();
  }

  // Clear selected animal
  void clearSelectedAnimal() {
    _selectedAnimal = null;
    notifyListeners();
  }

  // Get animals stream
  Stream<List<Animal>> getAnimalsStream(String userId) {
    return _animalService.streamAnimalsByUserId(userId);
  }

  // Helper methods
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

  // Clear error message
  void clearError() {
    _clearError();
  }

  // Get animals by species (from current list)
  List<Animal> getAnimalsBySpeciesLocal(String species) {
    return _animals.where((animal) => animal.species == species).toList();
  }

  // Get animals by gender (from current list)
  List<Animal> getAnimalsByGenderLocal(String gender) {
    return _animals.where((animal) => animal.gender == gender).toList();
  }

  // Get female animals for breeding
  List<Animal> getFemaleAnimals() {
    return _animals
        .where(
          (animal) => animal.gender == 'female' && animal.status == 'active',
        )
        .toList();
  }

  // Get male animals for breeding
  List<Animal> getMaleAnimals() {
    return _animals
        .where((animal) => animal.gender == 'male' && animal.status == 'active')
        .toList();
  }

  // Get animals count by species
  Map<String, int> getSpeciesCount() {
    final Map<String, int> speciesCount = {};
    for (final animal in _animals) {
      speciesCount[animal.species] = (speciesCount[animal.species] ?? 0) + 1;
    }
    return speciesCount;
  }

  // Get animals count by status
  Map<String, int> getStatusCount() {
    final Map<String, int> statusCount = {};
    for (final animal in _animals) {
      statusCount[animal.status] = (statusCount[animal.status] ?? 0) + 1;
    }
    return statusCount;
  }
}
