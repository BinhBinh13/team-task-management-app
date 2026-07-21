import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../controllers/project_task_controller.dart';
import '../models/task_model.dart';
import 'task_create_screen.dart';
import 'task_detail_screen.dart';
import 'task_edit_screen.dart';

class ProjectTasksTab extends StatelessWidget {
  const ProjectTasksTab({super.key, required this.projectId});

  final int projectId;

  @override
  Widget build(BuildContext context) {
    final isManager =
        context.watch<AuthController>().currentUser?.role == 'Manager';
    final controller = context.watch<ProjectTaskController>();

    return Scaffold(
      floatingActionButton: isManager
          ? FloatingActionButton(
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => TaskCreateScreen(projectId: projectId)),
                );
                if (context.mounted) controller.refresh(projectId);
              },
              child: const Icon(Icons.add_task),
            )
          : null,
      body: _buildBody(context, controller, isManager),
    );
  }

  Widget _buildBody(
      BuildContext context, ProjectTaskController controller, bool isManager) {
    if (controller.loading && controller.tasks.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.errorMessage != null && controller.tasks.isEmpty) {
      return Center(
        child: OutlinedButton.icon(
          onPressed: () => controller.refresh(projectId),
          icon: const Icon(Icons.refresh),
          label: const Text('No tasks yet'),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: controller.tasks.length,
      itemBuilder: (context, index) {
        final TaskModel task = controller.tasks[index];
        return Card(
          child: ListTile(
            title: Text(task.taskName),
            subtitle: Text(
                '${task.status ?? 'Pending'} • ${task.priority ?? '-'}${task.members.isNotEmpty ? '\n${task.members.join(', ')}' : ''}'),
            isThreeLine: task.members.isNotEmpty,
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => TaskDetailScreen(taskId: task.taskId)),
              );
              if (context.mounted) controller.refresh(projectId);
            },
            trailing: isManager
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => TaskEditScreen(
                                    projectId: projectId, existing: task)),
                          );
                          if (context.mounted) controller.refresh(projectId);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.red),
                        onPressed: () async {
                          final ok = await controller.deleteTask(
                              projectId, task.taskId);
                          if (!ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(controller.errorMessage ??
                                      'Cannot delete task')),
                            );
                          }
                        },
                      ),
                    ],
                  )
                : null,
          ),
        );
      },
    );
  }
}
