import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/task.dart';
import '../../providers/auth_provider.dart';
import '../../providers/animal_provider.dart';
import '../../providers/breeding_provider.dart';
import '../../providers/task_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common/farm_ui_components.dart';
import '../../widgets/notification_badge.dart';
import '../animals/animal_list_screen.dart';
import '../breeding/breeding_list_screen.dart';
import '../medical/medical_list_screen.dart';
import '../tasks/task_list_screen.dart';
import '../notifications/notification_list_screen.dart';

class MainDashboard extends StatefulWidget {
  const MainDashboard({super.key});

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardHomeScreen(),
    const AnimalListScreen(),
    const BreedingListScreen(),
    const MedicalListScreen(),
    const TaskListScreen(),
    const ReportsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: AppTheme.textSecondaryColor,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.pets), label: 'Animals'),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Breeding',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.medical_services),
            label: 'Medical',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.task_alt), label: 'Tasks'),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Reports',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

// Dashboard Home Screen with Statistics and Quick Actions
class DashboardHomeScreen extends StatefulWidget {
  const DashboardHomeScreen({super.key});

  @override
  State<DashboardHomeScreen> createState() => _DashboardHomeScreenState();
}

class _DashboardHomeScreenState extends State<DashboardHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.currentUser != null) {
      Provider.of<AnimalProvider>(
        context,
        listen: false,
      ).loadAnimals(authProvider.currentUser!.userId);
      Provider.of<BreedingProvider>(
        context,
        listen: false,
      ).loadBreedingRecords(authProvider.currentUser!.userId);
      Provider.of<TaskProvider>(
        context,
        listen: false,
      ).loadPendingTasks(authProvider.currentUser!.userId);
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
            Text('Dashboard'),
          ],
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          NotificationBellIcon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const NotificationListScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: AppTheme.spacing8),
        ],
      ),
      body: Consumer4<AuthProvider, AnimalProvider, BreedingProvider, TaskProvider>(
        builder: (context, authProvider, animalProvider, breedingProvider, taskProvider, child) {
          if (authProvider.currentUser == null) {
            return const Center(child: Text('Please login to view dashboard'));
          }

          return RefreshIndicator(
            onRefresh: () async {
              _loadData();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppTheme.spacing16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome Section with New Theme
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spacing20),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(
                        AppTheme.radiusMedium,
                      ),
                      boxShadow: AppTheme.shadowMedium,
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppTheme.spacing12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusSmall,
                            ),
                          ),
                          child: const Icon(
                            Icons.agriculture,
                            size: AppTheme.iconSizeLarge,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacing16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome back, ${authProvider.currentUser!.name}!',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: AppTheme.spacing4),
                              Text(
                                'Here\'s what\'s happening with your farm today',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: Colors.white.withOpacity(0.9),
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppTheme.spacing24),

                  // Statistics Grid with Modern Components
                  SectionHeader(
                    title: 'Farm Overview',
                    subtitle: 'Your farm statistics at a glance',
                  ),
                  const SizedBox(height: AppTheme.spacing12),

                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: AppTheme.spacing12,
                    mainAxisSpacing: AppTheme.spacing12,
                    childAspectRatio: 1.1,
                    children: [
                      StatCard(
                        title: 'Total Animals',
                        value: '${animalProvider.animals.length}',
                        icon: Icons.pets,
                        gradient: AppTheme.primaryGradient,
                        onTap: () {
                          final mainDashboard = context
                              .findAncestorStateOfType<_MainDashboardState>();
                          if (mainDashboard != null) {
                            mainDashboard.setState(() {
                              mainDashboard._currentIndex = 1;
                            });
                          }
                        },
                      ),
                      StatCard(
                        title: 'Active Animals',
                        value:
                            '${animalProvider.animals.where((a) => a.status.toLowerCase() == 'active').length}',
                        icon: Icons.favorite,
                        gradient: AppTheme.successGradient,
                      ),
                      StatCard(
                        title: 'Breeding Records',
                        value: '${breedingProvider.breedingRecords.length}',
                        icon: Icons.favorite_border,
                        gradient: AppTheme.secondaryGradient,
                        onTap: () {
                          final mainDashboard = context
                              .findAncestorStateOfType<_MainDashboardState>();
                          if (mainDashboard != null) {
                            mainDashboard.setState(() {
                              mainDashboard._currentIndex = 2;
                            });
                          }
                        },
                      ),
                      StatCard(
                        title: 'Pending Tasks',
                        value: '${taskProvider.pendingTasks.length}',
                        icon: Icons.task_alt,
                        gradient: AppTheme.accentGradient,
                        onTap: () {
                          final mainDashboard = context
                              .findAncestorStateOfType<_MainDashboardState>();
                          if (mainDashboard != null) {
                            mainDashboard.setState(() {
                              mainDashboard._currentIndex = 4;
                            });
                          }
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: AppTheme.spacing24),

                  // Quick Actions with Modern Components
                  SectionHeader(
                    title: 'Quick Actions',
                    subtitle: 'Common farm management tasks',
                  ),
                  const SizedBox(height: AppTheme.spacing12),

                  InfoCard(
                    title: 'Register New Animal',
                    subtitle: 'Add a new animal to your farm',
                    leadingIcon: Icons.add_circle,
                    iconColor: AppTheme.primaryColor,
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.pushNamed(context, '/animal-registration');
                    },
                  ),

                  const SizedBox(height: AppTheme.spacing8),

                  InfoCard(
                    title: 'Record Breeding Event',
                    subtitle: 'Log a new breeding activity',
                    leadingIcon: Icons.favorite_border,
                    iconColor: AppTheme.secondaryColor,
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.pushNamed(context, '/breeding-record');
                    },
                  ),

                  const SizedBox(height: AppTheme.spacing8),

                  InfoCard(
                    title: 'Add Medical Record',
                    subtitle: 'Log medical treatment or vaccination',
                    leadingIcon: Icons.medical_services,
                    iconColor: AppTheme.infoColor,
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      final mainDashboard = context
                          .findAncestorStateOfType<_MainDashboardState>();
                      if (mainDashboard != null) {
                        mainDashboard.setState(() {
                          mainDashboard._currentIndex = 3; // Medical tab
                        });
                      }
                    },
                  ),

                  const SizedBox(height: AppTheme.spacing8),

                  InfoCard(
                    title: 'Create New Task',
                    subtitle: 'Schedule farm tasks and reminders',
                    leadingIcon: Icons.task_alt,
                    iconColor: AppTheme.accentColor,
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      final mainDashboard = context
                          .findAncestorStateOfType<_MainDashboardState>();
                      if (mainDashboard != null) {
                        mainDashboard.setState(() {
                          mainDashboard._currentIndex = 4; // Tasks tab
                        });
                      }
                    },
                  ),

                  const SizedBox(height: AppTheme.spacing24),

                  // Recent Activity with Modern Header
                  SectionHeader(
                    title: 'Recent Activity',
                    subtitle: 'Latest updates from your farm',
                  ),
                  const SizedBox(height: AppTheme.spacing12),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacing16),
                      child: Column(
                        children: [
                          if (animalProvider.animals.isEmpty &&
                              breedingProvider.breedingRecords.isEmpty)
                            Column(
                              children: [
                                Icon(
                                  Icons.history,
                                  size: 48,
                                  color: AppTheme.textSecondaryColor,
                                ),
                                const SizedBox(height: AppTheme.spacing8),
                                Text(
                                  'No recent activity',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: AppTheme.textSecondaryColor,
                                      ),
                                ),
                                Text(
                                  'Start by adding your first animal!',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondaryColor,
                                  ),
                                ),
                              ],
                            )
                          else
                            Column(
                              children: [
                                if (animalProvider.animals.isNotEmpty)
                                  ListTile(
                                    leading: const CircleAvatar(
                                      backgroundColor:
                                          AppTheme.primaryLightColor,
                                      child: Icon(
                                        Icons.pets,
                                        color: Colors.white,
                                      ),
                                    ),
                                    title: Text(
                                      'Animal "${animalProvider.animals.first.name}" registered',
                                    ),
                                    subtitle: const Text(
                                      'Latest animal addition',
                                    ),
                                    trailing: const Icon(
                                      Icons.arrow_forward_ios,
                                      size: 16,
                                    ),
                                    onTap: () {
                                      final mainDashboard = context
                                          .findAncestorStateOfType<
                                            _MainDashboardState
                                          >();
                                      if (mainDashboard != null) {
                                        mainDashboard.setState(() {
                                          mainDashboard._currentIndex = 1;
                                        });
                                      }
                                    },
                                  ),
                                if (breedingProvider.breedingRecords.isNotEmpty)
                                  ListTile(
                                    leading: const CircleAvatar(
                                      backgroundColor: AppTheme.secondaryColor,
                                      child: Icon(
                                        Icons.favorite,
                                        color: Colors.white,
                                      ),
                                    ),
                                    title: const Text('Latest breeding record'),
                                    subtitle: Text(
                                      'Recorded on ${breedingProvider.breedingRecords.first.serviceDate.toString().split(' ')[0]}',
                                    ),
                                    trailing: const Icon(
                                      Icons.arrow_forward_ios,
                                      size: 16,
                                    ),
                                    onTap: () {
                                      final mainDashboard = context
                                          .findAncestorStateOfType<
                                            _MainDashboardState
                                          >();
                                      if (mainDashboard != null) {
                                        mainDashboard.setState(() {
                                          mainDashboard._currentIndex = 2;
                                        });
                                      }
                                    },
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppTheme.spacing20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class AnimalsScreen extends StatelessWidget {
  const AnimalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.agriculture, size: 32, color: Colors.white),
            const SizedBox(width: AppTheme.spacing8),
            const Text('Animals'),
          ],
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: const Center(child: Text('Animals Screen - Coming Soon!')),
    );
  }
}

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.agriculture, size: 32, color: Colors.white),
            const SizedBox(width: AppTheme.spacing8),
            const Text('Tasks'),
          ],
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: const Center(child: Text('Tasks Screen - Coming Soon!')),
    );
  }
}

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.agriculture, size: 32, color: Colors.white),
            const SizedBox(width: AppTheme.spacing8),
            const Text('Farm Reports & Analytics'),
          ],
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Export feature coming soon!'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            tooltip: 'Export Reports',
          ),
        ],
      ),
      body: Consumer4<AuthProvider, AnimalProvider, BreedingProvider, TaskProvider>(
        builder:
            (
              context,
              authProvider,
              animalProvider,
              breedingProvider,
              taskProvider,
              child,
            ) {
              if (authProvider.currentUser == null) {
                return const Center(
                  child: Text('Please login to view reports'),
                );
              }

              // Calculate statistics
              final totalAnimals = animalProvider.animals.length;
              final activeAnimals = animalProvider.animals
                  .where((a) => a.status.toLowerCase() == 'active')
                  .length;
              final totalBreeding = breedingProvider.breedingRecords.length;
              final successfulBreeding = breedingProvider.breedingRecords
                  .where((b) => b.status.toLowerCase() == 'successful')
                  .length;
              final pendingTasks = taskProvider.pendingTasks.length;
              final completedTasks = taskProvider.tasks
                  .where((t) => t.status == TaskStatus.completed)
                  .length;
              final totalTasks = taskProvider.tasks.length;

              final breedingSuccessRate = totalBreeding > 0
                  ? (successfulBreeding / totalBreeding * 100).toStringAsFixed(
                      1,
                    )
                  : '0.0';
              final taskCompletionRate = totalTasks > 0
                  ? (completedTasks / totalTasks * 100).toStringAsFixed(1)
                  : '0.0';

              return RefreshIndicator(
                onRefresh: () async {
                  final userId = authProvider.currentUser!.userId;
                  await Future.wait([
                    animalProvider.loadAnimals(userId),
                    breedingProvider.loadBreedingRecords(userId),
                    taskProvider.loadPendingTasks(userId),
                  ]);
                },
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppTheme.spacing16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Section
                      Container(
                        padding: const EdgeInsets.all(AppTheme.spacing20),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusMedium,
                          ),
                          boxShadow: AppTheme.shadowMedium,
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(AppTheme.spacing12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(
                                  AppTheme.radiusSmall,
                                ),
                              ),
                              child: const Icon(
                                Icons.analytics,
                                size: AppTheme.iconSizeLarge,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: AppTheme.spacing16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Farm Analytics',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: AppTheme.spacing4),
                                  Text(
                                    'Comprehensive overview of your farm performance',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.white.withOpacity(0.9),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppTheme.spacing24),

                      // Animal Statistics Section
                      SectionHeader(
                        title: 'Animal Statistics',
                        subtitle: 'Overview of your livestock',
                        trailing: Icon(
                          Icons.pets,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacing12),

                      Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              title: 'Total Animals',
                              value: totalAnimals.toString(),
                              icon: Icons.pets,
                              gradient: AppTheme.primaryGradient,
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacing12),
                          Expanded(
                            child: StatCard(
                              title: 'Active',
                              value: activeAnimals.toString(),
                              icon: Icons.check_circle,
                              gradient: AppTheme.successGradient,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppTheme.spacing12),

                      InfoCard(
                        title: 'Active Rate',
                        subtitle:
                            '${totalAnimals > 0 ? (activeAnimals / totalAnimals * 100).toStringAsFixed(1) : "0.0"}% of animals are active',
                        leadingIcon: Icons.trending_up,
                        iconColor: AppTheme.successColor,
                        trailing: StatusBadge.success('Healthy'),
                      ),

                      const SizedBox(height: AppTheme.spacing24),

                      // Breeding Statistics Section
                      SectionHeader(
                        title: 'Breeding Performance',
                        subtitle: 'Track your breeding success',
                        trailing: Icon(
                          Icons.favorite,
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacing12),

                      Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              title: 'Total Breeding',
                              value: totalBreeding.toString(),
                              icon: Icons.favorite_border,
                              gradient: AppTheme.secondaryGradient,
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacing12),
                          Expanded(
                            child: StatCard(
                              title: 'Successful',
                              value: successfulBreeding.toString(),
                              icon: Icons.check_circle_outline,
                              gradient: AppTheme.successGradient,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppTheme.spacing12),

                      InfoCard(
                        title: 'Success Rate',
                        subtitle: '$breedingSuccessRate% breeding success rate',
                        leadingIcon: Icons.analytics,
                        iconColor: double.parse(breedingSuccessRate) >= 70
                            ? AppTheme.successColor
                            : AppTheme.warningColor,
                        trailing: StatusBadge(
                          label: '$breedingSuccessRate%',
                          backgroundColor:
                              double.parse(breedingSuccessRate) >= 70
                              ? AppTheme.successColor.withOpacity(0.1)
                              : AppTheme.warningColor.withOpacity(0.1),
                          textColor: double.parse(breedingSuccessRate) >= 70
                              ? AppTheme.successColor
                              : AppTheme.warningColor,
                        ),
                      ),

                      const SizedBox(height: AppTheme.spacing24),

                      // Task Management Section
                      SectionHeader(
                        title: 'Task Management',
                        subtitle: 'Monitor your farm activities',
                        trailing: Icon(
                          Icons.task_alt,
                          color: AppTheme.accentColor,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacing12),

                      Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              title: 'Total Tasks',
                              value: totalTasks.toString(),
                              icon: Icons.assignment,
                              gradient: AppTheme.accentGradient,
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacing12),
                          Expanded(
                            child: StatCard(
                              title: 'Completed',
                              value: completedTasks.toString(),
                              icon: Icons.check_circle,
                              gradient: AppTheme.successGradient,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppTheme.spacing12),

                      Row(
                        children: [
                          Expanded(
                            child: InfoCard(
                              title: 'Pending Tasks',
                              subtitle:
                                  '$pendingTasks tasks awaiting completion',
                              leadingIcon: Icons.pending_actions,
                              iconColor: AppTheme.warningColor,
                              trailing: StatusBadge.warning(
                                pendingTasks.toString(),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppTheme.spacing12),

                      InfoCard(
                        title: 'Completion Rate',
                        subtitle: '$taskCompletionRate% of tasks completed',
                        leadingIcon: Icons.trending_up,
                        iconColor: double.parse(taskCompletionRate) >= 70
                            ? AppTheme.successColor
                            : AppTheme.warningColor,
                        trailing: StatusBadge(
                          label: '$taskCompletionRate%',
                          backgroundColor:
                              double.parse(taskCompletionRate) >= 70
                              ? AppTheme.successColor.withOpacity(0.1)
                              : AppTheme.warningColor.withOpacity(0.1),
                          textColor: double.parse(taskCompletionRate) >= 70
                              ? AppTheme.successColor
                              : AppTheme.warningColor,
                        ),
                      ),

                      const SizedBox(height: AppTheme.spacing24),

                      // Summary Section
                      Container(
                        padding: const EdgeInsets.all(AppTheme.spacing20),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceColor,
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusMedium,
                          ),
                          boxShadow: AppTheme.shadowMedium,
                          border: Border.all(
                            color: AppTheme.dividerColor,
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: AppTheme.infoColor,
                                ),
                                const SizedBox(width: AppTheme.spacing8),
                                const Text(
                                  'Report Summary',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppTheme.spacing16),
                            _buildSummaryRow(
                              'Total Animals',
                              totalAnimals.toString(),
                            ),
                            _buildSummaryRow(
                              'Active Animals',
                              activeAnimals.toString(),
                            ),
                            _buildSummaryRow(
                              'Breeding Records',
                              totalBreeding.toString(),
                            ),
                            _buildSummaryRow(
                              'Breeding Success Rate',
                              '$breedingSuccessRate%',
                            ),
                            _buildSummaryRow(
                              'Total Tasks',
                              totalTasks.toString(),
                            ),
                            _buildSummaryRow(
                              'Completed Tasks',
                              completedTasks.toString(),
                            ),
                            _buildSummaryRow(
                              'Task Completion Rate',
                              '$taskCompletionRate%',
                            ),
                            const Divider(height: AppTheme.spacing24),
                            Text(
                              'Generated on: ${DateTime.now().toString().split('.')[0]}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondaryColor,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppTheme.spacing24),

                      // Export Options
                      Center(
                        child: Column(
                          children: [
                            ActionButton(
                              label: 'Export as PDF',
                              icon: Icons.picture_as_pdf,
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'PDF export will be available soon!',
                                    ),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: AppTheme.spacing12),
                            ActionButton(
                              label: 'Export as Excel',
                              icon: Icons.table_chart,
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Excel export will be available soon!',
                                    ),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              },
                              isSmall: true,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppTheme.spacing32),
                    ],
                  ),
                ),
              );
            },
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacing8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondaryColor,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimaryColor,
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.agriculture, size: 32, color: Colors.white),
            const SizedBox(width: AppTheme.spacing8),
            const Text('Profile'),
          ],
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          final user = authProvider.currentUser;

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: AppTheme.primaryColor,
                  child: Text(
                    user?.name.substring(0, 1).toUpperCase() ?? 'U',
                    style: const TextStyle(
                      fontSize: 36,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spacing16),
                Text(
                  user?.name ?? 'User',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppTheme.spacing8),
                Text(
                  user?.email ?? '',
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppTheme.textSecondaryColor,
                  ),
                ),
                const SizedBox(height: AppTheme.spacing8),
                Chip(
                  label: Text(user?.role.toUpperCase() ?? 'FARMER'),
                  backgroundColor: AppTheme.primaryLightColor,
                ),
                const SizedBox(height: AppTheme.spacing32),
                ElevatedButton.icon(
                  onPressed: () async {
                    await authProvider.signOut();
                    if (context.mounted) {
                      Navigator.of(context).pushReplacementNamed('/login');
                    }
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Sign Out'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.errorColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
