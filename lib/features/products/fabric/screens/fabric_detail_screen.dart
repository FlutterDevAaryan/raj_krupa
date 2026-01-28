import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:raj_krupa/data/models/fabric_roll.dart';
import 'package:raj_krupa/data/repositories/fabric_repository.dart';
import 'package:raj_krupa/providers/app_provider.dart';
import 'package:raj_krupa/theme/app_theme.dart';
import 'package:raj_krupa/widgets/batch_identity_widget.dart';

class FabricDetailScreen extends StatefulWidget {
  final String id;
  
  const FabricDetailScreen({super.key, required this.id});

  @override
  State<FabricDetailScreen> createState() => _FabricDetailScreenState();
}

class _FabricDetailScreenState extends State<FabricDetailScreen> {
  final FabricRepository _fabricRepo = FabricRepository();
  FabricRoll? _fabric;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFabricData();
  }

  Future<void> _loadFabricData() async {
    try {
      final fabric = _fabricRepo.getFabricRollById(widget.id);
      setState(() {
        _fabric = fabric;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_fabric == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Fabric Not Found'),
        ),
        body: const Center(
          child: Text('The requested fabric roll could not be found.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'asset/images/raj_krupa_logo.jpg',
              width: 32,
              height: 32,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 12),
            Text('Roll: ${_fabric!.rollNo}'),
          ],
        ),
        actions: [
          if (appProvider.canDeleteItems())
            PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'edit':
                    context.go('/fabric/${widget.id}/edit');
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
                      Icon(Icons.delete),
                      SizedBox(width: 8),
                      Text('Delete'),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Batch Identity
            BatchIdentityWidget(
              rollNo: _fabric!.rollNo,
              shade: _fabric!.shade,
              styleCode: _fabric!.styleCode,
            )
                .animate()
                .fadeIn(duration: 600.ms)
                .slideY(begin: 0.3, end: 0),
            
            const SizedBox(height: 24),
            
            // Status and Process Stage
            _buildStatusSection()
                .animate()
                .fadeIn(delay: 200.ms, duration: 600.ms)
                .slideY(begin: 0.3, end: 0),
            
            const SizedBox(height: 24),
            
            // Fabric Details
            _buildFabricDetails()
                .animate()
                .fadeIn(delay: 400.ms, duration: 600.ms)
                .slideY(begin: 0.3, end: 0),
            
            const SizedBox(height: 24),
            
            // Process Timeline
            _buildProcessTimeline()
                .animate()
                .fadeIn(delay: 600.ms, duration: 600.ms)
                .slideY(begin: 0.3, end: 0),
            
            const SizedBox(height: 24),
            
            // Quick Actions
            if (appProvider.canDeleteItems())
              _buildQuickActions()
                  .animate()
                  .fadeIn(delay: 800.ms, duration: 600.ms)
                  .slideY(begin: 0.3, end: 0),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Status & Process',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatusCard(
                    'Current Status',
                    _fabric!.status.name.replaceAll('_', ' ').toUpperCase(),
                    _getStatusColor(_fabric!.status),
                    _getStatusIcon(_fabric!.status),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatusCard(
                    'Process Stage',
                    _fabric!.processStage.name.toUpperCase(),
                    _getStageColor(_fabric!.processStage),
                    _getStageIcon(_fabric!.processStage),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFabricDetails() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Fabric Details',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDetailItem('Width', '${_fabric!.width} cm'),
                ),
                Expanded(
                  child: _buildDetailItem('Weight', '${_fabric!.weightKg} kg'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDetailItem('Purchase Date', 
                    DateFormat('MMM dd, yyyy').format(_fabric!.purchaseDate)),
                ),
                Expanded(
                  child: _buildDetailItem('Created', 
                    DateFormat('MMM dd, yyyy').format(_fabric!.createdAt)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildProcessTimeline() {
    final stages = FabricProcessStage.values;
    final currentIndex = stages.indexOf(_fabric!.processStage);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Process Timeline',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...stages.asMap().entries.map((entry) {
              final index = entry.key;
              final stage = entry.value;
              final isCompleted = index <= currentIndex;
              final isCurrent = index == currentIndex;
              
              return Row(
                children: [
                  // Stage Icon
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isCompleted ? _getStageColor(stage) : Colors.grey[300],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getStageIcon(stage),
                      color: isCompleted ? Colors.white : Colors.grey[600],
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // Stage Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stage.name.toUpperCase(),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isCurrent ? _getStageColor(stage) : null,
                          ),
                        ),
                        Text(
                          _getStageDescription(stage),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Status Indicator
                  if (isCurrent)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getStageColor(stage),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'CURRENT',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => context.go('/fabric/${widget.id}/edit'),
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _showDeleteDialog,
                    icon: const Icon(Icons.delete),
                    label: const Text('Delete'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(FabricStatus status) {
    switch (status) {
      case FabricStatus.available:
        return Colors.green;
      case FabricStatus.inProcess:
        return Colors.blue;
      case FabricStatus.completed:
        return Colors.purple;
      case FabricStatus.sold:
        return Colors.red;
    }
  }

  IconData _getStatusIcon(FabricStatus status) {
    switch (status) {
      case FabricStatus.available:
        return Icons.inventory;
      case FabricStatus.inProcess:
        return Icons.engineering;
      case FabricStatus.completed:
        return Icons.check_circle;
      case FabricStatus.sold:
        return Icons.error;
    }
  }

  Color _getStageColor(FabricProcessStage stage) {
    switch (stage) {
      case FabricProcessStage.lab:
        return Colors.blue;
      case FabricProcessStage.knitting:
        return Colors.green;
      case FabricProcessStage.dyeing:
        return Colors.orange;
      case FabricProcessStage.printing:
        return Colors.purple;
      case FabricProcessStage.quality:
        return Colors.teal;
    }
  }

  IconData _getStageIcon(FabricProcessStage stage) {
    switch (stage) {
      case FabricProcessStage.lab:
        return Icons.science;
      case FabricProcessStage.knitting:
        return Icons.texture;
      case FabricProcessStage.dyeing:
        return Icons.color_lens;
      case FabricProcessStage.printing:
        return Icons.print;
      case FabricProcessStage.quality:
        return Icons.verified;
    }
  }

  String _getStageDescription(FabricProcessStage stage) {
    switch (stage) {
      case FabricProcessStage.lab:
        return 'Testing and analysis';
      case FabricProcessStage.knitting:
        return 'Yarn to fabric conversion';
      case FabricProcessStage.dyeing:
        return 'Color application';
      case FabricProcessStage.printing:
        return 'Pattern and design';
      case FabricProcessStage.quality:
        return 'Final inspection';
    }
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Fabric Roll'),
        content: Text('Are you sure you want to delete roll ${_fabric!.rollNo}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _fabricRepo.deleteFabricRoll(widget.id);
              Navigator.of(context).pop();
              context.go('/fabric');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Roll ${_fabric!.rollNo} deleted successfully')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
