import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/app_theme.dart';
import '../../providers/breeding_provider.dart';
import '../../providers/animal_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/models.dart';

class BreedingRecordScreen extends StatefulWidget {
  final BreedingRecord? breedingRecord;

  const BreedingRecordScreen({super.key, this.breedingRecord});

  @override
  State<BreedingRecordScreen> createState() => _BreedingRecordScreenState();
}

class _BreedingRecordScreenState extends State<BreedingRecordScreen> {
  final _formKey = GlobalKey<FormState>();

  String? _selectedAnimalId;
  String _selectedMethod = 'natural';
  String? _selectedMaleParentId;
  DateTime _serviceDate = DateTime.now();
  DateTime _expectedDueDate = DateTime.now().add(
    const Duration(days: 283),
  ); // Default cattle gestation
  String _notes = '';
  bool _isLoading = false;

  final List<String> _breedingMethods = [
    'natural',
    'artificial_insemination',
    'embryo_transfer',
  ];

  final Map<String, String> _methodLabels = {
    'natural': 'Natural',
    'artificial_insemination': 'Artificial Insemination',
    'embryo_transfer': 'Embryo Transfer',
  };

  final Map<String, int> _gestationPeriods = {
    'cattle': 283,
    'pig': 114,
    'sheep': 147,
    'goat': 150,
    'horse': 340,
    'chicken': 21,
    'duck': 28,
    'goose': 28,
  };

  @override
  void initState() {
    super.initState();

    if (widget.breedingRecord != null) {
      // Editing existing record
      final record = widget.breedingRecord!;
      _selectedAnimalId = record.animalId;
      _selectedMethod = record.method;
      _selectedMaleParentId = record.maleParentId;
      _serviceDate = record.serviceDate;
      _expectedDueDate = record.expectedDueDate;
      _notes = record.notes ?? '';
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.currentUser != null) {
        final animalProvider = Provider.of<AnimalProvider>(
          context,
          listen: false,
        );
        animalProvider.loadAnimals(authProvider.currentUser!.userId);
      }
    });
  }

  void _updateExpectedDueDate() {
    if (_selectedAnimalId != null) {
      final animalProvider = Provider.of<AnimalProvider>(
        context,
        listen: false,
      );
      final animal = animalProvider.animals
          .where((a) => a.animalId == _selectedAnimalId)
          .firstOrNull;

      if (animal != null) {
        final gestationDays =
            _gestationPeriods[animal.species.toLowerCase()] ?? 283;
        setState(() {
          _expectedDueDate = _serviceDate.add(Duration(days: gestationDays));
        });
      }
    }
  }

  Future<void> _selectDate(BuildContext context, bool isServiceDate) async {
    final date = await showDatePicker(
      context: context,
      initialDate: isServiceDate ? _serviceDate : _expectedDueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (date != null) {
      setState(() {
        if (isServiceDate) {
          _serviceDate = date;
          _updateExpectedDueDate();
        } else {
          _expectedDueDate = date;
        }
      });
    }
  }

  Future<void> _saveBreedingRecord() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAnimalId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an animal'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final breedingProvider = Provider.of<BreedingProvider>(
        context,
        listen: false,
      );

      if (widget.breedingRecord == null) {
        // Creating new record
        final newRecord = BreedingRecord(
          breedingId: '', // Will be set by Firestore
          animalId: _selectedAnimalId!,
          serviceDate: _serviceDate,
          expectedDueDate: _expectedDueDate,
          method: _selectedMethod,
          maleParentId: _selectedMaleParentId,
          maleParentName: null, // Will be resolved by service
          status: 'bred',
          numberOfOffspring: null,
          offspringIds: const [],
          notes: _notes.isNotEmpty ? _notes : null,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await breedingProvider.createBreedingRecord(newRecord);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Breeding record created successfully'),
            backgroundColor: AppTheme.successColor,
          ),
        );
      } else {
        // Updating existing record
        final updatedRecord = BreedingRecord(
          breedingId: widget.breedingRecord!.breedingId,
          animalId: widget.breedingRecord!.animalId,
          serviceDate: _serviceDate,
          expectedDueDate: _expectedDueDate,
          actualDeliveryDate: widget.breedingRecord!.actualDeliveryDate,
          method: _selectedMethod,
          maleParentId: _selectedMaleParentId,
          maleParentName: widget.breedingRecord!.maleParentName,
          status: widget.breedingRecord!.status,
          numberOfOffspring: widget.breedingRecord!.numberOfOffspring,
          offspringIds: widget.breedingRecord!.offspringIds,
          notes: _notes.isNotEmpty ? _notes : null,
          createdAt: widget.breedingRecord!.createdAt,
          updatedAt: DateTime.now(),
        );

        await breedingProvider.updateBreedingRecord(
          widget.breedingRecord!.breedingId,
          updatedRecord,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Breeding record updated successfully'),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving breeding record: ${e.toString()}'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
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
            Text(
              widget.breedingRecord == null
                  ? 'New Breeding Record'
                  : 'Edit Breeding Record',
            ),
          ],
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spacing16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Animal Selection
              const Text(
                'Select Animal',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppTheme.spacing12),

              Consumer<AnimalProvider>(
                builder: (context, animalProvider, child) {
                  if (animalProvider.isLoading) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(AppTheme.spacing20),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ),
                    );
                  }

                  final femaleAnimals = animalProvider.animals
                      .where(
                        (animal) => animal.gender.toLowerCase() == 'female',
                      )
                      .toList();

                  if (femaleAnimals.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppTheme.spacing20),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.info_outline,
                              size: 48,
                              color: AppTheme.textSecondaryColor,
                            ),
                            const SizedBox(height: AppTheme.spacing8),
                            const Text(
                              'No female animals found',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const Text(
                              'Add female animals to track breeding',
                              style: TextStyle(
                                color: AppTheme.textSecondaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return DropdownButtonFormField<String>(
                    value: _selectedAnimalId,
                    decoration: InputDecoration(
                      labelText: 'Female Animal',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.pets),
                    ),
                    items: femaleAnimals.map((animal) {
                      return DropdownMenuItem(
                        value: animal.animalId,
                        child: Text('${animal.name} (${animal.tagNumber})'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedAnimalId = value;
                        _updateExpectedDueDate();
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an animal';
                      }
                      return null;
                    },
                  );
                },
              ),

              const SizedBox(height: AppTheme.spacing24),

              // Breeding Method
              const Text(
                'Breeding Method',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppTheme.spacing12),

              DropdownButtonFormField<String>(
                value: _selectedMethod,
                decoration: InputDecoration(
                  labelText: 'Method',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.favorite),
                ),
                items: _breedingMethods.map((method) {
                  return DropdownMenuItem(
                    value: method,
                    child: Text(_methodLabels[method]!),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedMethod = value!;
                  });
                },
              ),

              const SizedBox(height: AppTheme.spacing24),

              // Male Parent Selection (Optional)
              const Text(
                'Male Parent (Optional)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppTheme.spacing12),

              Consumer<AnimalProvider>(
                builder: (context, animalProvider, child) {
                  final maleAnimals = animalProvider.animals
                      .where((animal) => animal.gender.toLowerCase() == 'male')
                      .toList();

                  return DropdownButtonFormField<String>(
                    value: _selectedMaleParentId,
                    decoration: InputDecoration(
                      labelText: 'Male Animal',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.male),
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Select male animal (optional)'),
                      ),
                      ...maleAnimals.map((animal) {
                        return DropdownMenuItem(
                          value: animal.animalId,
                          child: Text('${animal.name} (${animal.tagNumber})'),
                        );
                      }),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedMaleParentId = value;
                      });
                    },
                  );
                },
              ),

              const SizedBox(height: AppTheme.spacing24),

              // Service Date
              const Text(
                'Service Date',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppTheme.spacing12),

              GestureDetector(
                onTap: () => _selectDate(context, true),
                child: AbsorbPointer(
                  child: TextFormField(
                    controller: TextEditingController(
                      text:
                          '${_serviceDate.day}/${_serviceDate.month}/${_serviceDate.year}',
                    ),
                    decoration: InputDecoration(
                      labelText: 'Service Date',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.calendar_today),
                      suffixIcon: const Icon(Icons.arrow_drop_down),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppTheme.spacing24),

              // Expected Due Date
              const Text(
                'Expected Due Date',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppTheme.spacing12),

              GestureDetector(
                onTap: () => _selectDate(context, false),
                child: AbsorbPointer(
                  child: TextFormField(
                    controller: TextEditingController(
                      text:
                          '${_expectedDueDate.day}/${_expectedDueDate.month}/${_expectedDueDate.year}',
                    ),
                    decoration: InputDecoration(
                      labelText: 'Expected Due Date',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.pregnant_woman),
                      suffixIcon: const Icon(Icons.arrow_drop_down),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppTheme.spacing24),

              // Notes
              const Text(
                'Notes (Optional)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppTheme.spacing12),

              TextFormField(
                initialValue: _notes,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Additional notes about this breeding',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.notes),
                ),
                onChanged: (value) {
                  _notes = value;
                },
              ),

              const SizedBox(height: AppTheme.spacing48),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _isLoading ? null : () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: AppTheme.textSecondaryColor),
                ),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: AppTheme.textSecondaryColor),
                ),
              ),
            ),
            const SizedBox(width: AppTheme.spacing16),
            Expanded(
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveBreedingRecord,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(widget.breedingRecord == null ? 'Create' : 'Update'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
