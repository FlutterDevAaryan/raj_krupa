import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:raj_krupa/providers/app_provider.dart';
import 'package:raj_krupa/widgets/app_drawer.dart';

class DetailScreenWrapper extends StatelessWidget {
  final Widget child;
  final String title;
  final List<Widget>? actions;
  final bool showDrawer;

  const DetailScreenWrapper({
    super.key,
    required this.child,
    required this.title,
    this.actions,
    this.showDrawer = true,
  });

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Always go back to the previous screen, never close the app
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        } else {
          // If we can't pop, go to the appropriate list screen
          _navigateToListScreen(context);
        }
        return false; // Prevent default back behavior
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: actions,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                _navigateToListScreen(context);
              }
            },
          ),
        ),
        drawer: showDrawer && context.watch<AppProvider>().isAuthenticated ? const AppDrawer() : null,
        body: child,
      ),
    );
  }

  void _navigateToListScreen(BuildContext context) {
    // Determine which list screen to navigate to based on the current route
    final currentLocation = GoRouterState.of(context).uri.path;
    
    // Check if this is a create screen (ends with /new)
    if (currentLocation.endsWith('/new')) {
      // For create screens, always go to dashboard
      final appProvider = context.read<AppProvider>();
      final user = appProvider.currentUser;
      if (user != null) {
        context.go('/dashboard/${user.role.name}');
      } else {
        context.go('/auth/login');
      }
      return;
    }
    
    // For detail/edit screens, go to their respective list screens
    if (currentLocation.contains('/people/')) {
      context.go('/people');
    } else if (currentLocation.contains('/fabric/')) {
      context.go('/fabric');
    } else if (currentLocation.contains('/garments/')) {
      context.go('/garments');
    } else if (currentLocation.contains('/tasks/')) {
      context.go('/tasks');
    } else if (currentLocation.contains('/sales/')) {
      context.go('/sales');
    } else if (currentLocation.contains('/wastage/')) {
      context.go('/wastage');
    } else if (currentLocation.contains('/purchase/')) {
      context.go('/purchase');
    } else if (currentLocation.contains('/production/')) {
      context.go('/production');
    } else if (currentLocation.contains('/leave/')) {
      context.go('/leave');
    } else {
      // Always default to dashboard as the final screen
      final appProvider = context.read<AppProvider>();
      final user = appProvider.currentUser;
      if (user != null) {
        context.go('/dashboard/${user.role.name}');
      } else {
        context.go('/auth/login');
      }
    }
  }
}
