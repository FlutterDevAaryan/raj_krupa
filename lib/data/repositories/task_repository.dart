import '../models/task.dart';
import '../models/user.dart';

class TaskRepository {
  static final TaskRepository _instance = TaskRepository._internal();
  factory TaskRepository() => _instance;
  TaskRepository._internal();

  final List<Task> _tasks = [
    Task(
      id: '1',
      title: 'Quality Check Fabric Roll RK001',
      description: 'Perform quality inspection on Navy Blue fabric roll',
      assigneeUserId: '4',
      moduleTag: TaskModule.fabric,
      dueDate: DateTime.now().add(const Duration(days: 2)),
      priority: TaskPriority.high,
      status: TaskStatus.todo,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Task(
      id: '2',
      title: 'Cut Pattern for GM002',
      description: 'Cut denim patterns for Premium Denim Jeans',
      assigneeUserId: '3',
      moduleTag: TaskModule.garment,
      dueDate: DateTime.now().add(const Duration(days: 1)),
      priority: TaskPriority.medium,
      status: TaskStatus.inProgress,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Task(
      id: '3',
      title: 'Update Stock Count',
      description: 'Count and update fabric inventory',
      assigneeRole: UserRole.staff,
      moduleTag: TaskModule.stock,
      dueDate: DateTime.now(),
      priority: TaskPriority.low,
      status: TaskStatus.todo,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    Task(
      id: '4',
      title: 'Process Sales Order SO001',
      description: 'Handle customer order for Classic Cotton Shirts',
      assigneeUserId: '2',
      moduleTag: TaskModule.sales,
      dueDate: DateTime.now().add(const Duration(days: 3)),
      priority: TaskPriority.urgent,
      status: TaskStatus.todo,
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
    ),
    Task(
      id: '5',
      title: 'Dyeing Process Setup',
      description: 'Prepare dyeing equipment for RK003',
      assigneeUserId: '3',
      moduleTag: TaskModule.fabric,
      dueDate: DateTime.now().add(const Duration(days: 1)),
      priority: TaskPriority.high,
      status: TaskStatus.done,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    Task(
      id: '6',
      title: 'Sewing Assembly Line',
      description: 'Complete sewing for GM003 batch',
      assigneeUserId: '4',
      moduleTag: TaskModule.garment,
      dueDate: DateTime.now().add(const Duration(days: 4)),
      priority: TaskPriority.medium,
      status: TaskStatus.inProgress,
      createdAt: DateTime.now().subtract(const Duration(days: 6)),
    ),
    Task(
      id: '7',
      title: 'Inventory Reconciliation',
      description: 'Reconcile fabric and garment stock',
      assigneeRole: UserRole.admin,
      moduleTag: TaskModule.stock,
      dueDate: DateTime.now().add(const Duration(days: 7)),
      priority: TaskPriority.low,
      status: TaskStatus.todo,
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
    ),
    Task(
      id: '8',
      title: 'Customer Follow-up',
      description: 'Follow up on pending sales orders',
      assigneeUserId: '2',
      moduleTag: TaskModule.sales,
      dueDate: DateTime.now().add(const Duration(days: 2)),
      priority: TaskPriority.medium,
      status: TaskStatus.todo,
      createdAt: DateTime.now().subtract(const Duration(days: 8)),
    ),
  ];

  List<Task> getAllTasks() => List.from(_tasks);

  Task? getTaskById(String id) {
    try {
      return _tasks.firstWhere((task) => task.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Task> getTasksByAssignee(String userId) {
    return _tasks.where((task) => task.assigneeUserId == userId).toList();
  }

  List<Task> getTasksByRole(UserRole role) {
    return _tasks.where((task) => task.assigneeRole == role).toList();
  }

  List<Task> getTasksByStatus(TaskStatus status) {
    return _tasks.where((task) => task.status == status).toList();
  }

  List<Task> getTasksByModule(TaskModule module) {
    return _tasks.where((task) => task.moduleTag == module).toList();
  }

  List<Task> getTasksByPriority(TaskPriority priority) {
    return _tasks.where((task) => task.priority == priority).toList();
  }

  List<Task> getTasksDueToday() {
    final today = DateTime.now();
    return _tasks.where((task) => 
      task.dueDate.year == today.year &&
      task.dueDate.month == today.month &&
      task.dueDate.day == today.day
    ).toList();
  }

  List<Task> getOverdueTasks() {
    final now = DateTime.now();
    return _tasks.where((task) => 
      task.dueDate.isBefore(now) && task.status != TaskStatus.done
    ).toList();
  }

  Future<void> addTask(Task task) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _tasks.add(task);
  }

  Future<void> updateTask(Task task) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
    }
  }

  Future<void> deleteTask(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _tasks.removeWhere((task) => task.id == id);
  }

  int getTotalTasks() => _tasks.length;
  
  int getTasksByStatusCount(TaskStatus status) {
    return _tasks.where((task) => task.status == status).length;
  }

  Map<TaskModule, int> getModuleDistribution() {
    final Map<TaskModule, int> distribution = {};
    for (final module in TaskModule.values) {
      distribution[module] = _tasks.where((task) => task.moduleTag == module).length;
    }
    return distribution;
  }

  Map<TaskPriority, int> getPriorityDistribution() {
    final Map<TaskPriority, int> distribution = {};
    for (final priority in TaskPriority.values) {
      distribution[priority] = _tasks.where((task) => task.priority == priority).length;
    }
    return distribution;
  }
}
