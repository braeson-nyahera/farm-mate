import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/medical_provider.dart';
import '../../providers/animal_provider.dart';
import '../../models/medical_record.dart';
import '../../models/animal.dart';
import '../../utils/app_theme.dart';

class MedicalRecordForm extends StatefulWidget {
  final String? animalId;
  final String? recordId;

  const MedicalRecordForm({super.key, this.animalId, this.recordId});

  @override
  State<MedicalRecordForm> createState() => _MedicalRecordFormState();
}

class _MedicalRecordFormState extends State<MedicalRecordForm> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _medicationController = TextEditingController();
  final _vetNameController = TextEditingController();
  final _costController = TextEditingController();
  final _diagnosisController = TextEditingController();
  final _prescriptionController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedAnimalId;
  String _selectedTreatmentType = 'treatment';
  String _selectedStatus = 'completed';
  DateTime _treatmentDate = DateTime.now();
  DateTime? _nextAppointment;
  bool _isLoading = false;
  bool _isEdit = false;
  MedicalRecord? _existingRecord;

  final List<String> _treatmentTypes = [
    'vaccination',
    'treatment',
    'checkup',
    'surgery',
  ];

  final List<String> _statusOptions = ['completed', 'ongoing', 'scheduled'];

  @override
  void initState() {
    super.initState();
    _selectedAnimalId = widget.animalId;
    _isEdit = widget.recordId != null;
    if (_isEdit) {
      _loadExistingRecord();
    }
  }

  Future<void> _loadExistingRecord() async {
    if (widget.recordId == null) return;

    setState(() => _isLoading = true);

    try {
      final medicalProvider = Provider.of<MedicalProvider>(
        context,
        listen: false,
      );
      final record = await medicalProvider.getMedicalRecordById(
        widget.recordId!,
      );

      if (record != null) {
        setState(() {
          _existingRecord = record;
          _selectedAnimalId = record.animalId;
          _selectedTreatmentType = record.treatmentType;
          _selectedStatus = record.status;
          _treatmentDate = record.treatmentDate;
          _nextAppointment = record.nextAppointment;

          _descriptionController.text = record.description;
          _medicationController.text = record.medication;
          _vetNameController.text = record.vetName;
          _costController.text = record.cost?.toString() ?? '';
          _diagnosisController.text = record.diagnosis ?? '';
          _prescriptionController.text = record.prescription ?? '';
          _notesController.text = record.notes ?? '';
        });
      }
    } catch (e) {
      _showErrorSnackBar('Error loading medical record: $e');
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.agriculture, size: 32, color: Colors.white),
            const SizedBox(width: AppTheme.spacing8),
            Text(_isEdit ? 'Edit Medical Record' : 'Add Medical Record'),
          ],
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
            )
          else
            TextButton(
              onPressed: _saveMedicalRecord,
              child: const Text(
                'Save',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: _isLoading && _existingRecord == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAnimalSelection(),
                    const SizedBox(height: 20),
                    _buildTreatmentTypeSelection(),
                    const SizedBox(height: 20),
                    _buildBasicInformation(),
                    const SizedBox(height: 20),
                    _buildDateFields(),
                    const SizedBox(height: 20),
                    _buildMedicalDetails(),
                    const SizedBox(height: 20),
                    _buildStatusAndCost(),
                    const SizedBox(height: 20),
                    _buildNotesSection(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildAnimalSelection() {
    return Consumer<AnimalProvider>(
      builder: (context, animalProvider, child) {
        if (animalProvider.animals.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Icon(Icons.pets, size: 48, color: Colors.grey),
                  const SizedBox(height: 8),
                  const Text(
                    'No animals found',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text('Please add animals first'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            ),
          );
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select Animal',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _selectedAnimalId,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Choose an animal',
                  ),
                  items: animalProvider.animals.map((Animal animal) {
                    return DropdownMenuItem<String>(
                      value: animal.animalId,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.pets, color: Colors.grey[600], size: 20),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              '${animal.name} (${animal.breed})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: widget.animalId == null
                      ? (value) {
                          setState(() {
                            _selectedAnimalId = value;
                          });
                        }
                      : null,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select an animal';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTreatmentTypeSelection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Treatment Type',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _treatmentTypes.map((type) {
                final isSelected = _selectedTreatmentType == type;
                return FilterChip(
                  label: Text(
                    type[0].toUpperCase() + type.substring(1),
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.primaryColor,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: AppTheme.primaryColor,
                  backgroundColor: Colors.white,
                  side: BorderSide(color: AppTheme.primaryColor),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedTreatmentType = type;
                      });
                    }
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInformation() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Basic Information',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Enter treatment description',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 2,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a description';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _medicationController,
              decoration: const InputDecoration(
                labelText: 'Medication',
                hintText: 'Enter medication given',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.medication),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter medication information';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _vetNameController,
              decoration: const InputDecoration(
                labelText: 'Veterinarian Name',
                hintText: 'Enter veterinarian name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter veterinarian name';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateFields() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dates',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Treatment Date'),
              subtitle: Text(DateFormat('MMM dd, yyyy').format(_treatmentDate)),
              trailing: const Icon(Icons.edit),
              onTap: () => _selectTreatmentDate(),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: const Text('Next Appointment (Optional)'),
              subtitle: Text(
                _nextAppointment != null
                    ? DateFormat('MMM dd, yyyy').format(_nextAppointment!)
                    : 'Not scheduled',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_nextAppointment != null)
                    IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() {
                          _nextAppointment = null;
                        });
                      },
                    ),
                  const Icon(Icons.edit),
                ],
              ),
              onTap: () => _selectNextAppointment(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicalDetails() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Medical Details',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _diagnosisController,
              decoration: const InputDecoration(
                labelText: 'Diagnosis (Optional)',
                hintText: 'Enter diagnosis if applicable',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.medical_information),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _prescriptionController,
              decoration: const InputDecoration(
                labelText: 'Prescription (Optional)',
                hintText: 'Enter prescription details',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.receipt_long),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusAndCost() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Status & Cost',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.flag),
              ),
              items: _statusOptions.map((status) {
                return DropdownMenuItem<String>(
                  value: status,
                  child: Text(status[0].toUpperCase() + status.substring(1)),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedStatus = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _costController,
              decoration: const InputDecoration(
                labelText: 'Cost (Optional)',
                hintText: 'Enter treatment cost',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.attach_money),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  final cost = double.tryParse(value);
                  if (cost == null || cost < 0) {
                    return 'Please enter a valid cost';
                  }
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Additional Notes',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (Optional)',
                hintText: 'Enter any additional notes or observations',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.note),
                alignLabelWithHint: true,
              ),
              maxLines: 4,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectTreatmentDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _treatmentDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (date != null) {
      setState(() {
        _treatmentDate = date;
      });
    }
  }

  Future<void> _selectNextAppointment() async {
    final date = await showDatePicker(
      context: context,
      initialDate:
          _nextAppointment ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      setState(() {
        _nextAppointment = date;
      });
    }
  }

  Future<void> _saveMedicalRecord() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedAnimalId == null) {
      _showErrorSnackBar('Please select an animal');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final medicalProvider = Provider.of<MedicalProvider>(
        context,
        listen: false,
      );

      final record = MedicalRecord(
        medicalId: _isEdit ? _existingRecord!.medicalId : '',
        animalId: _selectedAnimalId!,
        treatmentDate: _treatmentDate,
        description: _descriptionController.text.trim(),
        medication: _medicationController.text.trim(),
        vetName: _vetNameController.text.trim(),
        treatmentType: _selectedTreatmentType,
        cost: _costController.text.isNotEmpty
            ? double.tryParse(_costController.text)
            : null,
        diagnosis: _diagnosisController.text.isNotEmpty
            ? _diagnosisController.text.trim()
            : null,
        prescription: _prescriptionController.text.isNotEmpty
            ? _prescriptionController.text.trim()
            : null,
        nextAppointment: _nextAppointment,
        status: _selectedStatus,
        notes: _notesController.text.isNotEmpty
            ? _notesController.text.trim()
            : null,
        createdAt: _isEdit ? _existingRecord!.createdAt : DateTime.now(),
        updatedAt: DateTime.now(),
      );

      bool success;
      if (_isEdit) {
        success = await medicalProvider.updateMedicalRecord(
          widget.recordId!,
          record,
        );
      } else {
        success = await medicalProvider.createMedicalRecord(record);
      }

      if (success) {
        _showSuccessSnackBar(
          _isEdit
              ? 'Medical record updated successfully'
              : 'Medical record saved successfully',
        );
        Navigator.pop(context);
      } else {
        _showErrorSnackBar(
          medicalProvider.error ?? 'Failed to save medical record',
        );
      }
    } catch (e) {
      _showErrorSnackBar('Error saving medical record: $e');
    }

    setState(() => _isLoading = false);
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _medicationController.dispose();
    _vetNameController.dispose();
    _costController.dispose();
    _diagnosisController.dispose();
    _prescriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
