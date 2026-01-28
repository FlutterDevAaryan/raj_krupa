import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:raj_krupa/data/models/fabric_roll.dart';
import 'package:raj_krupa/data/repositories/fabric_repository.dart';
import 'package:raj_krupa/providers/app_provider.dart';
import 'package:raj_krupa/theme/app_theme.dart';

class FabricFormScreen extends StatefulWidget {
  final String? id;
  
  const FabricFormScreen({super.key, this.id});

  @override
  State<FabricFormScreen> createState() => _FabricFormScreenState();
}

class _FabricFormScreenState extends State<FabricFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _rollNoController = TextEditingController();
  final _shadeController = TextEditingController();
  final _styleCodeController = TextEditingController();
  final _widthController = TextEditingController();
  final _weightController = TextEditingController();
  
  FabricStatus _selectedStatus = FabricStatus.available;
  FabricProcessStage _selectedStage = FabricProcessStage.lab;
  DateTime _purchaseDate = DateTime.now();
  bool _isLoading = false;
  bool _isEditing = false;
  FabricRoll? _existingFabric;

  final FabricRepository _fabricRepo = FabricRepository();

  @override
  void initState() {
    super.initState();
    _isEditing = widget.id != null;
    if (_isEditing) {
      _loadFabricData();
    }
  }

  Future<void> _loadFabricData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final fabric = _fabricRepo.getFabricRollById(widget.id!);
      if (fabric != null) {
        _existingFabric = fabric;
        _rollNoController.text = fabric.rollNo;
        _shadeController.text = fabric.shade;
        _styleCodeController.text = fabric.styleCode;
        _widthController.text = fabric.width.toString();
        _weightController.text = fabric.weightKg.toString();
        _selectedStatus = fabric.status;
        _selectedStage = fabric.processStage;
        _purchaseDate = fabric.purchaseDate;
      }
    } catch (e) {
      // Handle error
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    
    if (!appProvider.canDeleteItems()) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Access Denied'),
        ),
        body: const Center(
          child: Text('You do not have permission to manage fabric rolls.'),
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
            Text(_isEditing ? 'Edit Fabric Roll' : 'Add Fabric Roll'),
          ],
        ),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _showDeleteDialog,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Section
                    _buildHeaderSection()
                        .animate()
                        .fadeIn(duration: 600.ms)
                        .slideY(begin: 0.3, end: 0),
                    
                    const SizedBox(height: 24),
                    
                    // Batch Identity
                    _buildBatchIdentitySection()
                        .animate()
                        .fadeIn(delay: 200.ms, duration: 600.ms)
                        .slideY(begin: 0.3, end: 0),
                    
                    const SizedBox(height: 24),
                    
                    // Fabric Specifications
                    _buildSpecificationsSection()
                        .animate()
                        .fadeIn(delay: 400.ms, duration: 600.ms)
                        .slideY(begin: 0.3, end: 0),
                    
                    const SizedBox(height: 24),
                    
                    // Status and Process
                    _buildStatusProcessSection()
                        .animate()
                        .fadeIn(delay: 600.ms, duration: 600.ms)
                        .slideY(begin: 0.3, end: 0),
                    
                    const SizedBox(height: 32),
                    
                    // Action Buttons
                    _buildActionButtons()
                        .animate()
                        .fadeIn(delay: 800.ms, duration: 600.ms)
                        .slideY(begin: 0.3, end: 0),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeaderSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.inventory_2,
              size: 64,
              color: AppTheme.primaryColor,
            ),
            const SizedBox(height: 16),
            Text(
              _isEditing ? 'Edit Fabric Roll' : 'Add New Fabric Roll',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _isEditing 
                  ? 'Update the fabric roll information below'
                  : 'Fill in the details to add a new fabric roll',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBatchIdentitySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Batch Identity',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            // Roll Number
            TextFormField(
              controller: _rollNoController,
              decoration: InputDecoration(
                labelText: 'Roll Number',
                hintText: 'Enter roll number',
                prefixIcon: const Icon(Icons.tag),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a roll number';
                }
                return null;
              },
            ),
            
            const SizedBox(height: 16),
            
            // Shade
            TextFormField(
              controller: _shadeController,
              decoration: InputDecoration(
                labelText: 'Shade',
                hintText: 'Enter shade name',
                prefixIcon: const Icon(Icons.color_lens),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a shade';
                }
                return null;
              },
            ),
            
            const SizedBox(height: 16),
            
            // Style Code
            TextFormField(
              controller: _styleCodeController,
              decoration: InputDecoration(
                labelText: 'Style Code',
                hintText: 'Enter style code',
                prefixIcon: const Icon(Icons.style),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a style code';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecificationsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Fabric Specifications',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _widthController,
                    decoration: InputDecoration(
                      labelText: 'Width (cm)',
                      hintText: 'Enter width',
                      prefixIcon: const Icon(Icons.straighten),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter width';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Please enter a valid number';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _weightController,
                    decoration: InputDecoration(
                      labelText: 'Weight (kg)',
                      hintText: 'Enter weight',
                      prefixIcon: const Icon(Icons.scale),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter weight';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Please enter a valid number';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Purchase Date
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _purchaseDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  setState(() {
                    _purchaseDate = date;
                  });
                }
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Purchase Date',
                  prefixIcon: const Icon(Icons.calendar_today),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  '${_purchaseDate.day}/${_purchaseDate.month}/${_purchaseDate.year}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusProcessSection() {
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
            const SizedBox(height: 20),
            
            // Status Selection
            Text(
              'Status',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<FabricStatus>(
              value: _selectedStatus,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              items: FabricStatus.values.map((status) => DropdownMenuItem(
                value: status,
                child: Row(
                  children: [
                    Icon(
                      _getStatusIcon(status),
                      color: _getStatusColor(status),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(status.name.replaceAll('_', ' ').toUpperCase()),
                  ],
                ),
              )).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedStatus = value;
                  });
                }
              },
            ),
            
            const SizedBox(height: 20),
            
            // Process Stage Selection
            Text(
              'Process Stage',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<FabricProcessStage>(
              value: _selectedStage,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              items: FabricProcessStage.values.map((stage) => DropdownMenuItem(
                value: stage,
                child: Row(
                  children: [
                    Icon(
                      _getStageIcon(stage),
                      color: _getStageColor(stage),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(stage.name.toUpperCase()),
                  ],
                ),
              )).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedStage = value;
                  });
                }
              },
            ),
            
            const SizedBox(height: 16),
            
            // Stage Description
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getStageColor(_selectedStage).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _getStageColor(_selectedStage)),
              ),
              child: Row(
                children: [
                  Icon(
                    _getStageIcon(_selectedStage),
                    color: _getStageColor(_selectedStage),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _getStageDescription(_selectedStage),
                      style: TextStyle(
                        color: _getStageColor(_selectedStage),
                        fontWeight: FontWeight.w500,
                      ),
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
            onPressed: () => context.go('/fabric'),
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
            onPressed: _isLoading ? null : _saveFabric,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(_isEditing ? 'Update' : 'Create'),
          ),
        ),
      ],
    );
  }

  Future<void> _saveFabric() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final fabric = FabricRoll(
        id: _isEditing ? widget.id! : DateTime.now().millisecondsSinceEpoch.toString(),
        rollNo: _rollNoController.text.trim(),
        shade: _shadeController.text.trim(),
        styleCode: _styleCodeController.text.trim(),
        width: double.parse(_widthController.text),
        weightKg: double.parse(_weightController.text),
        status: _selectedStatus,
        processStage: _selectedStage,
        purchaseDate: _purchaseDate,
        createdAt: _isEditing ? _existingFabric!.createdAt : DateTime.now(),
      );

      if (_isEditing) {
        await _fabricRepo.updateFabricRoll(fabric);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fabric roll updated successfully')),
        );
      } else {
        await _fabricRepo.addFabricRoll(fabric);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fabric roll created successfully')),
        );
      }

      context.go('/fabric');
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
        title: const Text('Delete Fabric Roll'),
        content: Text('Are you sure you want to delete roll ${_existingFabric?.rollNo}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              setState(() {
                _isLoading = true;
              });
              
              try {
                await _fabricRepo.deleteFabricRoll(widget.id!);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Fabric roll deleted successfully')),
                );
                context.go('/fabric');
              } catch (e) {
                setState(() {
                  _isLoading = false;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: ${e.toString()}')),
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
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
        return 'Testing and analysis phase';
      case FabricProcessStage.knitting:
        return 'Yarn to fabric conversion';
      case FabricProcessStage.dyeing:
        return 'Color application process';
      case FabricProcessStage.printing:
        return 'Pattern and design application';
      case FabricProcessStage.quality:
        return 'Final inspection and quality check';
    }
  }

  @override
  void dispose() {
    _rollNoController.dispose();
    _shadeController.dispose();
    _styleCodeController.dispose();
    _widthController.dispose();
    _weightController.dispose();
    super.dispose();
  }
}
