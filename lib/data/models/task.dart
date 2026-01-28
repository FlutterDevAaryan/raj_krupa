import 'user.dart';

enum TaskPriority { low, medium, high, urgent }
enum TaskStatus { todo, inProgress, done }
enum TaskModule { fabric, garment, stock, sales }

class Task {
  final String id;
  final String title;
  final String description;
  final String? assigneeUserId;
  final UserRole? assigneeRole;
  final TaskModule moduleTag;
  final DateTime dueDate;
  final TaskPriority priority;
  final TaskStatus status;
  final DateTime createdAt;

  Task({
    required this.id,
    required this.title,
    required this.description,
    this.assigneeUserId,
    this.assigneeRole,
    required this.moduleTag,
    required this.dueDate,
    this.priority = TaskPriority.medium,
    this.status = TaskStatus.todo,
    required this.createdAt,
  });

  Task copyWith({
    String? id,
    String? title,
    String? description,
    String? assigneeUserId,
    UserRole? assigneeRole,
    TaskModule? moduleTag,
    DateTime? dueDate,
    TaskPriority? priority,
    TaskStatus? status,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      assigneeUserId: assigneeUserId ?? this.assigneeUserId,
      assigneeRole: assigneeRole ?? this.assigneeRole,
      moduleTag: moduleTag ?? this.moduleTag,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'assigneeUserId': assigneeUserId,
      'assigneeRole': assigneeRole?.name,
      'moduleTag': moduleTag.name,
      'dueDate': dueDate.toIso8601String(),
      'priority': priority.name,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      assigneeUserId: json['assigneeUserId'],
      assigneeRole: json['assigneeRole'] != null 
          ? UserRole.values.firstWhere((e) => e.name == json['assigneeRole'])
          : null,
      moduleTag: TaskModule.values.firstWhere((e) => e.name == json['moduleTag']),
      dueDate: DateTime.parse(json['dueDate']),
      priority: TaskPriority.values.firstWhere((e) => e.name == json['priority']),
      status: TaskStatus.values.firstWhere((e) => e.name == json['status']),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
