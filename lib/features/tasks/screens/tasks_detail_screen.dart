import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:raj_krupa/data/models/task.dart';
import 'package:raj_krupa/data/repositories/task_repository.dart';
import 'package:raj_krupa/providers/app_provider.dart';
import 'package:raj_krupa/theme/app_theme.dart';
import 'package:raj_krupa/widgets/detail_screen_wrapper.dart';

class TasksDetailScreen extends StatefulWidget {
  final String id;
  
  const TasksDetailScreen({super.key, required this.id});

  @override
  State<TasksDetailScreen> createState() => _TasksDetailScreenState();
}

class _TasksDetailScreenState extends State<TasksDetailScreen> {
  final TaskRepository _taskRepo = TaskRepository();
  Task? _task;

  @override
  void initState() {
    super.initState();
    _loadTask();
  }

  void _loadTask() {
    _task = _taskRepo.getTaskById(widget.id);
    setState(() {});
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

    if (_task == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Task Details'),
        ),
        body: const Center(
          child: Text('Task not found'),
        ),
      );
    }

    return DetailScreenWrapper(
      title: 'Task Details',
      actions: [
        if (appProvider.canDeleteItems())
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'edit':
                  context.go('/tasks/${widget.id}/edit');
                  break;
                case 'delete':
                  _showDeleteDialog();
                  break;
              }
            },
            itemBuilder: (context) => [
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
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Delete', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
      ],
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Task Header Card
            _buildTaskHeaderCard()
                .animate()
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.1, end: 0),
            
            const SizedBox(height: 16),
            
            // Task Progress Card
            _buildProgressCard()
                .animate()
                .fadeIn(delay: 100.ms, duration: 400.ms)
                .slideY(begin: 0.1, end: 0),
            
            const SizedBox(height: 16),
            
            // Task Details Card
            _buildDetailsCard()
                .animate()
                .fadeIn(delay: 200.ms, duration: 400.ms)
                .slideY(begin: 0.1, end: 0),
            
            const SizedBox(height: 16),
            
            // Task Timeline Card
            _buildTimelineCard()
                .animate()
                .fadeIn(delay: 300.ms, duration: 400.ms)
                .slideY(begin: 0.1, end: 0),
            
            const SizedBox(height: 16),
            
            // Related Tasks Card
            _buildRelatedTasksCard()
                .animate()
                .fadeIn(delay: 400.ms, duration: 400.ms)
                .slideY(begin: 0.1, end: 0),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskHeaderCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    _task!.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _buildStatusChip(_task!.status),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _task!.description,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildPriorityChip(_task!.priority),
                const SizedBox(width: 12),
                Chip(
                  label: Text(
                    _task!.moduleTag.name.toUpperCase(),
                    style: const TextStyle(fontSize: 12),
                  ),
                  backgroundColor: Colors.blue.withOpacity(0.1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Progress',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: _getProgressValue(_task!.status),
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(_getStatusColor(_task!.status)),
              minHeight: 8,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${(_getProgressValue(_task!.status) * 100).toInt()}% Complete',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  _task!.status.name.replaceAll('_', ' ').toUpperCase(),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: _getStatusColor(_task!.status),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Task Details',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Assignee', _task!.assigneeRole?.name.toUpperCase() ?? 'Unassigned', Icons.person),
            _buildDetailRow('Module', _task!.moduleTag.name.toUpperCase(), Icons.category),
            _buildDetailRow('Created', DateFormat('MMM dd, yyyy').format(_task!.createdAt), Icons.calendar_today),
            _buildDetailRow('Due Date', DateFormat('MMM dd, yyyy').format(_task!.dueDate), Icons.event),
            _buildDetailRow('Priority', _task!.priority.name.toUpperCase(), Icons.priority_high),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Task Timeline',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildTimelineItem(
              'Task Created',
              DateFormat('MMM dd, yyyy HH:mm').format(_task!.createdAt),
              Icons.add_circle,
              Colors.green,
            ),
            if (_task!.assigneeRole != null)
              _buildTimelineItem(
                'Assigned to ${_task!.assigneeRole!.name.toUpperCase()}',
                DateFormat('MMM dd, yyyy HH:mm').format(_task!.createdAt),
                Icons.person_add,
                Colors.blue,
              ),
            if (_task!.status == TaskStatus.inProgress)
              _buildTimelineItem(
                'Started',
                DateFormat('MMM dd, yyyy HH:mm').format(_task!.createdAt.add(const Duration(days: 1))),
                Icons.play_arrow,
                Colors.orange,
              ),
            if (_task!.status == TaskStatus.done)
              _buildTimelineItem(
                'Completed',
                DateFormat('MMM dd, yyyy HH:mm').format(_task!.dueDate),
                Icons.check_circle,
                Colors.green,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(String title, String time, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  time,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRelatedTasksCard() {
    final relatedTasks = _taskRepo.getAllTasks()
        .where((task) => task.moduleTag == _task!.moduleTag && task.id != _task!.id)
        .take(3)
        .toList();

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
                  'Related Tasks',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go('/tasks'),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (relatedTasks.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'No related tasks found',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              )
            else
              ...relatedTasks.map((task) => _buildRelatedTaskItem(task)),
          ],
        ),
      ),
    );
  }

  Widget _buildRelatedTaskItem(Task task) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: _getStatusColor(task.status).withOpacity(0.1),
        child: Icon(
          _getStatusIcon(task.status),
          color: _getStatusColor(task.status),
          size: 16,
        ),
      ),
      title: Text(
        task.title,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        '${task.assigneeRole?.name.toUpperCase() ?? 'Unassigned'} • ${DateFormat('MMM dd').format(task.dueDate)}',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Colors.grey[600],
        ),
      ),
      trailing: _buildStatusChip(task.status),
      onTap: () => context.go('/tasks/${task.id}'),
    );
  }

  Widget _buildStatusChip(TaskStatus status) {
    Color color;
    IconData icon;
    
    switch (status) {
      case TaskStatus.todo:
        color = Colors.orange;
        icon = Icons.schedule;
        break;
      case TaskStatus.inProgress:
        color = Colors.blue;
        icon = Icons.play_arrow;
        break;
      case TaskStatus.done:
        color = Colors.green;
        icon = Icons.check;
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

  Widget _buildPriorityChip(TaskPriority priority) {
    Color color;
    
    switch (priority) {
      case TaskPriority.high:
        color = Colors.red;
        break;
      case TaskPriority.medium:
        color = Colors.orange;
        break;
      case TaskPriority.low:
        color = Colors.green;
        break;
      case TaskPriority.urgent:
        color = Colors.purple;
        break;
    }
    
    return Chip(
      label: Text(
        priority.name.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide(color: color),
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  Color _getStatusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return Colors.orange;
      case TaskStatus.inProgress:
        return Colors.blue;
      case TaskStatus.done:
        return Colors.green;
    }
  }

  IconData _getStatusIcon(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return Icons.schedule;
      case TaskStatus.inProgress:
        return Icons.play_arrow;
      case TaskStatus.done:
        return Icons.check;
    }
  }

  double _getProgressValue(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return 0.0;
      case TaskStatus.inProgress:
        return 0.5;
      case TaskStatus.done:
        return 1.0;
    }
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Are you sure you want to delete "${_task!.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _taskRepo.deleteTask(_task!.id);
              Navigator.of(context).pop();
              context.go('/tasks');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Task "${_task!.title}" deleted successfully')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
