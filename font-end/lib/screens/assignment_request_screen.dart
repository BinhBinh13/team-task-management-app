import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/assignment_controller.dart';
import 'task_detail_screen.dart';

class AssignmentRequestScreen extends StatelessWidget {
  const AssignmentRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yêu Cầu Nhận Công Việc')),
      body: ChangeNotifierProvider(
        create: (_) => AssignmentController()..fetchRequests(),
        child: Consumer<AssignmentController>(
          builder: (context, controller, _) {
            if (controller.loading) return const Center(child: CircularProgressIndicator());
            if (controller.requests.isEmpty) return const Center(child: Text('Bạn không có yêu cầu giao việc nào đang chờ.'));

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: controller.requests.length,
              itemBuilder: (context, index) {
                final req = controller.requests[index];
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(req.taskName, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text('Người giao việc: ${req.assignedBy.fullName}', style: const TextStyle(color: Colors.black54)),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            OutlinedButton.icon(
                              icon: const Icon(Icons.close, color: Colors.red),
                              label: const Text('Từ chối (No)', style: TextStyle(color: Colors.red)),
                              onPressed: () => controller.handleResponse(req.requestId, 'Declined'),
                            ),
                            const SizedBox(width: 12),
                            FilledButton.icon(
                              icon: const Icon(Icons.check),
                              label: const Text('Nhận việc (Yes)'),
                              onPressed: () async {
                                await controller.handleResponse(req.requestId, 'Accepted');
                                if (context.mounted) {
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => TaskDetailScreen(taskId: req.taskId)));
                                }
                              },
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}