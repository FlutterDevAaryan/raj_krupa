import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:raj_krupa/data/models/user.dart';
import 'package:raj_krupa/widgets/chart_widget.dart';
import 'package:raj_krupa/widgets/statistic_card.dart';
import 'package:raj_krupa/widgets/base_screen.dart';
import '../../../providers/app_provider.dart';
import '../../../data/repositories/analytics_repository.dart';
import '../../../theme/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  final String role;
  
  const DashboardScreen({super.key, required this.role});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AnalyticsRepository _analyticsRepo = AnalyticsRepository();

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final user = appProvider.currentUser;
    
    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return BaseScreen(
      title: '${user.role.name.toUpperCase()} Dashboard',
      isDashboard: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.login, color: Colors.green),
          onPressed: () => context.go('/auth/login'),
          tooltip: 'Go to Login',
        ),
        IconButton(
          icon: const Icon(Icons.logout, color: Colors.red),
          onPressed: () => _showLogoutDialog(context),
          tooltip: 'Logout',
        ),
      ],
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            Text(
              'Welcome back, ${user.name}!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            )
                .animate()
                .fadeIn(duration: 600.ms)
                .slideX(begin: -0.3, end: 0),
            
            const SizedBox(height: 8),
            
            Text(
              'Here\'s what\'s happening in your ${user.role.name} dashboard',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
            )
                .animate()
                .fadeIn(delay: 200.ms, duration: 600.ms)
                .slideX(begin: -0.3, end: 0),
            
            const SizedBox(height: 24),
            
            // Statistics Cards
            _buildStatisticsCards()
                .animate()
                .fadeIn(delay: 400.ms, duration: 600.ms)
                .slideY(begin: 0.3, end: 0),
            
            const SizedBox(height: 24),
            
            // Quick Actions
            _buildQuickActions()
                .animate()
                .fadeIn(delay: 600.ms, duration: 600.ms)
                .slideY(begin: 0.3, end: 0),
            
            const SizedBox(height: 24),
            
            // Module Overview (Owner Only)
            if (user.role.name == 'owner')
              _buildModuleOverview()
                  .animate()
                  .fadeIn(delay: 700.ms, duration: 600.ms)
                  .slideY(begin: 0.3, end: 0),
            
            const SizedBox(height: 24),
            
            // Charts Section
            if (user.role.name == 'owner')
              _buildChartsSection()
                  .animate()
                  .fadeIn(delay: 900.ms, duration: 600.ms)
                  .slideY(begin: 0.3, end: 0),
          ],
        ),
      ),

    );
  }

  Widget _buildStatisticsCards() {
    final summary = _analyticsRepo.getDashboardSummary();
    final cards = <Widget>[];
    
    // Role-based statistics
    switch (widget.role) {
      case 'owner':
        cards.addAll([
          StatisticCard(
            title: 'Total Fabric Rolls',
            value: summary['Total Fabric Rolls'].toString(),
            icon: Icons.dns,
            color: Colors.blue,
            onTap: () => context.go('/fabric'),
          ),
          StatisticCard(
            title: 'Total Garments',
            value: summary['Total Garments'].toString(),
            icon: Icons.checkroom,
            color: Colors.green,
            onTap: () => context.go('/garments'),
          ),
          StatisticCard(
            title: 'Total Sales',
            value: summary['Total Sales Orders'].toString(),
            icon: Icons.shopping_cart,
            color: Colors.orange,
            onTap: () => context.go('/sales'),
          ),
          StatisticCard(
            title: 'Total Users',
            value: summary['Total Users'].toString(),
            icon: Icons.people,
            color: Colors.purple,
            onTap: () => context.go('/people'),
          ),
        ]);
        break;
      case 'admin':
        cards.addAll([
          StatisticCard(
            title: 'Active Tasks',
            value: summary['Total Tasks'].toString(),
            icon: Icons.task,
            color: Colors.blue,
            onTap: () => context.go('/tasks'),
          ),
          StatisticCard(
            title: 'Stock Items',
            value: summary['Total Stock Items'].toString(),
            icon: Icons.inventory,
            color: Colors.green,
            onTap: () => context.go('/stock'),
          ),
          StatisticCard(
            title: 'Wastage Records',
            value: summary['Total Wastage Records'].toString(),
            icon: Icons.warning,
            color: Colors.red,
            onTap: () => context.go('/wastage'),
          ),
        ]);
        break;
      case 'staff':
        cards.addAll([
          StatisticCard(
            title: 'My Tasks',
            value: '5',
            icon: Icons.task,
            color: Colors.blue,
            onTap: () => context.go('/tasks'),
          ),
          StatisticCard(
            title: 'Stock Count',
            value: summary['Total Stock Items'].toString(),
            icon: Icons.inventory,
            color: Colors.green,
            onTap: () => context.go('/stock'),
          ),
        ]);
        break;
      case 'employee':
        cards.addAll([
          StatisticCard(
            title: 'Assigned Tasks',
            value: '3',
            icon: Icons.task,
            color: Colors.blue,
            onTap: () => context.go('/tasks'),
          ),
          StatisticCard(
            title: 'Today\'s Work',
            value: '8h',
            icon: Icons.work,
            color: Colors.green,
            onTap: () {},
          ),
        ]);
        break;
    }
    
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: cards,
    );
  }

  Widget _buildQuickActions() {
    final actions = <Widget>[];
    
    switch (widget.role) {
      case 'owner':
        actions.addAll([
          _buildActionCard('People', Icons.people, '/people'),
          _buildActionCard('Products', Icons.inventory_2, '/fabric'),
          _buildActionCard('Analysis', Icons.analytics, '/analysis'),
        ]);
        break;
      case 'admin':
        actions.addAll([
          _buildActionCard('Tasks', Icons.task, '/tasks'),
          _buildActionCard('Stock', Icons.inventory, '/stock'),
          _buildActionCard('Sales', Icons.shopping_cart, '/sales'),
        ]);
        break;
      case 'staff':
        actions.addAll([
          _buildActionCard('Tasks', Icons.task, '/tasks'),
          _buildActionCard('Stock', Icons.inventory, '/stock'),
        ]);
        break;
      case 'employee':
        actions.addAll([
          _buildActionCard('My Tasks', Icons.task, '/tasks'),
          _buildActionCard('Attendance', Icons.access_time, '/people'),
        ]);
        break;
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: actions,
        ),
      ],
    );
  }

  Widget _buildActionCard(String title, IconData icon, String route) {
    return InkWell(
      onTap: () => context.go(route),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 32,
                color: AppTheme.primaryColor,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModuleOverview() {
    final summary = _analyticsRepo.getDashboardSummary();
    
    final modules = [
      {
        'title': 'People Management',
        'icon': Icons.people,
        'color': Colors.blue,
        'route': '/people',
        'count': summary['Total Users'].toString(),
        'description': 'Manage employees, roles, and permissions',
      },
      {
        'title': 'Fabric Management',
        'icon': Icons.dns,
        'color': Colors.indigo,
        'route': '/fabric',
        'count': summary['Total Fabric Rolls'].toString(),
        'description': 'Track fabric inventory and processes',
      },
      {
        'title': 'Garment Management',
        'icon': Icons.checkroom,
        'color': Colors.green,
        'route': '/garments',
        'count': summary['Total Garments'].toString(),
        'description': 'Manage garment production and inventory',
      },
      {
        'title': 'Sales Management',
        'icon': Icons.shopping_cart,
        'color': Colors.orange,
        'route': '/sales',
        'count': summary['Total Sales Orders'].toString(),
        'description': 'Track sales orders and customer data',
      },
      {
        'title': 'Purchase Management',
        'icon': Icons.shopping_basket,
        'color': Colors.purple,
        'route': '/purchase',
        'count': '12',
        'description': 'Manage purchase orders and suppliers',
      },
      {
        'title': 'Production Management',
        'icon': Icons.factory,
        'color': Colors.teal,
        'route': '/production',
        'count': '8',
        'description': 'Track production orders and processes',
      },
      {
        'title': 'Task Management',
        'icon': Icons.task,
        'color': Colors.amber,
        'route': '/tasks',
        'count': summary['Total Tasks'].toString(),
        'description': 'Assign and track tasks across teams',
      },
      {
        'title': 'Leave Management',
        'icon': Icons.event_busy,
        'color': Colors.pink,
        'route': '/leave',
        'count': '15',
        'description': 'Manage employee leave requests',
      },
      {
        'title': 'Stock Management',
        'icon': Icons.inventory,
        'color': Colors.brown,
        'route': '/stock',
        'count': summary['Total Stock Items'].toString(),
        'description': 'Track stock levels and movements',
      },
      {
        'title': 'Wastage Management',
        'icon': Icons.warning,
        'color': Colors.red,
        'route': '/wastage',
        'count': summary['Total Wastage Records'].toString(),
        'description': 'Monitor and control wastage',
      },
      {
        'title': 'Analytics',
        'icon': Icons.analytics,
        'color': Colors.cyan,
        'route': '/analysis',
        'count': 'Reports',
        'description': 'View detailed analytics and insights',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Module Overview',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Access all modules and view quick statistics',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 16),
                 GridView.builder(
           shrinkWrap: true,
           physics: const NeverScrollableScrollPhysics(),
           gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
             crossAxisCount: 2,
             crossAxisSpacing: 16,
             mainAxisSpacing: 16,
             childAspectRatio: 0.9,
           ),
           itemCount: modules.length,
           itemBuilder: (context, index) {
             final module = modules[index];
             return _buildModuleCard(module);
           },
         ),
      ],
    );
  }

  Widget _buildModuleCard(Map<String, dynamic> module) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => context.go(module['route']),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: module['color'].withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      module['icon'],
                      color: module['color'],
                      size: 28,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: module['color'].withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      module['count'],
                      style: TextStyle(
                        color: module['color'],
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                module['title'],
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Text(
                  module['description'],
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                    fontSize: 13,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    'Tap to view',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: module['color'],
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: module['color'],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChartsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Analytics Overview',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        
        // Fabric Process Distribution
        ChartWidget(
          title: 'Fabric Process Distribution',
          chartType: ChartType.pie,
          data: _analyticsRepo.getFabricProcessDistribution(),
          dataRange: _analyticsRepo.getDataRange(),
        ),
      ],
    );
  }



  void _showRoleSwitchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Switch Role'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Select a role to switch to:'),
            const SizedBox(height: 16),
            ...['owner', 'admin', 'staff', 'employee'].map((role) => 
              ListTile(
                title: Text(role.toUpperCase()),
                onTap: () {
                  context.read<AppProvider>().switchRole(
                    role == 'owner' ? UserRole.owner :
                    role == 'admin' ? UserRole.admin :
                    role == 'staff' ? UserRole.staff :
                    UserRole.employee,
                  );
                  Navigator.of(context).pop();
                  context.go('/dashboard/$role');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop(); // Close dialog
              
              // Perform logout
              final appProvider = context.read<AppProvider>();
              await appProvider.logout();
              
              // Navigate to login screen
              if (context.mounted) {
                context.go('/auth/login');
              }
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
