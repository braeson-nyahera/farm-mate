import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/app_theme.dart';
import '../../providers/breeding_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/models.dart';
import '../../widgets/common/farm_ui_components.dart';
import 'breeding_record_screen.dart';
import 'breeding_detail_screen.dart';

class BreedingListScreen extends StatefulWidget {
  const BreedingListScreen({super.key});

  @override
  State<BreedingListScreen> createState() => _BreedingListScreenState();
}

class _BreedingListScreenState extends State<BreedingListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedStatus = 'All';

  final List<String> _statusOptions = [
    'All',
    'Bred',
    'Confirmed Pregnant',
    'Delivered',
    'Failed',
  ];

  final Map<String, String> _statusMapping = {
    'All': 'all',
    'Bred': 'bred',
    'Confirmed Pregnant': 'confirmed_pregnant',
    'Delivered': 'delivered',
    'Failed': 'failed',
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.currentUser != null) {
        final breedingProvider = Provider.of<BreedingProvider>(
          context,
          listen: false,
        );
        breedingProvider.loadBreedingRecords(authProvider.currentUser!.userId);
        breedingProvider.loadBreedingStatistics(
          authProvider.currentUser!.userId,
        );
        breedingProvider.loadAnimalsDueSoon(authProvider.currentUser!.userId);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<BreedingRecord> _filterRecords(List<BreedingRecord> records) {
    if (_selectedStatus == 'All') return records;
    final status = _statusMapping[_selectedStatus]!;
    return records.where((record) => record.status == status).toList();
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'bred':
        return AppTheme.warningColor;
      case 'confirmed_pregnant':
        return AppTheme.infoColor;
      case 'delivered':
        return AppTheme.successColor;
      case 'failed':
        return AppTheme.errorColor;
      default:
        return AppTheme.textSecondaryColor;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'bred':
        return Icons.favorite_outline;
      case 'confirmed_pregnant':
        return Icons.pregnant_woman;
      case 'delivered':
        return Icons.child_care;
      case 'failed':
        return Icons.close;
      default:
        return Icons.help_outline;
    }
  }

  String _formatStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'bred':
        return 'Bred';
      case 'confirmed_pregnant':
        return 'Pregnant';
      case 'delivered':
        return 'Delivered';
      case 'failed':
        return 'Failed';
      default:
        return status;
    }
  }

  Widget _buildStatCard(
    String title,
    String value,
    Color color,
    IconData icon,
  ) {
    return StatCard(
      title: title,
      value: value,
      icon: icon,
      gradient: LinearGradient(
        colors: [color.withOpacity(0.8), color],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
  }

  Widget _buildOverviewTab() {
    return Consumer<BreedingProvider>(
      builder: (context, breedingProvider, child) {
        final stats = breedingProvider.statistics;
        final dueSoon = breedingProvider.animalsDueSoon;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spacing16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Statistics Grid
              const Text(
                'Breeding Statistics',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppTheme.spacing12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 1.0,
                crossAxisSpacing: AppTheme.spacing12,
                mainAxisSpacing: AppTheme.spacing12,
                children: [
                  _buildStatCard(
                    'Total Breedings',
                    '${stats['totalBreedings'] ?? 0}',
                    AppTheme.primaryColor,
                    Icons.favorite,
                  ),
                  _buildStatCard(
                    'Active Pregnancies',
                    '${stats['activePregnancies'] ?? 0}',
                    AppTheme.infoColor,
                    Icons.pregnant_woman,
                  ),
                  _buildStatCard(
                    'Success Rate',
                    '${(stats['successRate'] ?? 0.0).toStringAsFixed(1)}%',
                    AppTheme.successColor,
                    Icons.trending_up,
                  ),
                  _buildStatCard(
                    'Total Offspring',
                    '${stats['totalOffspring'] ?? 0}',
                    AppTheme.secondaryColor,
                    Icons.child_care,
                  ),
                ],
              ),

              const SizedBox(height: AppTheme.spacing24),

              // Animals Due Soon
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Due Soon',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  if (dueSoon.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        _tabController.animateTo(1);
                      },
                      child: const Text('View All'),
                    ),
                ],
              ),

              const SizedBox(height: AppTheme.spacing12),

              if (dueSoon.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacing20),
                    child: Column(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 48,
                          color: AppTheme.successColor,
                        ),
                        const SizedBox(height: AppTheme.spacing8),
                        const Text(
                          'No animals due soon',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Text(
                          'All your animals are well on schedule',
                          style: TextStyle(color: AppTheme.textSecondaryColor),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...dueSoon.take(3).map((item) {
                  final animal = item['animal'] as Animal;
                  final record = item['breedingRecord'] as BreedingRecord;
                  final daysRemaining = item['daysRemaining'] as int;

                  return Card(
                    margin: const EdgeInsets.only(bottom: AppTheme.spacing8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: daysRemaining <= 3
                            ? AppTheme.errorColor
                            : AppTheme.warningColor,
                        child: Text(
                          '$daysRemaining',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(animal.name),
                      subtitle: Text(
                        'Expected: ${record.expectedDueDate.day}/${record.expectedDueDate.month}/${record.expectedDueDate.year}',
                      ),
                      trailing: Text(
                        '$daysRemaining days',
                        style: TextStyle(
                          color: daysRemaining <= 3
                              ? AppTheme.errorColor
                              : AppTheme.textSecondaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                BreedingDetailScreen(record: record),
                          ),
                        );
                      },
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecordsTab() {
    return Consumer<BreedingProvider>(
      builder: (context, breedingProvider, child) {
        if (breedingProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.primaryColor),
          );
        }

        if (breedingProvider.errorMessage != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: AppTheme.errorColor,
                ),
                const SizedBox(height: AppTheme.spacing16),
                Text(
                  'Error loading breeding records',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppTheme.spacing8),
                Text(
                  breedingProvider.errorMessage!,
                  style: const TextStyle(color: AppTheme.textSecondaryColor),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppTheme.spacing16),
                ElevatedButton(
                  onPressed: () {
                    final authProvider = Provider.of<AuthProvider>(
                      context,
                      listen: false,
                    );
                    if (authProvider.currentUser != null) {
                      breedingProvider.loadBreedingRecords(
                        authProvider.currentUser!.userId,
                      );
                    }
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final filteredRecords = _filterRecords(
          breedingProvider.breedingRecords,
        );

        return Column(
          children: [
            // Filter Dropdown
            Container(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: DropdownButtonFormField<String>(
                value: _selectedStatus,
                decoration: InputDecoration(
                  labelText: 'Filter by Status',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: _statusOptions.map((status) {
                  return DropdownMenuItem(value: status, child: Text(status));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedStatus = value!;
                  });
                },
              ),
            ),

            // Records List
            Expanded(
              child: filteredRecords.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.favorite_outline,
                            size: 64,
                            color: AppTheme.textSecondaryColor,
                          ),
                          const SizedBox(height: AppTheme.spacing16),
                          Text(
                            'No breeding records found',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: AppTheme.spacing8),
                          const Text(
                            'Start tracking your animal breeding',
                            style: TextStyle(
                              color: AppTheme.textSecondaryColor,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(AppTheme.spacing16),
                      itemCount: filteredRecords.length,
                      itemBuilder: (context, index) {
                        final record = filteredRecords[index];

                        return Card(
                          margin: const EdgeInsets.only(
                            bottom: AppTheme.spacing12,
                          ),
                          elevation: 2,
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(
                              AppTheme.spacing16,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: _getStatusColor(record.status),
                              child: Icon(
                                _getStatusIcon(record.status),
                                color: Colors.white,
                              ),
                            ),
                            title: Text(
                              'Service Date: ${record.serviceDate.day}/${record.serviceDate.month}/${record.serviceDate.year}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text('Method: ${record.method.toUpperCase()}'),
                                if (record.maleParentName != null)
                                  Text('Male: ${record.maleParentName}'),
                                if (record.status == 'confirmed_pregnant')
                                  Text(
                                    'Due: ${record.expectedDueDate.day}/${record.expectedDueDate.month}/${record.expectedDueDate.year} (${record.gestationDaysRemaining} days)',
                                    style: TextStyle(
                                      color: record.isOverdue
                                          ? AppTheme.errorColor
                                          : AppTheme.textSecondaryColor,
                                      fontWeight: record.isOverdue
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                    ),
                                  ),
                                if (record.status == 'delivered' &&
                                    record.numberOfOffspring != null)
                                  Text(
                                    'Offspring: ${record.numberOfOffspring}',
                                  ),
                              ],
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(record.status),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    _formatStatusText(record.status),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                  color: AppTheme.textSecondaryColor,
                                ),
                              ],
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      BreedingDetailScreen(record: record),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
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
            const Text('Breeding Tracker'),
          ],
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Records'),
            Tab(text: 'Pregnant'),
            Tab(text: 'Due Soon'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(),
          _buildRecordsTab(),
          _buildPregnantTab(),
          _buildDueSoonTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const BreedingRecordScreen(),
            ),
          );
        },
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildPregnantTab() {
    return Consumer<BreedingProvider>(
      builder: (context, breedingProvider, child) {
        final pregnantAnimals = breedingProvider.activePregnancies;

        if (pregnantAnimals.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.pregnant_woman,
                  size: 64,
                  color: AppTheme.textSecondaryColor,
                ),
                SizedBox(height: AppTheme.spacing16),
                Text(
                  'No pregnant animals',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: AppTheme.spacing8),
                Text(
                  'Confirmed pregnancies will appear here',
                  style: TextStyle(color: AppTheme.textSecondaryColor),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppTheme.spacing16),
          itemCount: pregnantAnimals.length,
          itemBuilder: (context, index) {
            final record = pregnantAnimals[index];

            return Card(
              margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppTheme.infoColor,
                          child: const Icon(
                            Icons.pregnant_woman,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacing12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Animal ID: ${record.animalId}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                'Due: ${record.expectedDueDate.day}/${record.expectedDueDate.month}/${record.expectedDueDate.year}',
                                style: const TextStyle(
                                  color: AppTheme.textSecondaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${record.gestationDaysRemaining} days',
                          style: TextStyle(
                            color: record.isOverdue
                                ? AppTheme.errorColor
                                : AppTheme.primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spacing12),
                    LinearProgressIndicator(
                      value: record.gestationProgress / 100,
                      backgroundColor: AppTheme.dividerColor,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        record.isOverdue
                            ? AppTheme.errorColor
                            : AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacing8),
                    Text(
                      'Progress: ${record.gestationProgress}%',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDueSoonTab() {
    return Consumer<BreedingProvider>(
      builder: (context, breedingProvider, child) {
        final dueSoon = breedingProvider.animalsDueSoon;

        if (dueSoon.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.schedule,
                  size: 64,
                  color: AppTheme.textSecondaryColor,
                ),
                SizedBox(height: AppTheme.spacing16),
                Text(
                  'No animals due soon',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: AppTheme.spacing8),
                Text(
                  'Animals due within 7 days will appear here',
                  style: TextStyle(color: AppTheme.textSecondaryColor),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppTheme.spacing16),
          itemCount: dueSoon.length,
          itemBuilder: (context, index) {
            final item = dueSoon[index];
            final animal = item['animal'] as Animal;
            final record = item['breedingRecord'] as BreedingRecord;
            final daysRemaining = item['daysRemaining'] as int;

            return Card(
              margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
              elevation: 2,
              child: ListTile(
                contentPadding: const EdgeInsets.all(AppTheme.spacing16),
                leading: CircleAvatar(
                  backgroundColor: daysRemaining <= 3
                      ? AppTheme.errorColor
                      : AppTheme.warningColor,
                  child: Text(
                    '$daysRemaining',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(
                  animal.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text('${animal.species} • ${animal.breed}'),
                    Text('Tag: ${animal.tagNumber}'),
                    Text(
                      'Expected: ${record.expectedDueDate.day}/${record.expectedDueDate.month}/${record.expectedDueDate.year}',
                    ),
                  ],
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      daysRemaining <= 3 ? Icons.warning : Icons.schedule,
                      color: daysRemaining <= 3
                          ? AppTheme.errorColor
                          : AppTheme.warningColor,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$daysRemaining days',
                      style: TextStyle(
                        color: daysRemaining <= 3
                            ? AppTheme.errorColor
                            : AppTheme.textSecondaryColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          BreedingDetailScreen(record: record),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
