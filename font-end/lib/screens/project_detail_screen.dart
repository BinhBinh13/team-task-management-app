import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../controllers/project_controller.dart';
import '../controllers/project_member_controller.dart';
import '../controllers/project_task_controller.dart';
import 'project_members_tab.dart';
import 'project_progress_screen.dart';
import 'project_tasks_tab.dart';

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
            ProjectMembersTab(projectId: projectId),
            ProjectTasksTab(projectId: projectId),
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
