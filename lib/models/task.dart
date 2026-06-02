class Task {
  final String id;
  String title;
  String description;
  DateTime dueDate;
  String status;
  String assignedTo;
  String priority;
  DateTime createdAt;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    required this.dueDate,
    this.status = 'Pending',
    this.assignedTo = '',
    this.priority = 'Medium',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Task copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    String? status,
    String? assignedTo,
    String? priority,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      assignedTo: assignedTo ?? this.assignedTo,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}