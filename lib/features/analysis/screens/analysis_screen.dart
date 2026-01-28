import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:raj_krupa/data/repositories/analytics_repository.dart';
import 'package:raj_krupa/data/repositories/fabric_repository.dart';
import 'package:raj_krupa/data/repositories/garment_repository.dart';
import 'package:raj_krupa/data/repositories/sales_repository.dart';
import 'package:raj_krupa/data/repositories/wastage_repository.dart';
import 'package:raj_krupa/providers/app_provider.dart';
import 'package:raj_krupa/theme/app_theme.dart';
import 'package:raj_krupa/widgets/statistic_card.dart';
import 'package:raj_krupa/widgets/chart_widget.dart';
import 'package:raj_krupa/widgets/base_screen.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  final AnalyticsRepository _analyticsRepo = AnalyticsRepository();
  final FabricRepository _fabricRepo = FabricRepository();
  final GarmentRepository _garmentRepo = GarmentRepository();
  final SalesRepository _salesRepo = SalesRepository();
  final WastageRepository _wastageRepo = WastageRepository();
  
  String _selectedPeriod = 'month';
  DateTime _selectedDate = DateTime.now();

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
      title: 'Analytics & Insights',
      actions: [
        PopupMenuButton<String>(
          onSelected: (value) {
            setState(() {
              _selectedPeriod = value;
            });
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'week',
              child: Text('This Week'),
            ),
            const PopupMenuItem(
              value: 'month',
              child: Text('This Month'),
            ),
            const PopupMenuItem(
              value: 'quarter',
              child: Text('This Quarter'),
            ),
            const PopupMenuItem(
              value: 'year',
              child: Text('This Year'),
            ),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(_getPeriodText()),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
      ],
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Key Metrics Section
            _buildKeyMetricsSection()
                .animate()
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.1, end: 0),
            
            const SizedBox(height: 24),
            
            // Production Analytics Section
            _buildProductionAnalyticsSection()
                .animate()
                .fadeIn(delay: 100.ms, duration: 400.ms)
                .slideY(begin: 0.1, end: 0),
            
            const SizedBox(height: 24),
            
            // Sales Analytics Section
            _buildSalesAnalyticsSection()
                .animate()
                .fadeIn(delay: 200.ms, duration: 400.ms)
                .slideY(begin: 0.1, end: 0),
            
            const SizedBox(height: 24),
            
            // Wastage Analysis Section
            _buildWastageAnalysisSection()
                .animate()
                .fadeIn(delay: 300.ms, duration: 400.ms)
                .slideY(begin: 0.1, end: 0),
            
            const SizedBox(height: 24),
            
            // Performance Insights Section
            _buildPerformanceInsightsSection()
                .animate()
                .fadeIn(delay: 400.ms, duration: 400.ms)
                .slideY(begin: 0.1, end: 0),
          ],
        ),
      ),
    );
  }

  Widget _buildKeyMetricsSection() {
    final totalFabricRolls = _fabricRepo.getAllFabricRolls().length;
    final totalGarments = _garmentRepo.getAllGarments().length;
    final totalSales = _salesRepo.getAllSalesOrders().length;
    final totalWastage = _wastageRepo.getAllWastageRecords().length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Key Metrics',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: StatisticCard(
                    title: 'Fabric Rolls',
                    value: totalFabricRolls.toString(),
                    icon: Icons.texture,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: StatisticCard(
                    title: 'Garments',
                    value: totalGarments.toString(),
                    icon: Icons.checkroom,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: StatisticCard(
                    title: 'Sales Orders',
                    value: totalSales.toString(),
                    icon: Icons.shopping_cart,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: StatisticCard(
                    title: 'Wastage Records',
                    value: totalWastage.toString(),
                    icon: Icons.delete_outline,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductionAnalyticsSection() {
    final fabricRolls = _fabricRepo.getAllFabricRolls();
    final garments = _garmentRepo.getAllGarments();

    // Fabric status distribution
    final fabricStatusData = <String, int>{};
    for (final roll in fabricRolls) {
      fabricStatusData[roll.status.name] = (fabricStatusData[roll.status.name] ?? 0) + 1;
    }

    // Garment status distribution
    final garmentStatusData = <String, int>{};
    for (final garment in garments) {
      garmentStatusData[garment.status.name] = (garmentStatusData[garment.status.name] ?? 0) + 1;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Production Analytics',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            // Fabric Status Chart
            SizedBox(
              height: 300,
              child: ChartWidget(
                title: 'Fabric Status Distribution',
                chartType: ChartType.pie,
                data: fabricStatusData.map((key, value) => MapEntry(key, value.toDouble())),
                dataRange: 'Current',
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Garment Status Chart
            SizedBox(
              height: 300,
              child: ChartWidget(
                title: 'Garment Status Distribution',
                chartType: ChartType.pie,
                data: garmentStatusData.map((key, value) => MapEntry(key, value.toDouble())),
                dataRange: 'Current',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSalesAnalyticsSection() {
    final orders = _salesRepo.getAllSalesOrders();
    
    // Sales by status
    final salesStatusData = <String, int>{};
    for (final order in orders) {
      salesStatusData[order.status] = (salesStatusData[order.status] ?? 0) + 1;
    }

    // Monthly sales trend (mock data)
    final monthlySalesData = <String, double>{
      'Jan': 125000,
      'Feb': 145000,
      'Mar': 135000,
      'Apr': 155000,
      'May': 165000,
      'Jun': 175000,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sales Analytics',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            // Sales Status Chart
            SizedBox(
              height: 300,
              child: ChartWidget(
                chartType: ChartType.bar,
                data: salesStatusData.map((key, value) => MapEntry(key, value.toDouble())),
                dataRange: 'Current',
                title: 'Sales Order Status',
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Monthly Sales Trend
            SizedBox(
              height: 300,
              child: ChartWidget(
                chartType: ChartType.line,
                data: monthlySalesData.map((key, value) => MapEntry(key, value.toDouble())),
                dataRange: 'Current',
                title: 'Monthly Sales Trend',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWastageAnalysisSection() {
    final wastageRecords = _wastageRepo.getAllWastageRecords();
    
    // Wastage by module
    final wastageModuleData = <String, double>{};
    for (final wastage in wastageRecords) {
      wastageModuleData[wastage.module.name] = (wastageModuleData[wastage.module.name] ?? 0) + wastage.approxKg;
    }

    // Wastage reasons
    final wastageReasonData = <String, int>{};
    for (final wastage in wastageRecords) {
      wastageReasonData[wastage.reason] = (wastageReasonData[wastage.reason] ?? 0) + 1;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Wastage Analysis',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            // Wastage by Module Chart
            SizedBox(
              height: 300,
              child: ChartWidget(
                title: 'Wastage by Module (kg)',
                dataRange: 'Current',
                chartType: ChartType.bar,
                data: wastageModuleData.map((key, value) => MapEntry(key, value.toDouble())),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Wastage Reasons Chart
            SizedBox(
              height: 300,
              child: ChartWidget(
                chartType: ChartType.pie,
                data: wastageReasonData.map((key, value) => MapEntry(key, value.toDouble())),
                dataRange: 'Current',
                title: 'Wastage Reasons',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceInsightsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Performance Insights',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            // Key Insights
            _buildInsightCard(
              'Production Efficiency',
              '85%',
              'Good',
              Icons.trending_up,
              Colors.green,
              'Production efficiency is above target. Focus on maintaining quality standards.',
            ),
            
            const SizedBox(height: 16),
            
            _buildInsightCard(
              'Wastage Rate',
              '12%',
              'High',
              Icons.trending_down,
              Colors.red,
              'Wastage rate is above acceptable levels. Review processes in dyeing and cutting.',
            ),
            
            const SizedBox(height: 16),
            
            _buildInsightCard(
              'Order Fulfillment',
              '92%',
              'Excellent',
              Icons.check_circle,
              Colors.green,
              'Order fulfillment rate is excellent. Maintain current delivery standards.',
            ),
            
            const SizedBox(height: 16),
            
            _buildInsightCard(
              'Quality Score',
              '88%',
              'Good',
              Icons.check_circle,
              Colors.blue,
              'Quality score is good but can be improved. Focus on embroidery and printing quality.',
            ),
            
            const SizedBox(height: 24),
            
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
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildRecommendationItem('• Implement stricter quality checks in dyeing process'),
                  _buildRecommendationItem('• Optimize cutting patterns to reduce fabric wastage'),
                  _buildRecommendationItem('• Train staff on proper handling procedures'),
                  _buildRecommendationItem('• Review and update standard operating procedures'),
                  _buildRecommendationItem('• Consider investing in better equipment for precision work'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightCard(String title, String value, String status, IconData icon, Color color, String description) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      value,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        status,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Colors.grey[700],
        ),
      ),
    );
  }

  String _getPeriodText() {
    switch (_selectedPeriod) {
      case 'week':
        return 'This Week';
      case 'month':
        return 'This Month';
      case 'quarter':
        return 'This Quarter';
      case 'year':
        return 'This Year';
      default:
        return 'This Month';
    }
  }
}
