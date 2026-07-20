import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../controllers/project_controller.dart';
import '../controllers/project_member_controller.dart';
import '../controllers/project_task_controller.dart';
import '../core/network/api_client.dart';
import '../models/project_member_model.dart';
import '../models/task_model.dart';
import 'project_progress_screen.dart';
import 'task_detail_screen.dart';
import 'task_form_screen.dart';

class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({super.key, required this.projectId});

  final int projectId;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) => ProjectMemberController()..refresh(projectId)),
        ChangeNotifierProvider(
            create: (_) => ProjectTaskController()..refresh(projectId)),
      ],
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Project detail'),
            actions: [
              if (context.watch<AuthController>().currentUser?.role ==
                  'Manager') ...[
                IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _showEditDialog(context)),
                IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _confirmDelete(context)),
              ],
            ],
            bottom: const TabBar(tabs: [
              Tab(text: 'Members'),
              Tab(text: 'Tasks'),
              Tab(text: 'Progress'),
            ]),
          ),
          body: TabBarView(children: [
            _MembersTab(projectId: projectId),
            _TasksTab(projectId: projectId),
            ProjectProgressScreen(projectId: projectId),
          ]),
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context) {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Rename project'),
        content: TextField(
            controller: nameController,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Project name')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              if (nameController.text.trim().isEmpty) return;
              // Uses a screen-local ProjectController since ProjectListScreen's instance isn't in this widget's tree.
              final ok = await ProjectController()
                  .updateProject(projectId, nameController.text.trim());
              if (dialogContext.mounted) Navigator.pop(dialogContext);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(
                          ok ? 'Project updated' : 'Cannot update project')),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete project'),
        content: const Text(
            'This will fail unless all tasks and members have been removed first. Continue?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final ok = await ProjectController().deleteProject(projectId);
              if (dialogContext.mounted) Navigator.pop(dialogContext);
              if (context.mounted) {
                if (ok) {
                  Navigator.of(context).pop();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text(
                            'Cannot delete project: remove all tasks and members first')),
                  );
                }
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _MembersTab extends StatelessWidget {
  const _MembersTab({required this.projectId});

  final int projectId;

  @override
  Widget build(BuildContext context) {
    final isManager =
        context.watch<AuthController>().currentUser?.role == 'Manager';
    final controller = context.watch<ProjectMemberController>();

    return Scaffold(
      floatingActionButton: isManager
          ? FloatingActionButton(
              onPressed: () => _showAddMemberDialog(context),
              child: const Icon(Icons.person_add),
            )
          : null,
      body: _buildBody(context, controller, isManager),
    );
  }

  Widget _buildBody(BuildContext context, ProjectMemberController controller,
      bool isManager) {
    if (controller.loading && controller.members.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.errorMessage != null && controller.members.isEmpty) {
      return Center(
        child: OutlinedButton.icon(
          onPressed: () => controller.refresh(projectId),
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      );
    }
    if (controller.members.isEmpty) {
      return const Center(child: Text('No members yet'));
    }
    return RefreshIndicator(
      onRefresh: () => controller.refresh(projectId),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        itemCount: controller.members.length,
        itemBuilder: (context, index) {
          final ProjectMemberModel member = controller.members[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundImage: member.avatarUrl == null
                    ? null
                    : NetworkImage(member.avatarUrl!),
                child: member.avatarUrl == null
                    ? Text(member.fullName.isNotEmpty
                        ? member.fullName[0].toUpperCase()
                        : '?')
                    : null,
              ),
              title: Text(member.fullName),
              subtitle: Text(
                  '${member.email}${member.role != null ? ' • ${member.role}' : ''}'),
              trailing: isManager
                  ? IconButton(
                      icon: const Icon(Icons.person_remove_outlined,
                          color: Colors.red),
                      onPressed: () async {
                        final ok = await controller.removeMember(
                            projectId, member.userId);
                        if (!ok && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(controller.errorMessage ??
                                    'Cannot remove member')),
                          );
                        }
                      },
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }

  void _showAddMemberDialog(BuildContext context) {
    final controller = context.read<ProjectMemberController>();
    final emailController = TextEditingController();
    bool submitting = false;
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setState) => AlertDialog(
          title: const Text('Add members by email'),
          content: TextField(
            controller: emailController,
            autofocus: true,
            keyboardType: TextInputType.multiline,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Email(s)',
              hintText: 'Email cách nhau bằng dấu phẩy hoặc xuống dòng',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel')),
            FilledButton(
              onPressed: submitting
                  ? null
                  : () async {
                      final emails = emailController.text
                          .split(RegExp(r'[,\n]'))
                          .map((e) => e.trim())
                          .where((e) => e.isNotEmpty)
                          .toSet()
                          .toList();
                      if (emails.isEmpty) return;

                      setState(() => submitting = true);
                      final failed = <String>[];
                      var addedCount = 0;
                      for (final email in emails) {
                        try {
                          final response = await ApiClient.instance.dio.get(
                              '/users/lookup',
                              queryParameters: {'email': email});
                          final userId = response.data['data']['userId'] as int;
                          final ok =
                              await controller.addMember(projectId, userId);
                          if (ok) {
                            addedCount++;
                          } else {
                            failed.add(email);
                          }
                        } catch (_) {
                          failed.add(email);
                        }
                      }

                      if (dialogContext.mounted) Navigator.pop(dialogContext);
                      if (context.mounted) {
                        final message = failed.isEmpty
                            : 'Đã thêm $addedCount thành viên. Lỗi: ${failed.join(', ')}';
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(message)));
                      }
                    },
              child: submitting
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TasksTab extends StatelessWidget {
  const _TasksTab({required this.projectId});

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
                final created = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                      builder: (_) => TaskFormScreen(projectId: projectId)),
                );
                if (created == true && context.mounted)
                  controller.refresh(projectId);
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
          label: const Text('Retry'),
        ),
      );
    }
    if (controller.tasks.isEmpty) {
      return const Center(child: Text('No tasks yet'));
    }
    return RefreshIndicator(
      onRefresh: () => controller.refresh(projectId),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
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
                            final updated =
                                await Navigator.of(context).push<bool>(
                              MaterialPageRoute(
                                  builder: (_) => TaskFormScreen(
                                      projectId: projectId, existing: task)),
                            );
                            if (updated == true && context.mounted)
                              controller.refresh(projectId);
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
      ),
    );
  }
}
