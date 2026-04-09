import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../utils/app_theme.dart';
import '../../providers/animal_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/animal.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/loading_overlay.dart';

class AnimalRegistrationScreen extends StatefulWidget {
  final Animal? animal; // For editing existing animals

  const AnimalRegistrationScreen({super.key, this.animal});

  @override
  State<AnimalRegistrationScreen> createState() =>
      _AnimalRegistrationScreenState();
}

class _AnimalRegistrationScreenState extends State<AnimalRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _tagNumberController = TextEditingController();
  final _breedController = TextEditingController();

  String _selectedSpecies = 'Cattle';
  String _selectedGender = 'Female';
  String _selectedStatus = 'Active';
  DateTime _selectedBirthDate = DateTime.now().subtract(
    const Duration(days: 30),
  );
  File? _selectedImage;

  final ImagePicker _picker = ImagePicker();

  final List<String> _speciesOptions = [
    'Cattle',
    'Goat',
    'Sheep',
    'Poultry',
    'Pig',
    'Other',
  ];

  final List<String> _genderOptions = ['Female', 'Male'];
  final List<String> _statusOptions = ['Active', 'Sold', 'Deceased'];

  bool get _isEditing => widget.animal != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _populateFieldsForEditing();
    }
  }

  void _populateFieldsForEditing() {
    final animal = widget.animal!;
    _nameController.text = animal.name;
    _tagNumberController.text = animal.tagNumber;
    _breedController.text = animal.breed;
    _selectedSpecies = animal.species;
    _selectedGender = animal.gender;
    _selectedStatus = animal.status;
    _selectedBirthDate = animal.birthDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _tagNumberController.dispose();
    _breedController.dispose();
    super.dispose();
  }

  Future<void> _selectImage() async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source != null) {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    }
  }

  Future<void> _selectBirthDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedBirthDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedBirthDate) {
      setState(() {
        _selectedBirthDate = picked;
      });
    }
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  String? _validateTagNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Tag number is required';
    }
    if (value.length < 2) {
      return 'Tag number must be at least 2 characters';
    }
    return null;
  }

  Future<void> _saveAnimal() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final animalProvider = Provider.of<AnimalProvider>(context, listen: false);

    if (authProvider.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must be logged in to save animals'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    // Show progress indicator
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                _selectedImage != null
                    ? 'Saving animal and uploading image...'
                    : 'Saving animal...',
              ),
            ],
          ),
          duration: const Duration(seconds: 10),
          backgroundColor: AppTheme.primaryColor,
        ),
      );
    }

    final now = DateTime.now();
    final animal = Animal(
      animalId: _isEditing ? widget.animal!.animalId : '',
      userId: authProvider.currentUser!.userId,
      name: _nameController.text.trim(),
      species: _selectedSpecies,
      breed: _breedController.text.trim(),
      gender: _selectedGender,
      birthDate: _selectedBirthDate,
      tagNumber: _tagNumberController.text.trim(),
      imageUrl: widget.animal?.imageUrl, // Will be updated after image upload
      status: _selectedStatus,
      createdAt: _isEditing ? widget.animal!.createdAt : now,
      updatedAt: now,
    );

    bool success;
    String? animalId;

    // First, create or update the animal
    if (_isEditing) {
      success = await animalProvider.updateAnimal(
        widget.animal!.animalId,
        animal,
      );
      animalId = widget.animal!.animalId;
    } else {
      success = await animalProvider.createAnimal(animal);
      // Get the ID of the newly created animal
      if (success && animalProvider.animals.isNotEmpty) {
        animalId = animalProvider.animals.first.animalId;
      }
    }

    // If animal was saved successfully and there's an image to upload
    if (success && _selectedImage != null && animalId != null) {
      print('📸 Uploading image for animal: $animalId');

      // Upload the image
      final imageUrl = await animalProvider.uploadAnimalImage(
        animalId,
        _selectedImage!,
      );

      // Update the animal with the image URL
      if (imageUrl != null) {
        print('✅ Image uploaded successfully: $imageUrl');
        final updatedAnimal = animal.copyWith(
          animalId: animalId,
          imageUrl: imageUrl,
          updatedAt: DateTime.now(),
        );
        await animalProvider.updateAnimal(animalId, updatedAnimal);
      } else {
        print('⚠️ Image upload returned null URL');
      }
    }

    // Hide progress indicator
    if (mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    }

    if (success && mounted) {
      Navigator.pop(context, true); // Return true to indicate success
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Animal updated successfully!'
                : 'Animal registered successfully!',
          ),
          backgroundColor: AppTheme.successColor,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(animalProvider.errorMessage ?? 'Failed to save animal'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.agriculture, size: 32, color: Colors.white),
            const SizedBox(width: AppTheme.spacing8),
            Text(_isEditing ? 'Edit Animal' : 'Register Animal'),
          ],
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Delete Animal'),
                    content: const Text(
                      'Are you sure you want to delete this animal? This action cannot be undone.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: TextButton.styleFrom(
                          foregroundColor: AppTheme.errorColor,
                        ),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  final animalProvider = Provider.of<AnimalProvider>(
                    context,
                    listen: false,
                  );
                  final success = await animalProvider.deleteAnimal(
                    widget.animal!.animalId,
                  );

                  if (success) {
                    if (mounted) {
                      Navigator.pop(context, true);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Animal deleted successfully'),
                          backgroundColor: AppTheme.successColor,
                        ),
                      );
                    }
                  }
                }
              },
            ),
        ],
      ),
      body: Consumer<AnimalProvider>(
        builder: (context, animalProvider, child) {
          return LoadingOverlay(
            isLoading: animalProvider.isLoading,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Image Selection
                    Center(
                      child: GestureDetector(
                        onTap: _selectImage,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryLightColor.withValues(
                              alpha: 0.1,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.primaryColor,
                              width: 2,
                            ),
                          ),
                          child: _selectedImage != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.file(
                                    _selectedImage!,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : widget.animal?.imageUrl != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.network(
                                    widget.animal!.imageUrl!,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.camera_alt,
                                      size: 40,
                                      color: AppTheme.primaryColor,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Add Photo',
                                      style: TextStyle(
                                        color: AppTheme.primaryColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),

                    const SizedBox(height: AppTheme.spacing24),

                    // Animal Name
                    CustomTextField(
                      controller: _nameController,
                      label: 'Animal Name',
                      hint: 'Enter animal name',
                      prefixIcon: Icons.pets,
                      validator: (value) =>
                          _validateRequired(value, 'Animal name'),
                    ),

                    const SizedBox(height: AppTheme.spacing16),

                    // Tag Number
                    CustomTextField(
                      controller: _tagNumberController,
                      label: 'Tag Number',
                      hint: 'Enter unique tag number',
                      prefixIcon: Icons.local_offer,
                      validator: _validateTagNumber,
                    ),

                    const SizedBox(height: AppTheme.spacing16),

                    // Species Selection
                    DropdownButtonFormField<String>(
                      value: _selectedSpecies,
                      decoration: InputDecoration(
                        labelText: 'Species',
                        prefixIcon: const Icon(Icons.category),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      items: _speciesOptions.map((species) {
                        return DropdownMenuItem(
                          value: species,
                          child: Text(species),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedSpecies = value!;
                        });
                      },
                      validator: (value) => _validateRequired(value, 'Species'),
                    ),

                    const SizedBox(height: AppTheme.spacing16),

                    // Breed
                    CustomTextField(
                      controller: _breedController,
                      label: 'Breed',
                      hint: 'Enter breed',
                      prefixIcon: Icons.fingerprint,
                      validator: (value) => _validateRequired(value, 'Breed'),
                    ),

                    const SizedBox(height: AppTheme.spacing16),

                    // Gender Selection
                    DropdownButtonFormField<String>(
                      value: _selectedGender,
                      decoration: InputDecoration(
                        labelText: 'Gender',
                        prefixIcon: const Icon(Icons.wc),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      items: _genderOptions.map((gender) {
                        return DropdownMenuItem(
                          value: gender,
                          child: Text(gender),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedGender = value!;
                        });
                      },
                      validator: (value) => _validateRequired(value, 'Gender'),
                    ),

                    const SizedBox(height: AppTheme.spacing16),

                    // Birth Date Selection
                    InkWell(
                      onTap: _selectBirthDate,
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Birth Date',
                          prefixIcon: const Icon(Icons.calendar_today),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_selectedBirthDate.day}/${_selectedBirthDate.month}/${_selectedBirthDate.year}',
                              style: const TextStyle(fontSize: 16),
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: AppTheme.spacing16),

                    // Status Selection
                    DropdownButtonFormField<String>(
                      value: _selectedStatus,
                      decoration: InputDecoration(
                        labelText: 'Status',
                        prefixIcon: const Icon(Icons.info),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      items: _statusOptions.map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedStatus = value!;
                        });
                      },
                      validator: (value) => _validateRequired(value, 'Status'),
                    ),

                    const SizedBox(height: AppTheme.spacing32),

                    // Save Button
                    ElevatedButton(
                      onPressed: _saveAnimal,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 2,
                      ),
                      child: Text(
                        _isEditing ? 'Update Animal' : 'Register Animal',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(height: AppTheme.spacing16),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
