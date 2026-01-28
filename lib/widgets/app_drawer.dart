import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:raj_krupa/data/models/user.dart';
import 'package:raj_krupa/providers/app_provider.dart';
import 'package:raj_krupa/theme/app_theme.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final currentUser = appProvider.currentUser;

    if (currentUser == null) {
      return const Drawer(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Drawer(
      child: Column(
        children: [
          // Drawer Header
          DrawerHeader(
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.primaryColor,
                  AppTheme.primaryColor.withOpacity(0.8),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                                         Image.asset(
                       'asset/images/raj_krupa_logo.jpg',
                       width: 48,
                       height: 48,
                       fit: BoxFit.contain,
                     ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Raj Krupa Textiles',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Textile Management System',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: _getRoleColor(currentUser.role).withOpacity(0.2),
                      child: Icon(
                        _getRoleIcon(currentUser.role),
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentUser.name,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            currentUser.role.name.toUpperCase(),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Navigation Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // Dashboard
                _buildDrawerItem(
                  context,
                  icon: Icons.dashboard,
                  title: 'Dashboard',
                  onTap: () {
                    final user = appProvider.currentUser;
                    if (user != null) {
                      context.go('/dashboard/${user.role.name}');
                    }
                  },
                  isSelected: _isCurrentRoute(context, '/dashboard'),
                ),

                const Divider(),

                // Role-based modules
                ..._getModulesForRole(currentUser.role, context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isSelected = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? AppTheme.primaryColor : Colors.grey[600],
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? AppTheme.primaryColor : Colors.grey[800],
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedTileColor: AppTheme.primaryColor.withOpacity(0.1),
      onTap: onTap,
    );
  }

  bool _isCurrentRoute(BuildContext context, String route) {
    final currentLocation = GoRouterState.of(context).uri.path;
    return currentLocation.startsWith(route);
  }

  List<Widget> _getModulesForRole(UserRole role, BuildContext context) {
    switch (role) {
      case UserRole.owner:
      case UserRole.admin:
        return [
          // All modules for owner and admin
          _buildDrawerItem(
            context,
            icon: Icons.people,
            title: 'People',
            onTap: () => context.go('/people'),
            isSelected: _isCurrentRoute(context, '/people'),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.inventory,
            title: 'Products',
            onTap: () => context.go('/products'),
            isSelected: _isCurrentRoute(context, '/products'),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.store,
            title: 'Stock',
            onTap: () => context.go('/stock'),
            isSelected: _isCurrentRoute(context, '/stock'),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.assignment,
            title: 'Tasks',
            onTap: () => context.go('/tasks'),
            isSelected: _isCurrentRoute(context, '/tasks'),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.shopping_cart,
            title: 'Sales',
            onTap: () => context.go('/sales'),
            isSelected: _isCurrentRoute(context, '/sales'),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.delete_outline,
            title: 'Wastage',
            onTap: () => context.go('/wastage'),
            isSelected: _isCurrentRoute(context, '/wastage'),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.analytics,
            title: 'Analysis',
            onTap: () => context.go('/analysis'),
            isSelected: _isCurrentRoute(context, '/analysis'),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.shopping_bag,
            title: 'Purchase',
            onTap: () => context.go('/purchase'),
            isSelected: _isCurrentRoute(context, '/purchase'),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.factory,
            title: 'Production',
            onTap: () => context.go('/production'),
            isSelected: _isCurrentRoute(context, '/production'),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.event_busy,
            title: 'Leave Management',
            onTap: () => context.go('/leave'),
            isSelected: _isCurrentRoute(context, '/leave'),
          ),
        ];
      case UserRole.staff:
      case UserRole.employee:
        return [
          // Limited modules for staff and employee
          _buildDrawerItem(
            context,
            icon: Icons.assignment,
            title: 'Tasks',
            onTap: () => context.go('/tasks'),
            isSelected: _isCurrentRoute(context, '/tasks'),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.event_busy,
            title: 'Leave Management',
            onTap: () => context.go('/leave'),
            isSelected: _isCurrentRoute(context, '/leave'),
          ),
        ];
      default:
        return [
          // Default modules for other roles
          _buildDrawerItem(
            context,
            icon: Icons.assignment,
            title: 'Tasks',
            onTap: () => context.go('/tasks'),
            isSelected: _isCurrentRoute(context, '/tasks'),
          ),
        ];
    }
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.owner:
        return Colors.purple;
      case UserRole.admin:
        return Colors.red;
      case UserRole.staff:
        return Colors.blue;
      case UserRole.employee:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getRoleIcon(UserRole role) {
    switch (role) {
      case UserRole.owner:
        return Icons.person;
      case UserRole.admin:
        return Icons.admin_panel_settings;
      case UserRole.staff:
        return Icons.people;
      case UserRole.employee:
        return Icons.work;
      default:
        return Icons.person;
    }
  }
}
