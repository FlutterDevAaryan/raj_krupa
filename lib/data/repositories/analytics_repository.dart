import '../models/user.dart';
import '../models/fabric_roll.dart';
import '../models/garment.dart';
import '../models/task.dart';
import '../models/sales_order.dart';
import '../models/wastage.dart';
import 'fabric_repository.dart';
import 'garment_repository.dart';
import 'task_repository.dart';
import 'sales_repository.dart';
import 'wastage_repository.dart';
import 'people_repository.dart';
import 'stock_repository.dart';

class AnalyticsRepository {
  static final AnalyticsRepository _instance = AnalyticsRepository._internal();
  factory AnalyticsRepository() => _instance;
  AnalyticsRepository._internal();

  final FabricRepository _fabricRepo = FabricRepository();
  final GarmentRepository _garmentRepo = GarmentRepository();
  final TaskRepository _taskRepo = TaskRepository();
  final SalesRepository _salesRepo = SalesRepository();
  final WastageRepository _wastageRepo = WastageRepository();
  final PeopleRepository _peopleRepo = PeopleRepository();
  final StockRepository _stockRepo = StockRepository();

  // Fabric process distribution (pie chart data)
  Map<String, double> getFabricProcessDistribution() {
    final distribution = _fabricRepo.getProcessStageDistribution();
    final Map<String, double> pieData = {};
    
    for (final entry in distribution.entries) {
      pieData[entry.key.name.toUpperCase()] = entry.value.toDouble();
    }
    
    return pieData;
  }

  // Garment process throughput over time (line chart data)
  List<Map<String, dynamic>> getGarmentProcessThroughput() {
    final distribution = _garmentRepo.getProcessStageDistribution();
    final List<Map<String, dynamic>> lineData = [];
    
    for (final entry in distribution.entries) {
      lineData.add({
        'stage': entry.key.name.toUpperCase(),
        'count': entry.value,
        'date': DateTime.now().subtract(Duration(days: entry.value * 2)),
      });
    }
    
    return lineData;
  }

  // Sales vs Wastage (bar chart data)
  Map<String, double> getSalesVsWastage() {
    final totalSales = _salesRepo.getTotalSalesValue();
    final totalWastageKg = _wastageRepo.getTotalWastageKg();
    final totalWastageUnits = _wastageRepo.getTotalWastageUnits();
    
    return {
      'Sales (₹)': totalSales,
      'Wastage (Kg)': totalWastageKg,
      'Wastage (Units)': totalWastageUnits.toDouble(),
    };
  }

  // People count by role (bar chart data)
  Map<String, double> getPeopleCountByRole() {
    final distribution = _peopleRepo.getRoleDistribution();
    final Map<String, double> barData = {};
    
    for (final entry in distribution.entries) {
      barData[entry.key.name.toUpperCase()] = entry.value.toDouble();
    }
    
    return barData;
  }

  // Stock distribution
  Map<String, double> getStockDistribution() {
    final distribution = _stockRepo.getStockByType();
    final Map<String, double> stockData = {};
    
    for (final entry in distribution.entries) {
      stockData[entry.key.toUpperCase()] = entry.value.toDouble();
    }
    
    return stockData;
  }

  // Task status distribution
  Map<String, double> getTaskStatusDistribution() {
    final Map<String, double> taskData = {};
    
    for (final status in TaskStatus.values) {
      final count = _taskRepo.getTasksByStatusCount(status);
      taskData[status.name.toUpperCase()] = count.toDouble();
    }
    
    return taskData;
  }

  // Task priority distribution
  Map<String, double> getTaskPriorityDistribution() {
    final distribution = _taskRepo.getPriorityDistribution();
    final Map<String, double> priorityData = {};
    
    for (final entry in distribution.entries) {
      priorityData[entry.key.name.toUpperCase()] = entry.value.toDouble();
    }
    
    return priorityData;
  }

  // Customer sales distribution
  Map<String, double> getCustomerSalesDistribution() {
    return _salesRepo.getCustomerSalesDistribution();
  }

  // Wastage by module
  Map<String, double> getWastageByModule() {
    final kgDistribution = _wastageRepo.getWastageKgByModule();
    final Map<String, double> wastageData = {};
    
    for (final entry in kgDistribution.entries) {
      wastageData[entry.key.name.toUpperCase()] = entry.value;
    }
    
    return wastageData;
  }

  // Dashboard summary statistics
  Map<String, int> getDashboardSummary() {
    return {
      'Total Fabric Rolls': _fabricRepo.getTotalFabricRolls(),
      'Total Garments': _garmentRepo.getTotalGarments(),
      'Total Tasks': _taskRepo.getTotalTasks(),
      'Total Sales Orders': _salesRepo.getTotalSalesOrders(),
      'Total Users': _peopleRepo.getTotalUsers(),
      'Total Stock Items': _stockRepo.getTotalStockItems(),
      'Total Wastage Records': _wastageRepo.getTotalWastageRecords(),
    };
  }

  // Recent activity data
  List<Map<String, dynamic>> getRecentActivity() {
    final List<Map<String, dynamic>> activities = [];
    
    // Add recent sales
    final recentSales = _salesRepo.getAllSalesOrders()
        .take(3)
        .map((sale) => {
          'type': 'Sales Order',
          'title': 'Order ${sale.soNo}',
          'subtitle': sale.customer,
          'date': sale.date,
          'value': sale.total,
        })
        .toList();
    activities.addAll(recentSales);
    
    // Add recent tasks
    final recentTasks = _taskRepo.getAllTasks()
        .take(3)
        .map((task) => {
          'type': 'Task',
          'title': task.title,
          'subtitle': task.moduleTag.name,
          'date': task.createdAt,
          'value': task.priority.index.toDouble(),
        })
        .toList();
    activities.addAll(recentTasks);
    
    // Sort by date
    activities.sort((a, b) => b['date'].compareTo(a['date']));
    
    return activities.take(6).toList();
  }

  // Data range for charts
  String getDataRange() {
    final now = DateTime.now();
    final startDate = now.subtract(const Duration(days: 30));
    
    return '${startDate.day.toString().padLeft(2, '0')}/${startDate.month.toString().padLeft(2, '0')} - '
           '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}';
  }
}
