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

class WastageFormScreen extends StatefulWidget {
  final String? id;
  
  const WastageFormScreen({super.key, this.id});

  @override
  State<WastageFormScreen> createState() => _WastageFormScreenState();
}

class _WastageFormScreenState extends State<WastageFormScreen> {
  final WastageRepository _wastageRepo = WastageRepository();
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _reasonController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _approxKgController = TextEditingController();
  final TextEditingController _unitsController = TextEditingController();
  
  WastageModule _selectedModule = WastageModule.fabric;
  DateTime _selectedDate = DateTime.now();
  
  bool _isLoading = false;
  bool _isEditing = false;
  Wastage? _originalWastage;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.id != null;
    if (_isEditing) {
      _loadWastage();
    }
  }

  void _loadWastage() {
    if (widget.id != null) {
      _originalWastage = _wastageRepo.getWastageById(widget.id!);
      if (_originalWastage != null) {
        _reasonController.text = _originalWastage!.reason;
        _notesController.text = _originalWastage!.notes;
        _approxKgController.text = _originalWastage!.approxKg.toString();
        _unitsController.text = _originalWastage!.units.toString();
        _selectedModule = _originalWastage!.module;
        _selectedDate = _originalWastage!.date;
      }
    }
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

    return DetailScreenWrapper(
      title: _isEditing ? 'Edit Wastage' : 'Create Wastage',
      actions: [
        if (_isEditing)
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _showDeleteDialog,
          ),
      ],
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Basic Information Section
                    _buildBasicInformationSection()
                        .animate()
                        .fadeIn(duration: 400.ms)
                        .slideY(begin: 0.1, end: 0),
                    
                    const SizedBox(height: 24),
                    
                    // Wastage Details Section
                    _buildWastageDetailsSection()
                        .animate()
                        .fadeIn(delay: 100.ms, duration: 400.ms)
                        .slideY(begin: 0.1, end: 0),
                    
                    const SizedBox(height: 24),
                    
                    // Quantities Section
                    _buildQuantitiesSection()
                        .animate()
                        .fadeIn(delay: 200.ms, duration: 400.ms)
                        .slideY(begin: 0.1, end: 0),
                    
                    const SizedBox(height: 24),
                    
                    // Action Buttons
                    _buildActionButtons()
                        .animate()
                        .fadeIn(delay: 300.ms, duration: 400.ms)
                        .slideY(begin: 0.1, end: 0),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildBasicInformationSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Basic Information',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            // Reason Field
            TextFormField(
              controller: _reasonController,
              decoration: InputDecoration(
                labelText: 'Reason for Wastage',
                hintText: 'Enter the reason for wastage',
                prefixIcon: const Icon(Icons.error_outline),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a reason for wastage';
                }
                if (value.trim().length < 5) {
                  return 'Reason must be at least 5 characters long';
                }
                return null;
              },
            ),
            
            const SizedBox(height: 16),
            
            // Module Dropdown
            DropdownButtonFormField<WastageModule>(
              value: _selectedModule,
              decoration: InputDecoration(
                labelText: 'Module',
                prefixIcon: const Icon(Icons.category),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: WastageModule.values.map((module) => DropdownMenuItem(
                value: module,
                child: Row(
                  children: [
                    Icon(_getModuleIcon(module), color: _getModuleColor(module)),
                    const SizedBox(width: 8),
                    Text(module.name.toUpperCase()),
                  ],
                ),
              )).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedModule = value!;
                });
              },
            ),
            
            const SizedBox(height: 16),
            
            // Date Picker
            InkWell(
              onTap: () => _selectDate(),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Wastage Date',
                  prefixIcon: const Icon(Icons.calendar_today),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  DateFormat('MMM dd, yyyy').format(_selectedDate),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWastageDetailsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Wastage Details',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            // Notes Field
            TextFormField(
              controller: _notesController,
              decoration: InputDecoration(
                labelText: 'Notes',
                hintText: 'Enter detailed notes about the wastage',
                prefixIcon: const Icon(Icons.note),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              maxLines: 4,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter notes about the wastage';
                }
                if (value.trim().length < 10) {
                  return 'Notes must be at least 10 characters long';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuantitiesSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quantities',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            // Approximate Kilograms Field
            TextFormField(
              controller: _approxKgController,
              decoration: InputDecoration(
                labelText: 'Approximate Kilograms',
                hintText: 'Enter approximate weight in kg',
                prefixIcon: const Icon(Icons.scale),
                suffixText: 'kg',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter approximate weight';
                }
                final weight = double.tryParse(value);
                if (weight == null || weight < 0) {
                  return 'Please enter a valid weight';
                }
                return null;
              },
            ),
            
            const SizedBox(height: 16),
            
            // Units Field
            TextFormField(
              controller: _unitsController,
              decoration: InputDecoration(
                labelText: 'Units',
                hintText: 'Enter number of units affected',
                prefixIcon: const Icon(Icons.inventory),
                suffixText: 'units',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter number of units';
                }
                final units = int.tryParse(value);
                if (units == null || units < 0) {
                  return 'Please enter a valid number of units';
                }
                return null;
              },
            ),
            
            const SizedBox(height: 16),
            
            // Summary Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.warning, color: Colors.orange),
                      const SizedBox(width: 8),
                      Text(
                        'Wastage Summary',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'This will record wastage of approximately ${_getApproxKgText()} and ${_getUnitsText()} in the ${_selectedModule.name} module.',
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

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => context.go('/wastage'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _isLoading ? null : _saveWastage,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(_isEditing ? 'Update Wastage' : 'Create Wastage'),
          ),
        ),
      ],
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  String _getApproxKgText() {
    final weight = double.tryParse(_approxKgController.text) ?? 0;
    return '${weight.toStringAsFixed(1)} kg';
  }

  String _getUnitsText() {
    final units = int.tryParse(_unitsController.text) ?? 0;
    return '$units units';
  }

  void _saveWastage() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final wastage = Wastage(
        id: _isEditing ? _originalWastage!.id : DateTime.now().millisecondsSinceEpoch.toString(),
        date: _selectedDate,
        module: _selectedModule,
        reason: _reasonController.text.trim(),
        approxKg: double.tryParse(_approxKgController.text) ?? 0,
        units: int.tryParse(_unitsController.text) ?? 0,
        notes: _notesController.text.trim(),
        createdAt: _isEditing ? _originalWastage!.createdAt : DateTime.now(),
      );

      if (_isEditing) {
        await _wastageRepo.updateWastage(wastage);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Wastage record updated successfully')),
        );
      } else {
        await _wastageRepo.addWastage(wastage);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Wastage record created successfully')),
        );
      }

      context.go('/wastage');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Wastage Record'),
        content: Text('Are you sure you want to delete wastage record for "${_originalWastage!.reason}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _wastageRepo.deleteWastage(_originalWastage!.id);
              Navigator.of(context).pop();
              context.go('/wastage');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Wastage record for "${_originalWastage!.reason}" deleted successfully')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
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

  @override
  void dispose() {
    _reasonController.dispose();
    _notesController.dispose();
    _approxKgController.dispose();
    _unitsController.dispose();
    super.dispose();
  }
}
