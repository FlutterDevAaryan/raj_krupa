import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:raj_krupa/providers/app_provider.dart';
import 'package:raj_krupa/widgets/app_drawer.dart';

class BaseScreen extends StatelessWidget {
  final Widget child;
  final String title;
  final List<Widget>? actions;
  final bool showDrawer;
  final bool isDashboard;

  const BaseScreen({
    super.key,
    required this.child,
    required this.title,
    this.actions,
    this.showDrawer = true,
    this.isDashboard = false,
  });

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // If we're on dashboard, show exit confirmation
        if (isDashboard) {
          return await _showExitDialog(context);
        }
        
        // If we're not on dashboard, always navigate to dashboard
        final appProvider = context.read<AppProvider>();
        final user = appProvider.currentUser;
        if (user != null) {
          context.go('/dashboard/${user.role.name}');
        } else {
          context.go('/auth/login');
        }
        return false; // Prevent default back behavior
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: actions,
        ),
        drawer: showDrawer && context.watch<AppProvider>().isAuthenticated ? const AppDrawer() : null,
        body: child,
      ),
    );
  }

  Future<bool> _showExitDialog(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit App'),
        content: const Text('Are you sure you want to exit the application?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Exit', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    ) ?? false;
  }
}
