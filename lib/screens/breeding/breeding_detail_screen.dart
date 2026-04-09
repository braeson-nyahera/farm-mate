import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/app_theme.dart';
import '../../providers/breeding_provider.dart';
import '../../providers/animal_provider.dart';
import '../../models/models.dart';
import 'breeding_record_screen.dart';

class BreedingDetailScreen extends StatefulWidget {
  final BreedingRecord record;

  const BreedingDetailScreen({super.key, required this.record});

  @override
  State<BreedingDetailScreen> createState() => _BreedingDetailScreenState();
}

class _BreedingDetailScreenState extends State<BreedingDetailScreen> {
  bool _isLoading = false;
  Animal? _femaleAnimal;
  Animal? _maleAnimal;

  @override
  void initState() {
    super.initState();
    _loadAnimalDetails();
  }

  Future<void> _loadAnimalDetails() async {
    final animalProvider = Provider.of<AnimalProvider>(context, listen: false);

    // Find the female animal
    _femaleAnimal = animalProvider.animals
        .where((animal) => animal.animalId == widget.record.animalId)
        .firstOrNull;

    // Find the male animal if specified
    if (widget.record.maleParentId != null) {
      _maleAnimal = animalProvider.animals
          .where((animal) => animal.animalId == widget.record.maleParentId)
          .firstOrNull;
    }

    setState(() {});
  }

  Future<void> _confirmPregnancy() async {
    final result = await _showConfirmationDialog(
      title: 'Confirm Pregnancy',
      content: 'Are you sure you want to confirm this pregnancy?',
      confirmText: 'Confirm',
    );

    if (result == true) {
      setState(() => _isLoading = true);

      try {
        final breedingProvider = Provider.of<BreedingProvider>(
          context,
          listen: false,
        );
        await breedingProvider.confirmPregnancy(widget.record.breedingId);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pregnancy confirmed successfully'),
            backgroundColor: AppTheme.successColor,
          ),
        );

        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error confirming pregnancy: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _recordDelivery() async {
    final result = await _showDeliveryDialog();

    if (result != null) {
      setState(() => _isLoading = true);

      try {
        final breedingProvider = Provider.of<BreedingProvider>(
          context,
          listen: false,
        );
        await breedingProvider.recordDelivery(
          widget.record.breedingId,
          deliveryDate: result['date'] as DateTime,
          numberOfOffspring: result['count'] as int,
          notes: result['notes'] as String?,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Delivery recorded successfully'),
            backgroundColor: AppTheme.successColor,
          ),
        );

        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error recording delivery: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _deleteRecord() async {
    final result = await _showConfirmationDialog(
      title: 'Delete Breeding Record',
      content:
          'Are you sure you want to delete this breeding record? This action cannot be undone.',
      confirmText: 'Delete',
      isDestructive: true,
    );

    if (result == true) {
      setState(() => _isLoading = true);

      try {
        final breedingProvider = Provider.of<BreedingProvider>(
          context,
          listen: false,
        );
        await breedingProvider.deleteBreedingRecord(widget.record.breedingId);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Breeding record deleted successfully'),
            backgroundColor: AppTheme.successColor,
          ),
        );

        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting record: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<bool?> _showConfirmationDialog({
    required String title,
    required String content,
    required String confirmText,
    bool isDestructive = false,
  }) async {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: isDestructive
                  ? AppTheme.errorColor
                  : AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: Text(confirmText),
          ),
        ],
      ),
    );
  }

  Future<Map<String, dynamic>?> _showDeliveryDialog() async {
    DateTime deliveryDate = DateTime.now();
    int offspringCount = 1;
    String notes = '';

    return showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Record Delivery'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Delivery Date
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Delivery Date'),
                  subtitle: Text(
                    '${deliveryDate.day}/${deliveryDate.month}/${deliveryDate.year}',
                  ),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: deliveryDate,
                      firstDate: widget.record.serviceDate,
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                    );
                    if (date != null) {
                      setState(() => deliveryDate = date);
                    }
                  },
                ),

                const SizedBox(height: AppTheme.spacing16),

                // Number of Offspring
                TextFormField(
                  initialValue: offspringCount.toString(),
                  decoration: const InputDecoration(
                    labelText: 'Number of Offspring',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.child_care),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    offspringCount = int.tryParse(value) ?? 1;
                  },
                ),

                const SizedBox(height: AppTheme.spacing16),

                // Notes
                TextFormField(
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notes (Optional)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.notes),
                  ),
                  onChanged: (value) {
                    notes = value;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, {
                  'date': deliveryDate,
                  'count': offspringCount,
                  'notes': notes.isNotEmpty ? notes : null,
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Record'),
            ),
          ],
        ),
      ),
    );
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

  String _formatMethod(String method) {
    switch (method.toLowerCase()) {
      case 'natural':
        return 'Natural';
      case 'artificial_insemination':
        return 'Artificial Insemination';
      case 'embryo_transfer':
        return 'Embryo Transfer';
      default:
        return method;
    }
  }

  Widget _buildInfoCard(
    String title,
    String value, {
    IconData? icon,
    Color? valueColor,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: AppTheme.primaryColor, size: 24),
              const SizedBox(width: AppTheme.spacing12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: valueColor ?? AppTheme.textPrimaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressSection() {
    if (widget.record.status != 'confirmed_pregnant') {
      return const SizedBox.shrink();
    }

    final progress = widget.record.gestationProgress;
    final daysRemaining = widget.record.gestationDaysRemaining;
    final isOverdue = widget.record.isOverdue;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.pregnant_woman,
                  color: isOverdue ? AppTheme.errorColor : AppTheme.infoColor,
                ),
                const SizedBox(width: AppTheme.spacing8),
                const Text(
                  'Pregnancy Progress',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),

            const SizedBox(height: AppTheme.spacing16),

            LinearProgressIndicator(
              value: progress / 100,
              backgroundColor: AppTheme.dividerColor,
              valueColor: AlwaysStoppedAnimation<Color>(
                isOverdue ? AppTheme.errorColor : AppTheme.infoColor,
              ),
            ),

            const SizedBox(height: AppTheme.spacing8),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$progress% Complete',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  isOverdue
                      ? '${daysRemaining.abs()} days overdue'
                      : '$daysRemaining days remaining',
                  style: TextStyle(
                    color: isOverdue
                        ? AppTheme.errorColor
                        : AppTheme.textSecondaryColor,
                    fontWeight: isOverdue ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ],
            ),

            if (isOverdue) ...[
              const SizedBox(height: AppTheme.spacing12),
              Container(
                padding: const EdgeInsets.all(AppTheme.spacing12),
                decoration: BoxDecoration(
                  color: AppTheme.errorColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppTheme.errorColor.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning, color: AppTheme.errorColor, size: 20),
                    const SizedBox(width: AppTheme.spacing8),
                    const Expanded(
                      child: Text(
                        'This animal is overdue. Consider veterinary consultation.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.errorColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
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
            const Text('Breeding Details'),
          ],
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'edit':
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          BreedingRecordScreen(breedingRecord: widget.record),
                    ),
                  );
                  break;
                case 'delete':
                  _deleteRecord();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit),
                    SizedBox(width: 8),
                    Text('Edit'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: AppTheme.errorColor),
                    SizedBox(width: 8),
                    Text(
                      'Delete',
                      style: TextStyle(color: AppTheme.errorColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryColor),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Badge
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spacing16,
                        vertical: AppTheme.spacing8,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(widget.record.status),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getStatusIcon(widget.record.status),
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: AppTheme.spacing8),
                          Text(
                            _formatStatusText(widget.record.status),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppTheme.spacing24),

                  // Progress Section (only for pregnant animals)
                  _buildProgressSection(),

                  if (widget.record.status == 'confirmed_pregnant')
                    const SizedBox(height: AppTheme.spacing16),

                  // Basic Information
                  const Text(
                    'Basic Information',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: AppTheme.spacing12),

                  _buildInfoCard(
                    'Service Date',
                    '${widget.record.serviceDate.day}/${widget.record.serviceDate.month}/${widget.record.serviceDate.year}',
                    icon: Icons.calendar_today,
                  ),

                  _buildInfoCard(
                    'Expected Due Date',
                    '${widget.record.expectedDueDate.day}/${widget.record.expectedDueDate.month}/${widget.record.expectedDueDate.year}',
                    icon: Icons.pregnant_woman,
                  ),

                  _buildInfoCard(
                    'Breeding Method',
                    _formatMethod(widget.record.method),
                    icon: Icons.favorite,
                  ),

                  if (widget.record.actualDeliveryDate != null)
                    _buildInfoCard(
                      'Actual Delivery Date',
                      '${widget.record.actualDeliveryDate!.day}/${widget.record.actualDeliveryDate!.month}/${widget.record.actualDeliveryDate!.year}',
                      icon: Icons.child_care,
                      valueColor: AppTheme.successColor,
                    ),

                  if (widget.record.numberOfOffspring != null)
                    _buildInfoCard(
                      'Number of Offspring',
                      widget.record.numberOfOffspring.toString(),
                      icon: Icons.family_restroom,
                      valueColor: AppTheme.successColor,
                    ),

                  const SizedBox(height: AppTheme.spacing24),

                  // Animal Information
                  const Text(
                    'Animal Information',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: AppTheme.spacing12),

                  if (_femaleAnimal != null)
                    _buildInfoCard(
                      'Female Animal',
                      '${_femaleAnimal!.name} (${_femaleAnimal!.tagNumber})',
                      icon: Icons.female,
                    ),

                  if (_maleAnimal != null)
                    _buildInfoCard(
                      'Male Animal',
                      '${_maleAnimal!.name} (${_maleAnimal!.tagNumber})',
                      icon: Icons.male,
                    )
                  else if (widget.record.maleParentName != null)
                    _buildInfoCard(
                      'Male Animal',
                      widget.record.maleParentName!,
                      icon: Icons.male,
                    ),

                  if (widget.record.notes != null &&
                      widget.record.notes!.isNotEmpty) ...[
                    const SizedBox(height: AppTheme.spacing24),

                    // Notes
                    const Text(
                      'Notes',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacing12),

                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(AppTheme.spacing16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.notes,
                              color: AppTheme.primaryColor,
                              size: 24,
                            ),
                            const SizedBox(width: AppTheme.spacing12),
                            Expanded(
                              child: Text(
                                widget.record.notes!,
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: AppTheme.spacing48),
                ],
              ),
            ),
      bottomNavigationBar: _isLoading ? null : _buildActionButtons(),
    );
  }

  Widget _buildActionButtons() {
    final status = widget.record.status.toLowerCase();

    if (status == 'delivered' || status == 'failed') {
      return const SizedBox.shrink();
    }

    return Container(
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
          if (status == 'bred')
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _confirmPregnancy,
                icon: const Icon(Icons.pregnant_woman),
                label: const Text('Confirm Pregnancy'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.infoColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),

          if (status == 'confirmed_pregnant') ...[
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _recordDelivery,
                icon: const Icon(Icons.child_care),
                label: const Text('Record Delivery'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.successColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
