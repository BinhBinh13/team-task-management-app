import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../controllers/project_member_controller.dart';
import '../core/network/api_client.dart';
import '../models/project_member_model.dart';

class ProjectMembersTab extends StatelessWidget {
  const ProjectMembersTab({super.key, required this.projectId});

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
                      for (final email in emails) {
                        try {
                          final response = await ApiClient.instance.dio.get(
                              '/users/lookup',
                              queryParameters: {'email': email});
                          final userId = response.data['data']['userId'] as int;
                          final ok =
                              await controller.addMember(projectId, userId);
                          if (!ok) failed.add(email);
                        } catch (_) {
                          failed.add(email);
                        }
                      }

                      if (dialogContext.mounted) Navigator.pop(dialogContext);
                      if (failed.isNotEmpty && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Không thể thêm: ${failed.join(', ')}')),
                        );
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
