import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:raj_krupa/data/models/production.dart';
import 'package:raj_krupa/data/repositories/production_repository.dart';
import 'package:raj_krupa/providers/app_provider.dart';
import 'package:raj_krupa/widgets/detail_screen_wrapper.dart';
import 'package:raj_krupa/widgets/status_chip.dart';

class ProductionDetailScreen extends StatefulWidget {
  final String id;
  
  const ProductionDetailScreen({super.key, required this.id});

  @override
  State<ProductionDetailScreen> createState() => _ProductionDetailScreenState();
}

class _ProductionDetailScreenState extends State<ProductionDetailScreen> {
  final ProductionRepository _productionRepo = ProductionRepository();
  ProductionOrder? _productionOrder;

  @override
  void initState() {
    super.initState();
    _loadProductionOrder();
  }

  void _loadProductionOrder() {
    final order = _productionRepo.getProductionOrderById(widget.id);
    setState(() {
      _productionOrder = order;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    
    if (_productionOrder == null) {
      return DetailScreenWrapper(
        title: 'Production Details',
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    return DetailScreenWrapper(
      title: 'Production Details',
      actions: [
        if (appProvider.canDeleteItems())
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.go('/production/${widget.id}/edit'),
            tooltip: 'Edit Production Order',
          ),
      ],
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Production Order Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _productionOrder!.type == ProductionType.fabric 
                              ? Icons.texture 
                              : Icons.checkroom,
                          size: 32,
                          color: Theme.of(context).primaryColor,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Order #${_productionOrder!.orderNumber}',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                _productionOrder!.type.name.replaceAll('_', ' ').toUpperCase(),
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        StatusChip(status: _productionOrder!.status.name),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Production Details
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Production Information',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                                         Row(
                       children: [
                         Expanded(
                           child: _buildInfoItem(
                             'Product Name',
                             _productionOrder!.itemName,
                             Icons.inventory,
                           ),
                         ),
                         const SizedBox(width: 16),
                         Expanded(
                           child: _buildInfoItem(
                             'Quantity',
                             '${_productionOrder!.quantity} ${_productionOrder!.unit}',
                             Icons.format_list_numbered,
                           ),
                         ),
                       ],
                     ),
                    
                    const SizedBox(height: 16),
                    
                                         Row(
                       children: [
                         Expanded(
                           child: _buildInfoItem(
                             'Start Date',
                             DateFormat('MMM dd, yyyy').format(_productionOrder!.startDate),
                             Icons.calendar_today,
                           ),
                         ),
                         const SizedBox(width: 16),
                         Expanded(
                           child: _buildInfoItem(
                             'Completion Date',
                             _productionOrder!.completionDate != null 
                                 ? DateFormat('MMM dd, yyyy').format(_productionOrder!.completionDate!)
                                 : 'Not completed',
                             Icons.schedule,
                           ),
                         ),
                       ],
                     ),
                    
                    const SizedBox(height: 16),
                    
                                         Row(
                       children: [
                         Expanded(
                           child: _buildInfoItem(
                             'Assigned To',
                             _productionOrder!.assignedTo,
                             Icons.person,
                           ),
                         ),
                         const SizedBox(width: 16),
                         Expanded(
                           child: _buildInfoItem(
                             'Status',
                             _productionOrder!.status.name.replaceAll('_', ' ').toUpperCase(),
                             Icons.info,
                           ),
                         ),
                       ],
                     ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Production Steps
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Production Steps',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    ..._productionOrder!.steps.asMap().entries.map((entry) {
                      final index = entry.key;
                      final step = entry.value;
                      return _buildStepCard(step, index);
                    }).toList(),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Notes
            if (_productionOrder!.notes != null && _productionOrder!.notes!.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notes',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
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
                          _productionOrder!.notes!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            
            // Action Buttons
            if (appProvider.canDeleteItems())
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit Order'),
                      onPressed: () => context.go('/production/${widget.id}/edit'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.delete),
                      label: const Text('Delete'),
                      onPressed: _showDeleteDialog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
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

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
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
              const SizedBox(height: 4),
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
    );
  }

  Widget _buildStepCard(ProductionStep step, int index) {
    Color stepColor;
    IconData stepIcon;
    
    switch (step.status) {
      case ProductionStatus.pending:
        stepColor = Colors.grey;
        stepIcon = Icons.schedule;
        break;
      case ProductionStatus.inProgress:
        stepColor = Colors.blue;
        stepIcon = Icons.play_arrow;
        break;
      case ProductionStatus.completed:
        stepColor = Colors.green;
        stepIcon = Icons.check_circle;
        break;
      case ProductionStatus.onHold:
        stepColor = Colors.orange;
        stepIcon = Icons.pause;
        break;
      case ProductionStatus.cancelled:
        stepColor = Colors.red;
        stepIcon = Icons.cancel;
        break;
    }
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: stepColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: stepColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: stepColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.name,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(stepIcon, size: 16, color: stepColor),
                    const SizedBox(width: 4),
                    Text(
                      step.status.name.replaceAll('_', ' ').toUpperCase(),
                      style: TextStyle(
                        color: stepColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                if (step.notes != null && step.notes!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    step.notes!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
                     if (step.completionDate != null)
             Text(
               DateFormat('MMM dd').format(step.completionDate!),
               style: Theme.of(context).textTheme.bodySmall?.copyWith(
                 color: Colors.grey[600],
               ),
             ),
        ],
      ),
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Production Order'),
        content: Text('Are you sure you want to delete production order #${_productionOrder!.orderNumber}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _productionRepo.deleteProductionOrder(widget.id);
              Navigator.of(context).pop();
              context.go('/production');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Production order deleted successfully')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
