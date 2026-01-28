import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:raj_krupa/data/repositories/stock_repository.dart';
import 'package:raj_krupa/data/repositories/fabric_repository.dart';
import 'package:raj_krupa/data/repositories/garment_repository.dart';
import 'package:raj_krupa/providers/app_provider.dart';
import 'package:raj_krupa/theme/app_theme.dart';
import 'package:raj_krupa/widgets/base_screen.dart';
import 'package:raj_krupa/widgets/statistic_card.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  final StockRepository _stockRepo = StockRepository();
  final FabricRepository _fabricRepo = FabricRepository();
  final GarmentRepository _garmentRepo = GarmentRepository();
  bool _isLoading = true;
  Map<String, dynamic> _stockData = {};

  @override
  void initState() {
    super.initState();
    _loadStockData();
  }

  Future<void> _loadStockData() async {
    try {
      final stockItems = _stockRepo.getAllStockItems();
      final fabricRolls = _fabricRepo.getAllFabricRolls();
      final garments = _garmentRepo.getAllGarments();
      
      setState(() {
        _stockData = {
          'stock': {
            'total': stockItems.length,
            'fabric': _stockRepo.getTotalFabricStock(),
            'garment': _stockRepo.getTotalGarmentStock(),
          },
          'fabric': {
            'total': fabricRolls.length,
            'available': fabricRolls.where((r) => r.status.name == 'available').length,
            'inProcess': fabricRolls.where((r) => r.status.name == 'inProcess').length,
          },
          'garment': {
            'total': garments.length,
            'inProduction': garments.where((g) => g.status.name == 'inProduction').length,
            'completed': garments.where((g) => g.status.name == 'completed').length,
          },
        };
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
    final currentUser = appProvider.currentUser;
    
    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return BaseScreen(
      title: 'Stock Management',
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: _loadStockData,
        ),
      ],
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stock Overview
                  _buildStockOverview()
                      .animate()
                      .fadeIn(duration: 600.ms)
                      .slideY(begin: 0.3, end: 0),
                  
                  const SizedBox(height: 24),
                  
                  // Fabric Stock
                  _buildFabricStock()
                      .animate()
                      .fadeIn(delay: 200.ms, duration: 600.ms)
                      .slideY(begin: 0.3, end: 0),
                  
                  const SizedBox(height: 24),
                  
                  // Garment Stock
                  _buildGarmentStock()
                      .animate()
                      .fadeIn(delay: 400.ms, duration: 600.ms)
                      .slideY(begin: 0.3, end: 0),
                  
                  const SizedBox(height: 24),
                  
                  // Recent Activities
                  _buildRecentActivities()
                      .animate()
                      .fadeIn(delay: 600.ms, duration: 600.ms)
                      .slideY(begin: 0.3, end: 0),
                ],
              ),
            ),
    );
  }

  Widget _buildStockOverview() {
    final stock = _stockData['stock'] ?? {};
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Stock Overview',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: StatisticCard(
                    title: 'Total Fabric Rolls',
                    value: (stock['totalFabricRolls'] ?? 0).toString(),
                    icon: Icons.inventory_2,
                    color: Colors.blue,
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: StatisticCard(
                    title: 'Total Garments',
                    value: (stock['totalGarments'] ?? 0).toString(),
                    icon: Icons.checkroom,
                    color: Colors.green,
                    onTap: () {},
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: StatisticCard(
                    title: 'In Production',
                    value: (stock['inProduction'] ?? 0).toString(),
                    icon: Icons.engineering,
                    color: Colors.orange,
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: StatisticCard(
                    title: 'Ready for Sale',
                    value: (stock['readyForSale'] ?? 0).toString(),
                    icon: Icons.shopping_cart,
                    color: Colors.purple,
                    onTap: () {},
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFabricStock() {
    final fabric = _stockData['fabric'] ?? {};
    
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
                  'Fabric Stock',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStockItem(
                    'Available',
                    (fabric['available'] ?? 0).toString(),
                    Colors.green,
                    Icons.inventory,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStockItem(
                    'In Process',
                    (fabric['inProcess'] ?? 0).toString(),
                    Colors.blue,
                    Icons.engineering,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStockItem(
                    'Completed',
                    (fabric['completed'] ?? 0).toString(),
                    Colors.purple,
                    Icons.check_circle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Total fabric weight: ${(fabric['totalWeight'] ?? 0).toString()} kg',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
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

  Widget _buildGarmentStock() {
    final garment = _stockData['garment'] ?? {};
    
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
                  'Garment Stock',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStockItem(
                    'In Production',
                    (garment['inProduction'] ?? 0).toString(),
                    Colors.blue,
                    Icons.engineering,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStockItem(
                    'Completed',
                    (garment['completed'] ?? 0).toString(),
                    Colors.green,
                    Icons.check_circle,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStockItem(
                    'Sold',
                    (garment['sold'] ?? 0).toString(),
                    Colors.red,
                    Icons.sell,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Total garments: ${(garment['total'] ?? 0).toString()} pieces',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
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

  Widget _buildStockItem(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivities() {
    final activities = _stockRepo.getRecentlyUpdatedItems(24);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Activities',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (activities.isEmpty)
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.history,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No recent activities',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              )
            else
              ...activities.take(5).map((item) => ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blue,
                  child: Icon(
                    Icons.update,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                title: Text(
                  '${item.itemName} updated',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  DateFormat('MMM dd, yyyy HH:mm').format(item.lastUpdated),
                ),
                trailing: Text(
                  'Qty: ${item.quantity}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              )),
          ],
        ),
      ),
    );
  }

  Color _getActivityColor(String type) {
    switch (type) {
      case 'in':
        return Colors.green;
      case 'out':
        return Colors.red;
      case 'transfer':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getActivityIcon(String type) {
    switch (type) {
      case 'in':
        return Icons.add;
      case 'out':
        return Icons.remove;
      case 'transfer':
        return Icons.swap_horiz;
      default:
        return Icons.info;
    }
  }
}
