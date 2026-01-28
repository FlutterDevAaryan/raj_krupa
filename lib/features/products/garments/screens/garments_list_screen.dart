import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:raj_krupa/data/models/garment.dart';
import 'package:raj_krupa/data/repositories/garment_repository.dart';
import 'package:raj_krupa/providers/app_provider.dart';
import 'package:raj_krupa/theme/app_theme.dart';
import 'package:raj_krupa/widgets/base_screen.dart';

class GarmentsListScreen extends StatefulWidget {
  const GarmentsListScreen({super.key});

  @override
  State<GarmentsListScreen> createState() => _GarmentsListScreenState();
}

class _GarmentsListScreenState extends State<GarmentsListScreen> {
  final GarmentRepository _garmentRepo = GarmentRepository();
  final TextEditingController _searchController = TextEditingController();
  GarmentStatus? _selectedStatus;
  GarmentProcessStage? _selectedStage;
  List<Garment> _filteredGarments = [];

  @override
  void initState() {
    super.initState();
    _filterGarments();
  }

  void _filterGarments() {
    final allGarments = _garmentRepo.getAllGarments();
    _filteredGarments = allGarments.where((garment) {
      final matchesSearch = _searchController.text.isEmpty ||
          garment.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          garment.garmentId.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          garment.category.toLowerCase().contains(_searchController.text.toLowerCase());
      
      final matchesStatus = _selectedStatus == null || garment.status == _selectedStatus;
      final matchesStage = _selectedStage == null || garment.processStage == _selectedStage;
      
      return matchesSearch && matchesStatus && matchesStage;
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
      title: 'Garments Management',
      actions: [
        if (appProvider.canDeleteItems())
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.go('/garments/new'),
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
                    hintText: 'Search garments...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  onChanged: (value) {
                    setState(() {
                      _filterGarments();
                    });
                  },
                ),
                const SizedBox(height: 16),
                
                // Filters
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<GarmentStatus>(
                        value: _selectedStatus,
                        decoration: InputDecoration(
                          labelText: 'Status',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('All Status'),
                          ),
                          ...GarmentStatus.values.map((status) => DropdownMenuItem(
                            value: status,
                            child: Text(status.name.toUpperCase()),
                          )),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedStatus = value;
                            _filterGarments();
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<GarmentProcessStage>(
                        value: _selectedStage,
                        decoration: InputDecoration(
                          labelText: 'Process Stage',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('All Stages'),
                          ),
                          ...GarmentProcessStage.values.map((stage) => DropdownMenuItem(
                            value: stage,
                            child: Text(stage.name.toUpperCase()),
                          )),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedStage = value;
                            _filterGarments();
                          });
                        },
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
                  '${_filteredGarments.length} garments found',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                if (appProvider.canDeleteItems())
                  TextButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Add Garment'),
                    onPressed: () => context.go('/garments/new'),
                  ),
              ],
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Garments List
          Expanded(
            child: _filteredGarments.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.checkroom_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No garments found',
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
                    itemCount: _filteredGarments.length,
                    itemBuilder: (context, index) {
                      final garment = _filteredGarments[index];
                      return _buildGarmentCard(garment, appProvider)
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

  Widget _buildGarmentCard(Garment garment, AppProvider appProvider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => context.go('/garments/${garment.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Name and Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    garment.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _buildStatusChip(garment.status),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Style Code and Category
            Row(
              children: [
                Expanded(
                  child: _buildDetailItem('Garment ID', garment.garmentId),
                ),
                Expanded(
                  child: _buildDetailItem('Category', garment.category),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Specifications
            Row(
              children: [
                Expanded(
                  child: _buildDetailItem('Size Range', garment.sizeRange),
                ),
                Expanded(
                  child: _buildDetailItem('Source Roll', garment.sourceRollNo),
                ),
                Expanded(
                  child: _buildDetailItem('Quantity', garment.qty.toString()),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Process Stage
            Row(
              children: [
                Icon(
                  Icons.timeline,
                  size: 16,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 8),
                Text(
                  'Process Stage:',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(width: 8),
                _buildProcessStageChip(garment.processStage),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Date
            Row(
              children: [
                Expanded(
                  child: _buildDetailItem('Created', 
                    DateFormat('MMM dd').format(garment.createdAt)),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => context.go('/garments/${garment.id}'),
                  child: const Text('View Details'),
                ),
                if (appProvider.canDeleteItems()) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => context.go('/garments/${garment.id}/edit'),
                    child: const Text('Edit'),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => _showDeleteDialog(garment),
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

  Widget _buildStatusChip(GarmentStatus status) {
    Color color;
    IconData icon;
    
    switch (status) {
      case GarmentStatus.inProduction:
        color = Colors.blue;
        icon = Icons.engineering;
        break;
      case GarmentStatus.completed:
        color = Colors.green;
        icon = Icons.check_circle;
        break;
      case GarmentStatus.discontinued:
        color = Colors.orange;
        icon = Icons.verified;
        break;
      case GarmentStatus.sold:
        color = Colors.purple;
        icon = Icons.shopping_cart;
        break;
      case GarmentStatus.sold:
        color = Colors.red;
        icon = Icons.sell;
        break;
    }
    
    return Chip(
      label: Text(
        status.name.replaceAll('_', ' ').toUpperCase(),
        style: const TextStyle(fontSize: 10, color: Colors.white),
      ),
      backgroundColor: color,
      avatar: Icon(icon, color: Colors.white, size: 12),
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  Widget _buildProcessStageChip(GarmentProcessStage stage) {
    Color color;
    IconData icon;
    
    switch (stage) {
      case GarmentProcessStage.design:
        color = Colors.indigo;
        icon = Icons.design_services;
        break;
      case GarmentProcessStage.cutting:
        color = Colors.blue;
        icon = Icons.content_cut;
        break;
      case GarmentProcessStage.sewing:
        color = Colors.green;
        icon = Icons.add;
        break;
      case GarmentProcessStage.embroidery:
        color = Colors.orange;
        icon = Icons.brush;
        break;
      case GarmentProcessStage.printing:
        color = Colors.purple;
        icon = Icons.print;
        break;
      case GarmentProcessStage.laboratory:
        color = Colors.teal;
        icon = Icons.science;
        break;
    }
    
    return Chip(
      label: Text(
        stage.name.replaceAll('_', ' ').toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide(color: color),
      avatar: Icon(icon, color: color, size: 12),
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  void _showDeleteDialog(Garment garment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Garment'),
        content: Text('Are you sure you want to delete ${garment.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _garmentRepo.deleteGarment(garment.id);
              Navigator.of(context).pop();
              setState(() {
                _filterGarments();
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${garment.name} deleted successfully')),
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
