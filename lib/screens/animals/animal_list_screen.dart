import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/app_theme.dart';
import '../../providers/animal_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/animal.dart';
import '../../widgets/common/farm_ui_components.dart';
import 'animal_registration_screen.dart';
import 'animal_detail_screen.dart';

class AnimalListScreen extends StatefulWidget {
  const AnimalListScreen({super.key});

  @override
  State<AnimalListScreen> createState() => _AnimalListScreenState();
}

class _AnimalListScreenState extends State<AnimalListScreen> {
  String _selectedSpecies = 'All';
  String _selectedStatus = 'All';
  String _searchQuery = '';

  final List<String> _speciesOptions = [
    'All',
    'Cattle',
    'Goat',
    'Sheep',
    'Poultry',
    'Pig',
    'Other',
  ];

  final List<String> _statusOptions = ['All', 'Active', 'Sold', 'Deceased'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.currentUser != null) {
        Provider.of<AnimalProvider>(
          context,
          listen: false,
        ).loadAnimals(authProvider.currentUser!.userId);
      }
    });
  }

  List<Animal> _filterAnimals(List<Animal> animals) {
    return animals.where((animal) {
      final matchesSpecies =
          _selectedSpecies == 'All' ||
          animal.species.toLowerCase() == _selectedSpecies.toLowerCase();
      final matchesStatus =
          _selectedStatus == 'All' ||
          animal.status.toLowerCase() == _selectedStatus.toLowerCase();
      final matchesSearch =
          _searchQuery.isEmpty ||
          animal.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          animal.tagNumber.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          animal.breed.toLowerCase().contains(_searchQuery.toLowerCase());

      return matchesSpecies && matchesStatus && matchesSearch;
    }).toList();
  }

  IconData _getSpeciesIcon(String species) {
    switch (species.toLowerCase()) {
      case 'cattle':
        return Icons.pets;
      case 'goat':
        return Icons.pets;
      case 'sheep':
        return Icons.pets;
      case 'poultry':
        return Icons.flutter_dash;
      case 'pig':
        return Icons.pets;
      default:
        return Icons.pets;
    }
  }

  Widget _buildAnimalStatusBadge(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return StatusBadge.success(status.toUpperCase());
      case 'sold':
        return StatusBadge.info(status.toUpperCase());
      case 'deceased':
        return StatusBadge.error(status.toUpperCase());
      default:
        return StatusBadge(
          label: status.toUpperCase(),
          backgroundColor: AppTheme.textSecondaryColor,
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
            const Text('Animals'),
          ],
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(context: context, delegate: AnimalSearchDelegate());
            },
          ),
        ],
      ),
      body: Consumer<AnimalProvider>(
        builder: (context, animalProvider, child) {
          if (animalProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryColor),
            );
          }

          if (animalProvider.errorMessage != null) {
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
                    'Error loading animals',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppTheme.spacing8),
                  Text(
                    animalProvider.errorMessage!,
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
                        animalProvider.loadAnimals(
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

          final filteredAnimals = _filterAnimals(animalProvider.animals);

          return Column(
            children: [
              // Filter Section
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
                child: Column(
                  children: [
                    // Search Bar
                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Search animals...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: AppTheme.dividerColor,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: AppTheme.dividerColor,
                          ),
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                    ),
                    const SizedBox(height: AppTheme.spacing12),
                    // Filter Dropdowns
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedSpecies,
                            decoration: InputDecoration(
                              labelText: 'Species',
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
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacing12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedStatus,
                            decoration: InputDecoration(
                              labelText: 'Status',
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
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Animal List
              Expanded(
                child: filteredAnimals.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.pets,
                        title: 'No animals found',
                        message: 'Add your first animal to get started',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(AppTheme.spacing16),
                        itemCount: filteredAnimals.length,
                        itemBuilder: (context, index) {
                          final animal = filteredAnimals[index];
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
                                radius: 30,
                                backgroundColor: AppTheme.primaryLightColor,
                                backgroundImage: animal.imageUrl != null
                                    ? NetworkImage(animal.imageUrl!)
                                    : null,
                                child: animal.imageUrl == null
                                    ? Icon(
                                        _getSpeciesIcon(animal.species),
                                        color: Colors.white,
                                        size: 24,
                                      )
                                    : null,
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
                                  const SizedBox(height: 2),
                                  Text(
                                    'Tag: ${animal.tagNumber} • ${animal.ageString}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _buildAnimalStatusBadge(animal.status),
                                  const SizedBox(height: AppTheme.spacing4),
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
                                        AnimalDetailScreen(animal: animal),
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
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AnimalRegistrationScreen(),
            ),
          );
        },
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class AnimalSearchDelegate extends SearchDelegate {
  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return Consumer<AnimalProvider>(
      builder: (context, animalProvider, child) {
        final searchResults = animalProvider.animals
            .where(
              (animal) =>
                  animal.name.toLowerCase().contains(query.toLowerCase()) ||
                  animal.tagNumber.toLowerCase().contains(
                    query.toLowerCase(),
                  ) ||
                  animal.breed.toLowerCase().contains(query.toLowerCase()),
            )
            .toList();

        return ListView.builder(
          itemCount: searchResults.length,
          itemBuilder: (context, index) {
            final animal = searchResults[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundImage: animal.imageUrl != null
                    ? NetworkImage(animal.imageUrl!)
                    : null,
                child: animal.imageUrl == null ? const Icon(Icons.pets) : null,
              ),
              title: Text(animal.name),
              subtitle: Text('${animal.species} • ${animal.breed}'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AnimalDetailScreen(animal: animal),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return Consumer<AnimalProvider>(
      builder: (context, animalProvider, child) {
        final suggestions = animalProvider.animals
            .where(
              (animal) =>
                  animal.name.toLowerCase().contains(query.toLowerCase()) ||
                  animal.tagNumber.toLowerCase().contains(query.toLowerCase()),
            )
            .take(5)
            .toList();

        return ListView.builder(
          itemCount: suggestions.length,
          itemBuilder: (context, index) {
            final animal = suggestions[index];
            return ListTile(
              leading: const Icon(Icons.pets),
              title: Text(animal.name),
              subtitle: Text('Tag: ${animal.tagNumber}'),
              onTap: () {
                query = animal.name;
                showResults(context);
              },
            );
          },
        );
      },
    );
  }
}
