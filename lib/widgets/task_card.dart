import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'status_chip.dart';

class TaskCard extends StatelessWidget {
  final dynamic task;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showAssignee;
  final String? assigneeName;

  const TaskCard({
    super.key,
    required this.task,
    this.onTap,
    this.trailing,
    this.showAssignee = false,
    this.assigneeName,
  });

  @override
  Widget build(BuildContext context) {
    final daysUntilDeadline = task.deadline?.difference(DateTime.now()).inDays ?? 0;
    final isOverdue = daysUntilDeadline < 0;
    final isUrgent = daysUntilDeadline <= 2 && daysUntilDeadline >= 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  StatusChip(status: task.status),
                  const Spacer(),
                  if (isOverdue)
                    const StatusChip(
                      status: 'OVERDUE',
                      color: Colors.red,
                      isSmall: true,
                    )
                  else if (isUrgent)
                    const StatusChip(
                      status: 'URGENT',
                      color: Color(0xFFF97316),
                      isSmall: true,
                    ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ],
                ],
              ),
              const SizedBox(height: 12),
              
              // Task Title
              Text(
                task.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              
              // Task Description
              Text(
                task.description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF6B7280),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              
              // Footer Information
              const SizedBox(height: 12),
              Row(
                children: [
                  // Deadline
                  if (task.deadline != null) ...[
                    Icon(
                      Icons.schedule,
                      size: 16,
                      color: isOverdue ? Colors.red : const Color(0xFF6B7280),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Due: ${DateFormat('MMM dd, yyyy').format(task.deadline!)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isOverdue ? Colors.red : const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                  
                  // Assignee
                  if (showAssignee && assigneeName != null) ...[
                    if (task.deadline != null) const SizedBox(width: 16),
                    const Icon(
                      Icons.person,
                      size: 16,
                      color: Color(0xFF6B7280),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        assigneeName!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF6B7280),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
