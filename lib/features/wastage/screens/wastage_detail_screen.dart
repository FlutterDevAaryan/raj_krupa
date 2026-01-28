import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:raj_krupa/data/models/wastage.dart';
import 'package:raj_krupa/data/repositories/wastage_repository.dart';
import 'package:raj_krupa/providers/app_provider.dart';
import 'package:raj_krupa/theme/app_theme.dart';
import 'package:raj_krupa/widgets/detail_screen_wrapper.dart';

class WastageDetailScreen extends StatefulWidget {
  final String id;
  
  const WastageDetailScreen({super.key, required this.id});

  @override
  State<WastageDetailScreen> createState() => _WastageDetailScreenState();
}

class _WastageDetailScreenState extends State<WastageDetailScreen> {
  final WastageRepository _wastageRepo = WastageRepository();
  Wastage? _wastage;

  @override
  void initState() {
    super.initState();
    _loadWastage();
  }

  void _loadWastage() {
    _wastage = _wastageRepo.getWastageById(widget.id);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final currentUser = appProvider.currentUser;
    
    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_wastage == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Wastage Details'),
        ),
        body: const Center(
          child: Text('Wastage record not found'),
        ),
      );
    }

    return DetailScreenWrapper(
      title: 'Wastage Details',
      actions: [
        if (appProvider.canDeleteItems())
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'edit':
                  context.go('/wastage/${widget.id}/edit');
                  break;
                case 'delete':
                  _showDeleteDialog();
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
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Delete', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
      ],
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Wastage Header Card
            _buildWastageHeaderCard()
                .animate()
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.1, end: 0),
            
            const SizedBox(height: 16),
            
            // Wastage Details Card
            _buildWastageDetailsCard()
                .animate()
                .fadeIn(delay: 100.ms, duration: 400.ms)
                .slideY(begin: 0.1, end: 0),
            
            const SizedBox(height: 16),
            
            // Wastage Impact Card
            _buildWastageImpactCard()
                .animate()
                .fadeIn(delay: 200.ms, duration: 400.ms)
                .slideY(begin: 0.1, end: 0),
            
            const SizedBox(height: 16),
            
            // Wastage Timeline Card
            _buildWastageTimelineCard()
                .animate()
                .fadeIn(delay: 300.ms, duration: 400.ms)
                .slideY(begin: 0.1, end: 0),
            
            const SizedBox(height: 16),
            
            // Related Wastage Card
            _buildRelatedWastageCard()
                .animate()
                .fadeIn(delay: 400.ms, duration: 400.ms)
                .slideY(begin: 0.1, end: 0),
          ],
        ),
      ),
    );
  }

  Widget _buildWastageHeaderCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _wastage!.reason,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        _wastage!.notes,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                _buildModuleChip(_wastage!.module),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem(
                    'Approx Kg',
                    '${_wastage!.approxKg} kg',
                    Icons.scale,
                    Colors.orange,
                  ),
                ),
                Expanded(
                  child: _buildSummaryItem(
                    'Units',
                    '${_wastage!.units} units',
                    Icons.inventory,
                    Colors.blue,
                  ),
                ),
                Expanded(
                  child: _buildSummaryItem(
                    'Date',
                    DateFormat('MMM dd').format(_wastage!.date),
                    Icons.calendar_today,
                    Colors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWastageDetailsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Wastage Details',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Reason', _wastage!.reason, Icons.error_outline),
            _buildDetailRow('Module', _wastage!.module.name.toUpperCase(), Icons.category),
            _buildDetailRow('Date', DateFormat('MMM dd, yyyy').format(_wastage!.date), Icons.calendar_today),
            _buildDetailRow('Created', DateFormat('MMM dd, yyyy').format(_wastage!.createdAt), Icons.create),
            _buildDetailRow('Notes', _wastage!.notes, Icons.note),
          ],
        ),
      ),
    );
  }

  Widget _buildWastageImpactCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Impact Analysis',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Impact Metrics
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.withOpacity(0.3)),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.trending_down, color: Colors.red, size: 32),
                        const SizedBox(height: 8),
                        Text(
                          '${_wastage!.approxKg} kg',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                        Text(
                          'Material Loss',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.withOpacity(0.3)),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.inventory_2, color: Colors.orange, size: 32),
                        const SizedBox(height: 8),
                        Text(
                          '${_wastage!.units}',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                        Text(
                          'Units Affected',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Recommendations
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text(
                        'Recommendations',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• Review ${_wastage!.module.name} process to prevent similar issues\n• Implement quality checks at critical points\n• Train staff on proper handling procedures\n• Consider process optimization to reduce wastage',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[700],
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

  Widget _buildWastageTimelineCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Wastage Timeline',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildTimelineItem(
              'Wastage Identified',
              DateFormat('MMM dd, yyyy HH:mm').format(_wastage!.date),
              Icons.error,
              Colors.red,
            ),
            _buildTimelineItem(
              'Record Created',
              DateFormat('MMM dd, yyyy HH:mm').format(_wastage!.createdAt),
              Icons.create,
              Colors.blue,
            ),
            _buildTimelineItem(
              'Analysis Required',
              DateFormat('MMM dd, yyyy HH:mm').format(_wastage!.createdAt.add(const Duration(hours: 1))),
              Icons.analytics,
              Colors.orange,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRelatedWastageCard() {
    final relatedWastage = _wastageRepo.getAllWastageRecords()
        .where((wastage) => wastage.module == _wastage!.module && wastage.id != _wastage!.id)
        .take(3)
        .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Related Wastage',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go('/wastage'),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (relatedWastage.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'No related wastage records found',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              )
            else
              ...relatedWastage.map((wastage) => _buildRelatedWastageItem(wastage)),
          ],
        ),
      ),
    );
  }

  Widget _buildRelatedWastageItem(Wastage wastage) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: _getModuleColor(wastage.module).withOpacity(0.1),
        child: Icon(
          _getModuleIcon(wastage.module),
          color: _getModuleColor(wastage.module),
          size: 16,
        ),
      ),
      title: Text(
        wastage.reason,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        '${DateFormat('MMM dd').format(wastage.date)} • ${wastage.approxKg} kg • ${wastage.units} units',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Colors.grey[600],
        ),
      ),
      trailing: _buildModuleChip(wastage.module),
      onTap: () => context.go('/wastage/${wastage.id}'),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(String title, String time, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  time,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleChip(WastageModule module) {
    Color color;
    IconData icon;
    
    switch (module) {
      case WastageModule.fabric:
        color = Colors.blue;
        icon = Icons.texture;
        break;
      case WastageModule.garment:
        color = Colors.green;
        icon = Icons.checkroom;
        break;
    }
    
    return Chip(
      label: Text(
        module.name.toUpperCase(),
        style: const TextStyle(fontSize: 10, color: Colors.white),
      ),
      backgroundColor: color,
      avatar: Icon(icon, color: Colors.white, size: 12),
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  Color _getModuleColor(WastageModule module) {
    switch (module) {
      case WastageModule.fabric:
        return Colors.blue;
      case WastageModule.garment:
        return Colors.green;
    }
  }

  IconData _getModuleIcon(WastageModule module) {
    switch (module) {
      case WastageModule.fabric:
        return Icons.texture;
      case WastageModule.garment:
        return Icons.checkroom;
    }
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Wastage Record'),
        content: Text('Are you sure you want to delete wastage record for "${_wastage!.reason}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _wastageRepo.deleteWastage(_wastage!.id);
              Navigator.of(context).pop();
              context.go('/wastage');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Wastage record for "${_wastage!.reason}" deleted successfully')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
