import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/medical_provider.dart';
import '../../providers/animal_provider.dart';
import '../../models/medical_record.dart';
import '../../utils/app_theme.dart';
import 'medical_record_form.dart';
import 'medical_detail_screen.dart';

class MedicalListScreen extends StatefulWidget {
  final String? animalId;

  const MedicalListScreen({super.key, this.animalId});

  @override
  State<MedicalListScreen> createState() => _MedicalListScreenState();
}

class _MedicalListScreenState extends State<MedicalListScreen> {
  String _selectedFilter = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMedicalRecords();
  }

  void _loadMedicalRecords() {
    final medicalProvider = Provider.of<MedicalProvider>(
      context,
      listen: false,
    );
    if (widget.animalId != null) {
      medicalProvider.loadMedicalRecordsByAnimal(widget.animalId!);
    } else {
      medicalProvider.loadMedicalRecords();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.agriculture, size: 32, color: Colors.white),
            const SizedBox(width: AppTheme.spacing8),
            Text(
              widget.animalId != null
                  ? 'Medical Records'
                  : 'All Medical Records',
            ),
          ],
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _navigateToAddRecord(),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMedicalRecords,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchAndFilter(),
          Expanded(child: _buildMedicalRecordsList()),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[50],
      child: Column(
        children: [
          // Search Bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search medical records...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
          const SizedBox(height: 16),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('All'),
                _buildFilterChip('vaccination'),
                _buildFilterChip('treatment'),
                _buildFilterChip('checkup'),
                _buildFilterChip('surgery'),
                _buildFilterChip('completed'),
                _buildFilterChip('ongoing'),
                _buildFilterChip('scheduled'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String filter) {
    final isSelected = _selectedFilter == filter;
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(
          filter == 'All' ? filter : _formatFilterLabel(filter),
          style: TextStyle(
            color: isSelected ? Colors.white : AppTheme.primaryColor,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        selected: isSelected,
        selectedColor: AppTheme.primaryColor,
        backgroundColor: Colors.white,
        side: BorderSide(color: AppTheme.primaryColor),
        onSelected: (selected) {
          setState(() {
            _selectedFilter = filter;
          });
        },
      ),
    );
  }

  String _formatFilterLabel(String filter) {
    return filter[0].toUpperCase() + filter.substring(1);
  }

  Widget _buildMedicalRecordsList() {
    return Consumer<MedicalProvider>(
      builder: (context, medicalProvider, child) {
        if (medicalProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (medicalProvider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'Error loading medical records',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  medicalProvider.error!,
                  style: TextStyle(color: Colors.grey[500]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _loadMedicalRecords,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final records = _getFilteredRecords(medicalProvider.medicalRecords);

        if (records.isEmpty) {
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
                  _searchQuery.isNotEmpty || _selectedFilter != 'All'
                      ? 'No records match your criteria'
                      : 'No medical records yet',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  _searchQuery.isNotEmpty || _selectedFilter != 'All'
                      ? 'Try adjusting your search or filters'
                      : 'Add a medical record to get started',
                  style: TextStyle(color: Colors.grey[500]),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => _navigateToAddRecord(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Medical Record'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => _loadMedicalRecords(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: records.length,
            itemBuilder: (context, index) {
              final record = records[index];
              return _buildMedicalRecordCard(record);
            },
          ),
        );
      },
    );
  }

  List<MedicalRecord> _getFilteredRecords(List<MedicalRecord> records) {
    var filteredRecords = records;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filteredRecords = Provider.of<MedicalProvider>(
        context,
        listen: false,
      ).searchRecords(_searchQuery);
    }

    // Apply category filter
    if (_selectedFilter != 'All') {
      if ([
        'vaccination',
        'treatment',
        'checkup',
        'surgery',
      ].contains(_selectedFilter)) {
        filteredRecords = filteredRecords
            .where((record) => record.treatmentType == _selectedFilter)
            .toList();
      } else if ([
        'completed',
        'ongoing',
        'scheduled',
      ].contains(_selectedFilter)) {
        filteredRecords = filteredRecords
            .where((record) => record.status == _selectedFilter)
            .toList();
      }
    }

    return filteredRecords;
  }

  Widget _buildMedicalRecordCard(MedicalRecord record) {
    return Consumer<AnimalProvider>(
      builder: (context, animalProvider, child) {
        final animal = animalProvider.animals.firstWhere(
          (a) => a.animalId == record.animalId,
          orElse: () => animalProvider.animals.first,
        );

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _navigateToDetailScreen(record),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _buildTreatmentTypeIcon(record.treatmentType),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              record.description,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.pets,
                                  size: 16,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    animal.name,
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      _buildStatusBadge(record.status),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 6),
                      Text(
                        DateFormat('MMM dd, yyyy').format(record.treatmentDate),
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                      const Spacer(),
                      Icon(Icons.person, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 6),
                      Text(
                        record.vetName,
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                    ],
                  ),

                  if (record.medication.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.medication,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            record.medication,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],

                  if (record.cost != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.attach_money,
                          size: 16,
                          color: Colors.green[700],
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '\$${record.cost!.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: Colors.green[700],
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTreatmentTypeIcon(String treatmentType) {
    IconData iconData;
    Color color;

    switch (treatmentType.toLowerCase()) {
      case 'vaccination':
        iconData = Icons.vaccines;
        color = Colors.blue;
        break;
      case 'treatment':
        iconData = Icons.medical_services;
        color = Colors.green;
        break;
      case 'checkup':
        iconData = Icons.health_and_safety;
        color = Colors.orange;
        break;
      case 'surgery':
        iconData = Icons.local_hospital;
        color = Colors.red;
        break;
      default:
        iconData = Icons.medical_information;
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(iconData, color: color, size: 24),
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  void _navigateToAddRecord() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MedicalRecordForm(animalId: widget.animalId),
      ),
    ).then((_) => _loadMedicalRecords());
  }

  void _navigateToDetailScreen(MedicalRecord record) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MedicalDetailScreen(recordId: record.medicalId),
      ),
    ).then((_) => _loadMedicalRecords());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
