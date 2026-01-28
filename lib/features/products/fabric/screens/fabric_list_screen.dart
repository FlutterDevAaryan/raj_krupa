import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:raj_krupa/data/models/fabric_roll.dart';
import 'package:raj_krupa/data/repositories/fabric_repository.dart';
import 'package:raj_krupa/providers/app_provider.dart';
import 'package:raj_krupa/theme/app_theme.dart';
import 'package:raj_krupa/widgets/base_screen.dart';
import 'package:raj_krupa/widgets/batch_identity_widget.dart';

class FabricListScreen extends StatefulWidget {
  const FabricListScreen({super.key});

  @override
  State<FabricListScreen> createState() => _FabricListScreenState();
}

class _FabricListScreenState extends State<FabricListScreen> {
  final FabricRepository _fabricRepo = FabricRepository();
  final TextEditingController _searchController = TextEditingController();
  FabricStatus? _selectedStatus;
  FabricProcessStage? _selectedStage;
  List<FabricRoll> _filteredFabric = [];

  @override
  void initState() {
    super.initState();
    _filterFabric();
  }

  void _filterFabric() {
    final allFabric = _fabricRepo.getAllFabricRolls();
    _filteredFabric = allFabric.where((fabric) {
      final matchesSearch = _searchController.text.isEmpty ||
          fabric.rollNo.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          fabric.shade.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          fabric.styleCode.toLowerCase().contains(_searchController.text.toLowerCase());
      
      final matchesStatus = _selectedStatus == null || fabric.status == _selectedStatus;
      final matchesStage = _selectedStage == null || fabric.processStage == _selectedStage;
      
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
      title: 'Fabric Management',
      actions: [
        if (appProvider.canDeleteItems())
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.go('/fabric/new'),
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
                    hintText: 'Search fabric rolls...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  onChanged: (value) {
                    setState(() {
                      _filterFabric();
                    });
                  },
                ),
                const SizedBox(height: 16),
                
                // Filters
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<FabricStatus>(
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
                          ...FabricStatus.values.map((status) => DropdownMenuItem(
                            value: status,
                            child: Text(status.name.toUpperCase()),
                          )),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedStatus = value;
                            _filterFabric();
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<FabricProcessStage>(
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
                          ...FabricProcessStage.values.map((stage) => DropdownMenuItem(
                            value: stage,
                            child: Text(stage.name.toUpperCase()),
                          )),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedStage = value;
                            _filterFabric();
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
                  '${_filteredFabric.length} fabric rolls found',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                if (appProvider.canDeleteItems())
                  TextButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Add Fabric'),
                    onPressed: () => context.go('/fabric/new'),
                  ),
              ],
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Fabric List
          Expanded(
            child: _filteredFabric.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No fabric rolls found',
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
                    itemCount: _filteredFabric.length,
                    itemBuilder: (context, index) {
                      final fabric = _filteredFabric[index];
                      return _buildFabricCard(fabric, appProvider)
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

  Widget _buildFabricCard(FabricRoll fabric, AppProvider appProvider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => context.go('/fabric/${fabric.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Roll No and Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Roll: ${fabric.rollNo}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _buildStatusChip(fabric.status),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Batch Identity
            BatchIdentityWidget(
              rollNo: fabric.rollNo,
              shade: fabric.shade,
              styleCode: fabric.styleCode,
              isCompact: true,
            ),
            
            const SizedBox(height: 12),
            
            // Fabric Details
            Row(
              children: [
                Expanded(
                  child: _buildDetailItem('Width', '${fabric.width} cm'),
                ),
                Expanded(
                  child: _buildDetailItem('Weight', '${fabric.weightKg} kg'),
                ),
                Expanded(
                  child: _buildDetailItem('Purchase Date', 
                    DateFormat('MMM dd').format(fabric.purchaseDate)),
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
                _buildProcessStageChip(fabric.processStage),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => context.go('/fabric/${fabric.id}'),
                  child: const Text('View Details'),
                ),
                if (appProvider.canDeleteItems()) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => context.go('/fabric/${fabric.id}/edit'),
                    child: const Text('Edit'),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => _showDeleteDialog(fabric),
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

  Widget _buildStatusChip(FabricStatus status) {
    Color color;
    IconData icon;
    
    switch (status) {
      case FabricStatus.available:
        color = Colors.green;
        icon = Icons.inventory;
        break;
      case FabricStatus.inProcess:
        color = Colors.blue;
        icon = Icons.engineering;
        break;
      case FabricStatus.completed:
        color = Colors.purple;
        icon = Icons.check_circle;
        break;
      case FabricStatus.sold:
        color = Colors.red;
        icon = Icons.error;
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

  Widget _buildProcessStageChip(FabricProcessStage stage) {
    Color color;
    IconData icon;
    
    switch (stage) {
      case FabricProcessStage.lab:
        color = Colors.blue;
        icon = Icons.science;
        break;
      case FabricProcessStage.knitting:
        color = Colors.green;
        icon = Icons.texture;
        break;
      case FabricProcessStage.dyeing:
        color = Colors.orange;
        icon = Icons.color_lens;
        break;
      case FabricProcessStage.printing:
        color = Colors.purple;
        icon = Icons.print;
        break;
      case FabricProcessStage.quality:
        color = Colors.teal;
        icon = Icons.verified;
        break;
    }
    
    return Chip(
      label: Text(
        stage.name.toUpperCase(),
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

  void _showDeleteDialog(FabricRoll fabric) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Fabric Roll'),
        content: Text('Are you sure you want to delete roll ${fabric.rollNo}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _fabricRepo.deleteFabricRoll(fabric.id);
              Navigator.of(context).pop();
              setState(() {
                _filterFabric();
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Roll ${fabric.rollNo} deleted successfully')),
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
