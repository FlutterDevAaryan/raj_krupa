import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/people/screens/people_list_screen.dart';
import '../features/people/screens/people_detail_screen.dart';
import '../features/people/screens/people_form_screen.dart';
import '../features/products/fabric/screens/fabric_list_screen.dart';
import '../features/products/fabric/screens/fabric_detail_screen.dart';
import '../features/products/fabric/screens/fabric_form_screen.dart';
import '../features/products/garments/screens/garments_list_screen.dart';
import '../features/products/garments/screens/garments_detail_screen.dart';
import '../features/products/garments/screens/garments_form_screen.dart';
import '../features/stock/screens/stock_screen.dart';
import '../features/tasks/screens/tasks_list_screen.dart';
import '../features/tasks/screens/tasks_detail_screen.dart';
import '../features/tasks/screens/tasks_form_screen.dart';
import '../features/sales/screens/sales_list_screen.dart';
import '../features/sales/screens/sales_detail_screen.dart';
import '../features/sales/screens/sales_form_screen.dart';
import '../features/wastage/screens/wastage_list_screen.dart';
import '../features/wastage/screens/wastage_detail_screen.dart';
import '../features/wastage/screens/wastage_form_screen.dart';
import '../features/analysis/screens/analysis_screen.dart';
import '../features/products/screens/products_screen.dart';
import '../features/purchase/screens/purchase_list_screen.dart';
import '../features/purchase/screens/purchase_detail_screen.dart';
import '../features/purchase/screens/purchase_form_screen.dart';
import '../features/production/screens/production_list_screen.dart';
import '../features/production/screens/production_detail_screen.dart';
import '../features/production/screens/production_form_screen.dart';
import '../features/leave/screens/leave_list_screen.dart';
import '../features/leave/screens/leave_detail_screen.dart';
import '../features/leave/screens/leave_form_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    // Splash screen
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    
    // Auth routes
    GoRoute(
      path: '/auth/login',
      builder: (context, state) => const LoginScreen(),
    ),
    
    // Dashboard routes
    GoRoute(
      path: '/dashboard/:role',
      builder: (context, state) {
        final role = state.pathParameters['role']!;
        return DashboardScreen(role: role);
      },
    ),
    
    // People management routes
    GoRoute(
      path: '/people',
      builder: (context, state) => const PeopleListScreen(),
    ),
    GoRoute(
      path: '/people/new',
      builder: (context, state) => const PeopleFormScreen(),
    ),
    GoRoute(
      path: '/people/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return PeopleDetailScreen(id: id);
      },
    ),
    GoRoute(
      path: '/people/:id/edit',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return PeopleFormScreen(id: id);
      },
    ),
    
    // Fabric routes
    GoRoute(
      path: '/fabric',
      builder: (context, state) => const FabricListScreen(),
    ),
    GoRoute(
      path: '/fabric/new',
      builder: (context, state) => const FabricFormScreen(),
    ),
    GoRoute(
      path: '/fabric/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return FabricDetailScreen(id: id);
      },
    ),
    GoRoute(
      path: '/fabric/:id/edit',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return FabricFormScreen(id: id);
      },
    ),
    
    // Products route
    GoRoute(
      path: '/products',
      builder: (context, state) => const ProductsScreen(),
    ),
    
    // Garments routes
    GoRoute(
      path: '/garments',
      builder: (context, state) => const GarmentsListScreen(),
    ),
    GoRoute(
      path: '/garments/new',
      builder: (context, state) => const GarmentsFormScreen(),
    ),
    GoRoute(
      path: '/garments/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return GarmentsDetailScreen(id: id);
      },
    ),
    GoRoute(
      path: '/garments/:id/edit',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return GarmentsFormScreen(id: id);
      },
    ),
    
    // Stock route
    GoRoute(
      path: '/stock',
      builder: (context, state) => const StockScreen(),
    ),
    
    // Tasks routes
    GoRoute(
      path: '/tasks',
      builder: (context, state) => const TasksListScreen(),
    ),
    GoRoute(
      path: '/tasks/new',
      builder: (context, state) => const TasksFormScreen(),
    ),
    GoRoute(
      path: '/tasks/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return TasksDetailScreen(id: id);
      },
    ),
    GoRoute(
      path: '/tasks/:id/edit',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return TasksFormScreen(id: id);
      },
    ),
    
    // Sales routes
    GoRoute(
      path: '/sales',
      builder: (context, state) => const SalesListScreen(),
    ),
    GoRoute(
      path: '/sales/new',
      builder: (context, state) => const SalesFormScreen(),
    ),
    GoRoute(
      path: '/sales/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return SalesDetailScreen(id: id);
      },
    ),
    GoRoute(
      path: '/sales/:id/edit',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return SalesFormScreen(id: id);
      },
    ),
    
    // Wastage routes
    GoRoute(
      path: '/wastage',
      builder: (context, state) => const WastageListScreen(),
    ),
    GoRoute(
      path: '/wastage/new',
      builder: (context, state) => const WastageFormScreen(),
    ),
    GoRoute(
      path: '/wastage/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return WastageDetailScreen(id: id);
      },
    ),
    GoRoute(
      path: '/wastage/:id/edit',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return WastageFormScreen(id: id);
      },
    ),
    
    // Analysis route
    GoRoute(
      path: '/analysis',
      builder: (context, state) => const AnalysisScreen(),
    ),
    
    // Purchase routes
    GoRoute(
      path: '/purchase',
      builder: (context, state) => const PurchaseListScreen(),
    ),
    GoRoute(
      path: '/purchase/new',
      builder: (context, state) => const PurchaseFormScreen(),
    ),
    GoRoute(
      path: '/purchase/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return PurchaseDetailScreen(id: id);
      },
    ),
    GoRoute(
      path: '/purchase/:id/edit',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return PurchaseFormScreen(id: id);
      },
    ),
    
    // Production routes
    GoRoute(
      path: '/production',
      builder: (context, state) => const ProductionListScreen(),
    ),
    GoRoute(
      path: '/production/new',
      builder: (context, state) => const ProductionFormScreen(),
    ),
    GoRoute(
      path: '/production/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return ProductionDetailScreen(id: id);
      },
    ),
    GoRoute(
      path: '/production/:id/edit',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return ProductionFormScreen(id: id);
      },
    ),
    
    // Leave routes
    GoRoute(
      path: '/leave',
      builder: (context, state) => const LeaveListScreen(),
    ),
    GoRoute(
      path: '/leave/new',
      builder: (context, state) => const LeaveFormScreen(),
    ),
    GoRoute(
      path: '/leave/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return LeaveDetailScreen(id: id);
      },
    ),
    GoRoute(
      path: '/leave/:id/edit',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return LeaveFormScreen(id: id);
      },
    ),
  ],
  redirect: (context, state) {
    // Access AppProvider from the widget tree instead of creating a new instance
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final isAuthenticated = appProvider.isAuthenticated;
    final isSplash = state.matchedLocation == '/splash';
    final isLogin = state.matchedLocation == '/auth/login';
    
    // If not authenticated and not on splash or login, redirect to login
    if (!isAuthenticated && !isSplash && !isLogin) {
      return '/auth/login';
    }
    
    // If authenticated and on splash or login, redirect to dashboard
    if (isAuthenticated && (isSplash || isLogin)) {
      final user = appProvider.currentUser;
      if (user != null) {
        return '/dashboard/${user.role.name}';
      }
    }
    
    // If not authenticated and on login page, stay there
    if (!isAuthenticated && isLogin) {
      return null;
    }
    
    // If authenticated and trying to access login page, redirect to dashboard
    if (isAuthenticated && isLogin) {
      final user = appProvider.currentUser;
      if (user != null) {
        return '/dashboard/${user.role.name}';
      }
    }
    
    return null;
  },
);
