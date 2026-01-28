import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:raj_krupa/data/repositories/production_repository.dart';
import 'package:raj_krupa/data/models/production.dart';
import 'package:raj_krupa/providers/app_provider.dart';
import 'package:raj_krupa/theme/app_theme.dart';
import 'package:raj_krupa/widgets/detail_screen_wrapper.dart';

class ProductionFormScreen extends StatefulWidget {
  final String? id;

  const ProductionFormScreen({super.key, this.id});

  @override
  State<ProductionFormScreen> createState() => _ProductionFormScreenState();
}

class _ProductionFormScreenState extends State<ProductionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _productionRepo = ProductionRepository();
  
  late TextEditingController _orderNumberController;
  late TextEditingController _itemNameController;
  late TextEditingController _quantityController;
  late TextEditingController _assignedToController;
  late TextEditingController _notesController;
  
  ProductionType _type = ProductionType.fabric;
  ProductionStatus _status = ProductionStatus.pending;
  DateTime? _startDate;
  DateTime? _completionDate;
  
  List<ProductionStep> _steps = [];
  
  bool _isLoading = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _orderNumberController = TextEditingController();
    _itemNameController = TextEditingController();
    _quantityController = TextEditingController();
    _assignedToController = TextEditingController();
    _notesController = TextEditingController();
    
    if (widget.id != null) {
      _isEditing = true;
      _loadProductionData();
    } else {
      _startDate = DateTime.now();
      _completionDate = DateTime.now().add(const Duration(days: 14));
      _orderNumberController.text = 'PROD${DateTime.now().millisecondsSinceEpoch}';
      _initializeSteps();
    }
  }

  @override
  void dispose() {
    _orderNumberController.dispose();
    _itemNameController.dispose();
    _quantityController.dispose();
    _assignedToController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _initializeSteps() {
    if (_type == ProductionType.fabric) {
      _steps = [
        ProductionStep(
          id: '1',
          name: 'Lab Testing',
          status: ProductionStatus.pending,
          startDate: null,
          completionDate: null,
          notes: '',
        ),
        ProductionStep(
          id: '2',
          name: 'Knitting',
          status: ProductionStatus.pending,
          startDate: null,
          completionDate: null,
          notes: '',
        ),
        ProductionStep(
          id: '3',
          name: 'Dyeing',
          status: ProductionStatus.pending,
          startDate: null,
          completionDate: null,
          notes: '',
        ),
        ProductionStep(
          id: '4',
          name: 'Printing',
          status: ProductionStatus.pending,
          startDate: null,
          completionDate: null,
          notes: '',
        ),
        ProductionStep(
          id: '5',
          name: 'Quality Check',
          status: ProductionStatus.pending,
          startDate: null,
          completionDate: null,
          notes: '',
        ),
      ];
    } else {
      _steps = [
        ProductionStep(
          id: '1',
          name: 'Design Studio',
          status: ProductionStatus.pending,
          startDate: null,
          completionDate: null,
          notes: '',
        ),
        ProductionStep(
          id: '2',
          name: 'Cutting',
          status: ProductionStatus.pending,
          startDate: null,
          completionDate: null,
          notes: '',
        ),
        ProductionStep(
          id: '3',
          name: 'Sewing',
          status: ProductionStatus.pending,
          startDate: null,
          completionDate: null,
          notes: '',
        ),
        ProductionStep(
          id: '4',
          name: 'Embroidery',
          status: ProductionStatus.pending,
          startDate: null,
          completionDate: null,
          notes: '',
        ),
        ProductionStep(
          id: '5',
          name: 'Printing',
          status: ProductionStatus.pending,
          startDate: null,
          completionDate: null,
          notes: '',
        ),
        ProductionStep(
          id: '6',
          name: 'Lab Testing',
          status: ProductionStatus.pending,
          startDate: null,
          completionDate: null,
          notes: '',
        ),
      ];
    }
  }

  void _loadProductionData() {
    final production = _productionRepo.getProductionOrderById(widget.id!);
    if (production != null) {
      _orderNumberController.text = production.orderNumber;
      _itemNameController.text = production.itemName;
      _quantityController.text = production.quantity.toString();
      _assignedToController.text = production.assignedTo;
      _notesController.text = production.notes ?? '';
      _type = production.type;
      _status = production.status;
      _startDate = production.startDate;
      _completionDate = production.completionDate;
      _steps = List.from(production.steps);
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate ?? DateTime.now() : _completionDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
        } else {
          _completionDate = picked;
        }
      });
    }
  }

  void _onTypeChanged(ProductionType? type) {
    if (type != null && type != _type) {
      setState(() {
        _type = type;
        _initializeSteps();
      });
    }
  }

  Future<void> _saveProduction() async {
    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null || _completionDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select start and completion dates')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final production = ProductionOrder(
        id: widget.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        orderNumber: _orderNumberController.text.trim(),
        type: _type,
        itemName: _itemNameController.text.trim(),
        quantity: double.parse(_quantityController.text),
        unit: 'pieces',
        startDate: _startDate!,
        completionDate: _completionDate!,
        assignedTo: _assignedToController.text.trim(),
        status: _status,
        steps: _steps,
        notes: _notesController.text.trim(),
      );

      if (_isEditing) {
        await _productionRepo.updateProductionOrder(production);
      } else {
        await _productionRepo.createProductionOrder(production);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing ? 'Production order updated successfully' : 'Production order created successfully'),
            backgroundColor: Colors.green,
          ),
        );
        context.go('/production');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DetailScreenWrapper(
      title: _isEditing ? 'Edit Production Order' : 'New Production Order',
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Order Number
            TextFormField(
              controller: _orderNumberController,
              decoration: InputDecoration(
                labelText: 'Order Number',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.receipt),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter order number';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Production Type
            DropdownButtonFormField<ProductionType>(
              value: _type,
              decoration: InputDecoration(
                labelText: 'Production Type',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.category),
              ),
              items: ProductionType.values.map((type) => DropdownMenuItem(
                value: type,
                child: Text(type.name.toUpperCase()),
              )).toList(),
              onChanged: _onTypeChanged,
            ),
            const SizedBox(height: 16),

            // Item Name
            TextFormField(
              controller: _itemNameController,
              decoration: InputDecoration(
                labelText: 'Item Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.inventory),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter item name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Quantity and Assigned To Row
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Quantity',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.format_list_numbered),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter quantity';
                      }
                      if (int.tryParse(value) == null || int.parse(value) <= 0) {
                        return 'Please enter a valid quantity';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _assignedToController,
                    decoration: InputDecoration(
                      labelText: 'Assigned To',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.person),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter assigned person';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Start Date and Completion Date
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDate(context, true),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[400]!),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.calendar_today, color: Colors.grey[600]),
                              const SizedBox(width: 8),
                              Text(
                                'Start Date',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _startDate != null
                                ? DateFormat('MMM dd, yyyy').format(_startDate!)
                                : 'Select Date',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDate(context, false),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[400]!),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.event, color: Colors.grey[600]),
                              const SizedBox(width: 8),
                              Text(
                                'Completion Date',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _completionDate != null
                                ? DateFormat('MMM dd, yyyy').format(_completionDate!)
                                : 'Select Date',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Status Dropdown
            DropdownButtonFormField<ProductionStatus>(
              value: _status,
              decoration: InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.info),
              ),
              items: ProductionStatus.values.map((status) => DropdownMenuItem(
                value: status,
                child: Text(status.name.toUpperCase()),
              )).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _status = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),

            // Production Steps
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.list_alt),
                        const SizedBox(width: 8),
                        Text(
                          'Production Steps',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ..._steps.asMap().entries.map((entry) {
                      final index = entry.key;
                      final step = entry.value;
                      return _buildStepItem(step, index);
                    }).toList(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Notes
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Notes (Optional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.note),
              ),
            ),
            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveProduction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        _isEditing ? 'Update Production Order' : 'Create Production Order',
                        style: const TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepItem(ProductionStep step, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: _getStepStatusColor(step.status),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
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
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  _getStepStatusText(step.status),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: _getStepStatusColor(step.status),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            _getStepStatusIcon(step.status),
            color: _getStepStatusColor(step.status),
            size: 20,
          ),
        ],
      ),
    );
  }

  Color _getStepStatusColor(ProductionStatus status) {
    switch (status) {
      case ProductionStatus.pending:
        return Colors.grey;
      case ProductionStatus.inProgress:
        return Colors.blue;
      case ProductionStatus.completed:
        return Colors.green;
      case ProductionStatus.onHold:
        return Colors.orange;
      case ProductionStatus.cancelled:
        return Colors.red;
    }
  }

  String _getStepStatusText(ProductionStatus status) {
    switch (status) {
      case ProductionStatus.pending:
        return 'Pending';
      case ProductionStatus.inProgress:
        return 'In Progress';
      case ProductionStatus.completed:
        return 'Completed';
      case ProductionStatus.onHold:
        return 'On Hold';
      case ProductionStatus.cancelled:
        return 'Cancelled';
    }
  }

  IconData _getStepStatusIcon(ProductionStatus status) {
    switch (status) {
      case ProductionStatus.pending:
        return Icons.schedule;
      case ProductionStatus.inProgress:
        return Icons.play_arrow;
      case ProductionStatus.completed:
        return Icons.check_circle;
      case ProductionStatus.onHold:
        return Icons.pause;
      case ProductionStatus.cancelled:
        return Icons.cancel;
    }
  }
}
