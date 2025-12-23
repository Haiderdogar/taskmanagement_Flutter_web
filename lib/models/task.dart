import 'dart:ui';

class Task {
  final int id;
  final String title;
  final String description;
  final String status;
  final DateTime? deadline;
  final int? assignedTo;
  final int createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    this.deadline,
    this.assignedTo,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      status: json['status'],
      deadline: json['deadline'] != null
          ? DateTime.parse(json['deadline'])
          : null,
      assignedTo: json['assignedTo'],
      createdBy: json['createdBy'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status,
      'deadline': deadline?.toIso8601String(),
      'assignedTo': assignedTo,
      'createdBy': createdBy,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  bool get isPending => status == 'pending';
  bool get isInProgress => status == 'in progress';
  bool get isCompleted => status == 'completed';

  Color get statusColor {
    switch (status) {
      case 'pending':
        return const Color(0xFFF97316); // Orange
      case 'in progress':
        return const Color(0xFF3B82F6); // Blue
      case 'completed':
        return const Color(0xFF4ADE80); // Green
      default:
        return const Color(0xFF6B7280); // Gray
    }
  }
}
