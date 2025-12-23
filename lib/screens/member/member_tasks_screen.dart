import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/task_provider.dart';

class MemberTasksScreen extends StatefulWidget {
  const MemberTasksScreen({super.key});

  @override
  State<MemberTasksScreen> createState() => _MemberTasksScreenState();
}

class _MemberTasksScreenState extends State<MemberTasksScreen> {
  String _selectedFilter = 'all';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          Widget content = Column(
            children: [
              // Filter Tabs
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip('All', 'all'),
                            const SizedBox(width: 8),
                            _buildFilterChip('Pending', 'pending'),
                            const SizedBox(width: 8),
                            _buildFilterChip('In Progress', 'in progress'),
                            const SizedBox(width: 8),
                            _buildFilterChip('Completed', 'completed'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Tasks List
              Expanded(
                child: Consumer<TaskProvider>(
                  builder: (context, taskProvider, child) {
                    final tasks = _selectedFilter == 'all'
                        ? taskProvider.assignedTasks
                        : taskProvider.getAssignedTasksByStatus(
                            _selectedFilter,
                          );

                    if (taskProvider.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (tasks.isEmpty) {
                      return _buildEmptyState();
                    }

                    return RefreshIndicator(
                      onRefresh: () => taskProvider.loadAssignedTasks(),
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          final task = tasks[index];
                          return _buildTaskCard(task, taskProvider);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );

          if (constraints.maxWidth > 1000) {
            // Laptop/Desktop view → center with max width
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: content,
              ),
            );
          } else {
            // Mobile view → full width
            return content;
          }
        },
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedFilter = value;
        });
      },
      selectedColor: const Color(0xFF4ADE80).withOpacity(0.2),
      checkmarkColor: const Color(0xFF4ADE80),
    );
  }

  Widget _buildTaskCard(task, TaskProvider taskProvider) {
    final daysUntilDeadline =
        task.deadline?.difference(DateTime.now()).inDays ?? 0;
    final isOverdue = daysUntilDeadline < 0;
    final isUrgent = daysUntilDeadline <= 2 && daysUntilDeadline >= 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: task.statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    task.status.toUpperCase(),
                    style: TextStyle(
                      color: task.statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                if (isOverdue)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'OVERDUE',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else if (isUrgent)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Color(0xFFF97316).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'URGENT',
                      style: TextStyle(
                        color: Color(0xFFF97316),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              task.title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              task.description,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF6B7280)),
            ),
            if (task.deadline != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.schedule,
                    size: 16,
                    color: isOverdue ? Colors.red : const Color(0xFF6B7280),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Due: ${task.deadline!.day}/${task.deadline!.month}/${task.deadline!.year}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isOverdue ? Colors.red : const Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),

            // Status Update Buttons
            if (!task.isCompleted) ...[
              Row(
                children: [
                  if (task.isPending)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _updateTaskStatus(
                          task.id,
                          'in progress',
                          taskProvider,
                        ),
                        icon: const Icon(Icons.play_arrow, size: 18),
                        label: const Text('Start Task'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B82F6),
                        ),
                      ),
                    )
                  else if (task.isInProgress) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            _updateTaskStatus(task.id, 'pending', taskProvider),
                        icon: const Icon(Icons.pause, size: 18),
                        label: const Text('Pause'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _updateTaskStatus(
                          task.id,
                          'completed',
                          taskProvider,
                        ),
                        icon: const Icon(Icons.check, size: 18),
                        label: const Text('Complete'),
                      ),
                    ),
                  ],
                ],
              ),
            ] else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF4ADE80).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Color(0xFF4ADE80),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Task Completed',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF4ADE80),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.task_alt, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No tasks assigned',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Your assigned tasks will appear here',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Future<void> _updateTaskStatus(
    int taskId,
    String status,
    TaskProvider taskProvider,
  ) async {
    final success = await taskProvider.updateTaskStatus(taskId, status);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Task status updated successfully'
                : 'Failed to update task status',
          ),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }
}
