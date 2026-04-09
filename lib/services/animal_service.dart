import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../models/models.dart';

class AnimalService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Create animal
  Future<String> createAnimal(Animal animal) async {
    try {
      final DocumentReference docRef = await _firestore
          .collection('animals')
          .add(animal.toMap());
      return docRef.id;
    } catch (e) {
      print('Error creating animal: $e');
      rethrow;
    }
  }

  // Get animals by user ID
  Future<List<Animal>> getAnimalsByUserId(String userId) async {
    try {
      print('🐄 Fetching animals for user: $userId');

      // Simple query without composite index requirement
      final QuerySnapshot querySnapshot = await _firestore
          .collection('animals')
          .where('userId', isEqualTo: userId)
          .get();

      print('📊 Raw query found ${querySnapshot.docs.length} animals');

      // Filter and sort in memory (case-insensitive status check)
      final animals = querySnapshot.docs
          .map(
            (doc) => Animal.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .where((animal) => animal.status.toLowerCase() == 'active')
          .toList();

      print('✅ After filtering for active status: ${animals.length} animals');

      // Sort by createdAt (newest first)
      animals.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return animals;
    } catch (e) {
      print('❌ Error getting animals by user ID: $e');
      return [];
    }
  }

  // Get animal by ID
  Future<Animal?> getAnimalById(String animalId) async {
    try {
      final DocumentSnapshot doc = await _firestore
          .collection('animals')
          .doc(animalId)
          .get();

      if (doc.exists) {
        return Animal.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
    } catch (e) {
      print('Error getting animal by ID: $e');
    }
    return null;
  }

  // Update animal
  Future<void> updateAnimal(String animalId, Animal animal) async {
    try {
      await _firestore
          .collection('animals')
          .doc(animalId)
          .update(animal.toMap());
    } catch (e) {
      print('Error updating animal: $e');
      rethrow;
    }
  }

  // Delete animal (soft delete by changing status)
  Future<void> deleteAnimal(String animalId) async {
    try {
      await _firestore.collection('animals').doc(animalId).update({
        'status': 'deleted',
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      print('Error deleting animal: $e');
      rethrow;
    }
  }

  // Upload animal image
  Future<String?> uploadAnimalImage(String animalId, File imageFile) async {
    try {
      print('📸 Starting image upload for animal: $animalId');
      print('📁 Image file path: ${imageFile.path}');
      print('📦 Image file size: ${await imageFile.length()} bytes');

      // Verify file exists
      if (!await imageFile.exists()) {
        print('❌ Image file does not exist!');
        throw Exception('Image file not found');
      }

      final String fileName =
          'animal_images/${animalId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      print('🔧 Creating storage reference: $fileName');

      final Reference ref = _storage.ref().child(fileName);

      print('⬆️ Starting upload task...');
      final UploadTask uploadTask = ref.putFile(imageFile);

      // Monitor upload progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress =
            (snapshot.bytesTransferred / snapshot.totalBytes) * 100;
        print('📊 Upload progress: ${progress.toStringAsFixed(2)}%');
      });

      final TaskSnapshot snapshot = await uploadTask;
      print('✅ Upload completed successfully');

      final downloadUrl = await snapshot.ref.getDownloadURL();
      print('🔗 Download URL: $downloadUrl');

      return downloadUrl;
    } catch (e) {
      print('❌ Error uploading animal image: $e');
      print('📋 Error type: ${e.runtimeType}');
      if (e is FirebaseException) {
        print('🔥 Firebase error code: ${e.code}');
        print('🔥 Firebase error message: ${e.message}');
      }
      rethrow;
    }
  }

  // Get animals by species
  Future<List<Animal>> getAnimalsBySpecies(
    String userId,
    String species,
  ) async {
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection('animals')
          .where('userId', isEqualTo: userId)
          .where('species', isEqualTo: species)
          .where('status', isEqualTo: 'active')
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map(
            (doc) => Animal.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();
    } catch (e) {
      print('Error getting animals by species: $e');
      return [];
    }
  }

  // Get animals by gender
  Future<List<Animal>> getAnimalsByGender(String userId, String gender) async {
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection('animals')
          .where('userId', isEqualTo: userId)
          .where('gender', isEqualTo: gender)
          .where('status', isEqualTo: 'active')
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map(
            (doc) => Animal.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();
    } catch (e) {
      print('Error getting animals by gender: $e');
      return [];
    }
  }

  // Search animals by name or tag number
  Future<List<Animal>> searchAnimals(String userId, String query) async {
    try {
      final String lowerQuery = query.toLowerCase();

      // Get all animals for the user first (Firestore doesn't support full-text search)
      final List<Animal> allAnimals = await getAnimalsByUserId(userId);

      // Filter locally
      return allAnimals
          .where(
            (animal) =>
                animal.name.toLowerCase().contains(lowerQuery) ||
                animal.tagNumber.toLowerCase().contains(lowerQuery) ||
                animal.breed.toLowerCase().contains(lowerQuery),
          )
          .toList();
    } catch (e) {
      print('Error searching animals: $e');
      return [];
    }
  }

  // Get animal statistics
  Future<Map<String, dynamic>> getAnimalStatistics(String userId) async {
    try {
      final List<Animal> animals = await getAnimalsByUserId(userId);

      final Map<String, int> speciesCount = {};
      final Map<String, int> genderCount = {'male': 0, 'female': 0};

      for (final animal in animals) {
        // Count by species
        speciesCount[animal.species] = (speciesCount[animal.species] ?? 0) + 1;

        // Count by gender
        genderCount[animal.gender] = (genderCount[animal.gender] ?? 0) + 1;
      }

      return {
        'totalAnimals': animals.length,
        'speciesCount': speciesCount,
        'genderCount': genderCount,
        'averageAge': _calculateAverageAge(animals),
      };
    } catch (e) {
      print('Error getting animal statistics: $e');
      return {
        'totalAnimals': 0,
        'speciesCount': <String, int>{},
        'genderCount': {'male': 0, 'female': 0},
        'averageAge': 0.0,
      };
    }
  }

  double _calculateAverageAge(List<Animal> animals) {
    if (animals.isEmpty) return 0.0;

    final int totalAgeInDays = animals.fold(
      0,
      (total, animal) => total + animal.ageInDays,
    );
    return totalAgeInDays / animals.length / 365.25; // Convert to years
  }

  // Stream animals by user ID for real-time updates
  Stream<List<Animal>> streamAnimalsByUserId(String userId) {
    return _firestore
        .collection('animals')
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: 'active')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Animal.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }
}
