import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:raj_krupa/data/models/wastage.dart';
import 'package:raj_krupa/data/repositories/wastage_repository.dart';
import 'package:raj_krupa/providers/app_provider.dart';
import 'package:raj_krupa/theme/app_theme.dart';
import 'package:raj_krupa/widgets/base_screen.dart';

class WastageListScreen extends StatefulWidget {
  const WastageListScreen({super.key});

  @override
  State<WastageListScreen> createState() => _WastageListScreenState();
}

class _WastageListScreenState extends State<WastageListScreen> {
  final WastageRepository _wastageRepo = WastageRepository();
  final TextEditingController _searchController = TextEditingController();
  WastageModule? _selectedModule;
  DateTime? _selectedStartDate;
  DateTime? _selectedEndDate;
  List<Wastage> _filteredWastage = [];

  @override
  void initState() {
    super.initState();
    _filterWastage();
  }

  void _filterWastage() {
    final allWastage = _wastageRepo.getAllWastageRecords();
    _filteredWastage = allWastage.where((wastage) {
      final matchesSearch = _searchController.text.isEmpty ||
          wastage.notes.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          wastage.reason.toLowerCase().contains(_searchController.text.toLowerCase());
      
      final matchesModule = _selectedModule == null || wastage.module == _selectedModule;
      
      final matchesDateRange = (_selectedStartDate == null || wastage.date.isAfter(_selectedStartDate!)) &&
          (_selectedEndDate == null || wastage.date.isBefore(_selectedEndDate!));
      
      return matchesSearch && matchesModule && matchesDateRange;
    }).toList();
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

    return BaseScreen(
      title: 'Wastage Management',
      actions: [
        if (appProvider.canDeleteItems())
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.go('/wastage/new'),
          ),
      ],
      child: Column(
        children: [
          // Search and Filter Section
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search wastage...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  onChanged: (value) {
                    setState(() {
                      _filterWastage();
                    });
                  },
                ),
                const SizedBox(height: 16),
                
                // Filters
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<WastageModule>(
                        value: _selectedModule,
                        decoration: InputDecoration(
                          labelText: 'Module',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('All Modules'),
                          ),
                          ...WastageModule.values.map((module) => DropdownMenuItem(
                            value: module,
                            child: Text(module.name.toUpperCase()),
                          )),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedModule = value;
                            _filterWastage();
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: InkWell(
                        onTap: () => _selectDateRange(),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Date Range',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            _getDateRangeText(),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Results Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_filteredWastage.length} wastage records found',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                if (appProvider.canDeleteItems())
                  TextButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Add Wastage'),
                    onPressed: () => context.go('/wastage/new'),
                  ),
              ],
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Wastage List
          Expanded(
            child: _filteredWastage.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.delete_outline,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No wastage records found',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try adjusting your search or filters',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredWastage.length,
                    itemBuilder: (context, index) {
                      final wastage = _filteredWastage[index];
                      return _buildWastageCard(wastage, appProvider)
                          .animate()
                          .fadeIn(delay: (index * 50).ms, duration: 400.ms)
                          .slideX(begin: 0.1, end: 0);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildWastageCard(Wastage wastage, AppProvider appProvider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => context.go('/wastage/${wastage.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Reason and Module
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        wastage.reason,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        wastage.notes,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                _buildModuleChip(wastage.module),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Wastage Details
            Row(
              children: [
                Expanded(
                  child: _buildDetailItem('Approx Kg', '${wastage.approxKg} kg'),
                ),
                Expanded(
                  child: _buildDetailItem('Units', '${wastage.units} units'),
                ),
                Expanded(
                  child: _buildDetailItem('Date', 
                    DateFormat('MMM dd, yyyy').format(wastage.date)),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Additional Details
            Row(
              children: [
                Expanded(
                  child: _buildDetailItem('Module', wastage.module.name.toUpperCase()),
                ),
                Expanded(
                  child: _buildDetailItem('Created', 
                    DateFormat('MMM dd, yyyy').format(wastage.createdAt)),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => context.go('/wastage/${wastage.id}'),
                  child: const Text('View Details'),
                ),
                if (appProvider.canDeleteItems()) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => context.go('/wastage/${wastage.id}/edit'),
                    child: const Text('Edit'),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => _showDeleteDialog(wastage),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    child: const Text('Delete'),
                  ),
                ],
              ],
            ),
          ],
        ),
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
        const SizedBox(height: 2),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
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

  String _getDateRangeText() {
    if (_selectedStartDate == null && _selectedEndDate == null) {
      return 'All Dates';
    } else if (_selectedStartDate != null && _selectedEndDate != null) {
      return '${DateFormat('MMM dd').format(_selectedStartDate!)} - ${DateFormat('MMM dd').format(_selectedEndDate!)}';
    } else if (_selectedStartDate != null) {
      return 'From ${DateFormat('MMM dd').format(_selectedStartDate!)}';
    } else {
      return 'Until ${DateFormat('MMM dd').format(_selectedEndDate!)}';
    }
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _selectedStartDate != null && _selectedEndDate != null
          ? DateTimeRange(start: _selectedStartDate!, end: _selectedEndDate!)
          : null,
    );
    
    if (picked != null) {
      setState(() {
        _selectedStartDate = picked.start;
        _selectedEndDate = picked.end;
        _filterWastage();
      });
    }
  }

  void _showDeleteDialog(Wastage wastage) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Wastage Record'),
        content: Text('Are you sure you want to delete wastage record for "${wastage.reason}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _wastageRepo.deleteWastage(wastage.id);
              Navigator.of(context).pop();
              setState(() {
                _filterWastage();
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Wastage record for "${wastage.reason}" deleted successfully')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
