import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:raj_krupa/data/models/user.dart';
import 'package:raj_krupa/data/repositories/people_repository.dart';
import 'package:raj_krupa/providers/app_provider.dart';
import 'package:raj_krupa/theme/app_theme.dart';
import 'package:raj_krupa/widgets/batch_identity_widget.dart';
import 'package:raj_krupa/widgets/base_screen.dart';

class PeopleListScreen extends StatefulWidget {
  const PeopleListScreen({super.key});

  @override
  State<PeopleListScreen> createState() => _PeopleListScreenState();
}

class _PeopleListScreenState extends State<PeopleListScreen> {
  final PeopleRepository _peopleRepo = PeopleRepository();
  final TextEditingController _searchController = TextEditingController();
  UserRole? _selectedRole;
  UserStatus? _selectedStatus;
  List<User> _filteredUsers = [];

  @override
  void initState() {
    super.initState();
    _filterUsers();
  }

  void _filterUsers() {
    final allUsers = _peopleRepo.getAllUsers();
    _filteredUsers = allUsers.where((user) {
      final matchesSearch = _searchController.text.isEmpty ||
          user.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          user.email.toLowerCase().contains(_searchController.text.toLowerCase());
      
      final matchesRole = _selectedRole == null || user.role == _selectedRole;
      final matchesStatus = _selectedStatus == null || user.status == _selectedStatus;
      
      return matchesSearch && matchesRole && matchesStatus;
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
      title: 'People Management',
      actions: [
        if (appProvider.canManageUsers())
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.go('/people/new'),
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
                    hintText: 'Search people...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  onChanged: (value) {
                    setState(() {
                      _filterUsers();
                    });
                  },
                ),
                const SizedBox(height: 16),
                
                // Filters
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<UserRole>(
                        value: _selectedRole,
                        decoration: InputDecoration(
                          labelText: 'Role',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('All Roles'),
                          ),
                          ...UserRole.values.map((role) => DropdownMenuItem(
                            value: role,
                            child: Text(role.name.toUpperCase()),
                          )),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedRole = value;
                            _filterUsers();
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<UserStatus>(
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
                          ...UserStatus.values.map((status) => DropdownMenuItem(
                            value: status,
                            child: Text(status.name.toUpperCase()),
                          )),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedStatus = value;
                            _filterUsers();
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
                  '${_filteredUsers.length} people found',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                if (appProvider.canManageUsers())
                  TextButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Add Person'),
                    onPressed: () => context.go('/people/new'),
                  ),
              ],
            ),
          ),
          
          const SizedBox(height: 8),
          
          // People List
          Expanded(
            child: _filteredUsers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No people found',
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
                    itemCount: _filteredUsers.length,
                    itemBuilder: (context, index) {
                      final user = _filteredUsers[index];
                      return _buildPersonCard(user, appProvider)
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

  Widget _buildPersonCard(User user, AppProvider appProvider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getRoleColor(user.role),
          child: Text(
            user.name[0].toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          user.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email),
            const SizedBox(height: 4),
            Row(
              children: [
                _buildStatusChip(user.status),
                const SizedBox(width: 8),
                _buildRoleChip(user.role),
              ],
            ),
          ],
        ),
        trailing: appProvider.canManageUsers()
            ? PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'view':
                      context.go('/people/${user.id}');
                      break;
                    case 'edit':
                      context.go('/people/${user.id}/edit');
                      break;
                    case 'delete':
                      _showDeleteDialog(user);
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'view',
                    child: Row(
                      children: [
                        Icon(Icons.visibility),
                        SizedBox(width: 8),
                        Text('View'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete),
                        SizedBox(width: 8),
                        Text('Delete'),
                      ],
                    ),
                  ),
                ],
              )
            : IconButton(
                icon: const Icon(Icons.arrow_forward_ios),
                onPressed: () => context.go('/people/${user.id}'),
              ),
        onTap: () => context.go('/people/${user.id}'),
      ),
    );
  }

  Widget _buildStatusChip(UserStatus status) {
    Color color;
    IconData icon;
    
    switch (status) {
      case UserStatus.active:
        color = Colors.green;
        icon = Icons.check_circle;
        break;
      case UserStatus.inactive:
        color = Colors.red;
        icon = Icons.block;
        break;
    }
    
    return Chip(
      label: Text(
        status.name.toUpperCase(),
        style: const TextStyle(fontSize: 10, color: Colors.white),
      ),
      backgroundColor: color,
      avatar: Icon(icon, color: Colors.white, size: 12),
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  Widget _buildRoleChip(UserRole role) {
    return Chip(
      label: Text(
        role.name.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          color: _getRoleColor(role),
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: _getRoleColor(role).withOpacity(0.1),
      side: BorderSide(color: _getRoleColor(role)),
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.owner:
        return Colors.purple;
      case UserRole.admin:
        return Colors.blue;
      case UserRole.staff:
        return Colors.orange;
      case UserRole.employee:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  void _showDeleteDialog(User user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Person'),
        content: Text('Are you sure you want to delete ${user.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _peopleRepo.deleteUser(user.id);
              Navigator.of(context).pop();
              setState(() {
                _filterUsers();
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${user.name} deleted successfully')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
