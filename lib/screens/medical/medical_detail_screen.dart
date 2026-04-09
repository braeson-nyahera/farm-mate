import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/medical_provider.dart';
import '../../providers/animal_provider.dart';
import '../../models/medical_record.dart';
import '../../models/animal.dart';
import '../../utils/app_theme.dart';
import 'medical_record_form.dart';

class MedicalDetailScreen extends StatefulWidget {
  final String recordId;

  const MedicalDetailScreen({super.key, required this.recordId});

  @override
  State<MedicalDetailScreen> createState() => _MedicalDetailScreenState();
}

class _MedicalDetailScreenState extends State<MedicalDetailScreen> {
  MedicalRecord? _medicalRecord;
  Animal? _animal;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMedicalRecord();
  }

  Future<void> _loadMedicalRecord() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final medicalProvider = Provider.of<MedicalProvider>(
        context,
        listen: false,
      );
      final animalProvider = Provider.of<AnimalProvider>(
        context,
        listen: false,
      );

      final record = await medicalProvider.getMedicalRecordById(
        widget.recordId,
      );

      if (record != null) {
        final animal = animalProvider.animals.firstWhere(
          (a) => a.animalId == record.animalId,
          orElse: () => animalProvider.animals.isNotEmpty
              ? animalProvider.animals.first
              : Animal(
                  animalId: 'unknown',
                  userId: 'unknown',
                  name: 'Unknown Animal',
                  species: 'Unknown',
                  breed: 'Unknown',
                  gender: 'Unknown',
                  birthDate: DateTime.now(),
                  tagNumber: 'Unknown',
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                ),
        );

        setState(() {
          _medicalRecord = record;
          _animal = animal;
        });
      } else {
        setState(() {
          _error = 'Medical record not found';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error loading medical record: $e';
      });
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
            const Text('Medical Record Details'),
          ],
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          if (_medicalRecord != null) ...[
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _navigateToEditForm(),
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _showDeleteConfirmation(),
            ),
          ],
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMedicalRecord,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Error Loading Record',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              style: TextStyle(color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadMedicalRecord,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_medicalRecord == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.medical_services_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Medical Record Not Found',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadMedicalRecord,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderCard(),
            const SizedBox(height: 16),
            _buildAnimalInfoCard(),
            const SizedBox(height: 16),
            _buildTreatmentDetailsCard(),
            const SizedBox(height: 16),
            _buildMedicalInfoCard(),
            const SizedBox(height: 16),
            _buildDatesCard(),
            if (_medicalRecord!.notes != null &&
                _medicalRecord!.notes!.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildNotesCard(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              AppTheme.primaryColor,
              AppTheme.primaryColor.withOpacity(0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildTreatmentTypeIcon(_medicalRecord!.treatmentType),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _medicalRecord!.description,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _medicalRecord!.treatmentType.toUpperCase(),
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(_medicalRecord!.status),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimalInfoCard() {
    if (_animal == null) return const SizedBox.shrink();

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.pets, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Animal Information',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Name', _animal!.name, Icons.label),
            _buildInfoRow('Species', _animal!.species, Icons.category),
            _buildInfoRow('Breed', _animal!.breed, Icons.pets),
            _buildInfoRow('Gender', _animal!.gender, Icons.wc),
            _buildInfoRow(
              'Age',
              _calculateAge(_animal!.birthDate),
              Icons.calendar_today,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTreatmentDetailsCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.medical_services, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Treatment Details',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              'Medication',
              _medicalRecord!.medication,
              Icons.medication,
            ),
            _buildInfoRow(
              'Veterinarian',
              _medicalRecord!.vetName,
              Icons.person,
            ),
            if (_medicalRecord!.cost != null)
              _buildInfoRow(
                'Cost',
                '\$${_medicalRecord!.cost!.toStringAsFixed(2)}',
                Icons.attach_money,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicalInfoCard() {
    final hasDiagnosis =
        _medicalRecord!.diagnosis != null &&
        _medicalRecord!.diagnosis!.isNotEmpty;
    final hasPrescription =
        _medicalRecord!.prescription != null &&
        _medicalRecord!.prescription!.isNotEmpty;

    if (!hasDiagnosis && !hasPrescription) {
      return const SizedBox.shrink();
    }

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.medical_information, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Medical Information',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (hasDiagnosis)
              _buildInfoSection(
                'Diagnosis',
                _medicalRecord!.diagnosis!,
                Icons.health_and_safety,
              ),
            if (hasDiagnosis && hasPrescription) const SizedBox(height: 12),
            if (hasPrescription)
              _buildInfoSection(
                'Prescription',
                _medicalRecord!.prescription!,
                Icons.receipt_long,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDatesCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.schedule, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Dates',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              'Treatment Date',
              DateFormat('MMMM dd, yyyy').format(_medicalRecord!.treatmentDate),
              Icons.calendar_today,
            ),
            if (_medicalRecord!.nextAppointment != null)
              _buildInfoRow(
                'Next Appointment',
                DateFormat(
                  'MMMM dd, yyyy',
                ).format(_medicalRecord!.nextAppointment!),
                Icons.event,
              ),
            _buildInfoRow(
              'Record Created',
              DateFormat(
                'MMM dd, yyyy HH:mm',
              ).format(_medicalRecord!.createdAt),
              Icons.add_circle,
            ),
            if (_medicalRecord!.createdAt != _medicalRecord!.updatedAt)
              _buildInfoRow(
                'Last Updated',
                DateFormat(
                  'MMM dd, yyyy HH:mm',
                ).format(_medicalRecord!.updatedAt),
                Icons.update,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.note, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Notes',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Text(
                _medicalRecord!.notes!,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(value, style: const TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: Colors.grey[600]),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
                fontSize: 16,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Text(value, style: const TextStyle(fontSize: 15)),
        ),
      ],
    );
  }

  Widget _buildTreatmentTypeIcon(String treatmentType) {
    IconData iconData;

    switch (treatmentType.toLowerCase()) {
      case 'vaccination':
        iconData = Icons.vaccines;
        break;
      case 'treatment':
        iconData = Icons.medical_services;
        break;
      case 'checkup':
        iconData = Icons.health_and_safety;
        break;
      case 'surgery':
        iconData = Icons.local_hospital;
        break;
      default:
        iconData = Icons.medical_information;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(iconData, color: Colors.white, size: 28),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String label;

    switch (status.toLowerCase()) {
      case 'completed':
        color = Colors.green;
        label = 'Completed';
        break;
      case 'ongoing':
        color = Colors.orange;
        label = 'Ongoing';
        break;
      case 'scheduled':
        color = Colors.blue;
        label = 'Scheduled';
        break;
      default:
        color = Colors.grey;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  String _calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    final age = now.difference(birthDate);
    final years = (age.inDays / 365).floor();
    final months = ((age.inDays % 365) / 30).floor();

    if (years > 0) {
      return '$years year${years == 1 ? '' : 's'}${months > 0 ? ', $months month${months == 1 ? '' : 's'}' : ''}';
    } else if (months > 0) {
      return '$months month${months == 1 ? '' : 's'}';
    } else {
      return '${age.inDays} day${age.inDays == 1 ? '' : 's'}';
    }
  }

  void _navigateToEditForm() {
    if (_medicalRecord == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MedicalRecordForm(
          recordId: _medicalRecord!.medicalId,
          animalId: _medicalRecord!.animalId,
        ),
      ),
    ).then((_) => _loadMedicalRecord());
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Medical Record'),
        content: const Text(
          'Are you sure you want to delete this medical record? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteMedicalRecord();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteMedicalRecord() async {
    if (_medicalRecord == null) return;

    try {
      final medicalProvider = Provider.of<MedicalProvider>(
        context,
        listen: false,
      );
      final success = await medicalProvider.deleteMedicalRecord(
        _medicalRecord!.medicalId,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Medical record deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              medicalProvider.error ?? 'Failed to delete medical record',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error deleting medical record: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
