import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../controllers/task_detail_controller.dart';
import '../models/task_detail_model.dart';
import '../models/user_model.dart';

class TaskDetailScreen extends StatefulWidget {
  const TaskDetailScreen({super.key, required this.taskId});
  final int taskId;

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  final _commentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chi Tiết Công Việc')),
      body: ChangeNotifierProvider(
        create: (_) => TaskDetailController()..loadTaskDetail(widget.taskId),
        child: Consumer<TaskDetailController>(
          builder: (context, controller, _) {
            if (controller.loading)
              return const Center(child: CircularProgressIndicator());
            if (controller.errorMessage != null)
              return Center(
                  child: Text(controller.errorMessage!,
                      style: const TextStyle(color: Colors.red)));

            final t = controller.task;
            if (t == null)
              return const Center(
                  child: Text('Không tìm thấy dữ liệu công việc này'));

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(t.taskName,
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Chip(
                    label: Text('Trạng thái: ${t.status}',
                        style: const TextStyle(color: Colors.teal)),
                    backgroundColor: Colors.teal.shade50,
                  ),
                ),
                const SizedBox(height: 16),
                Text('Mô tả công việc',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(t.description ?? 'Không có mô tả chi tiết.',
                    style: const TextStyle(color: Colors.black54)),
                const Divider(height: 32),
                Text('Thời gian thực hiện',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                _buildDateRow('Ngày bắt đầu (Kế hoạch):', t.plannedStartDate),
                _buildDateRow('Ngày kết thúc (Kế hoạch):', t.plannedEndDate),
                _buildDateRow('Ngày bắt đầu (Thực tế):', t.actualStartDate,
                    isAuto: true),
                _buildDateRow('Ngày hoàn thành (Thực tế):', t.actualEndDate,
                    isAuto: true),
                const Divider(height: 32),
                Text('Thành viên tham gia',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                if (t.assignee != null)
                  _buildParticipantTile('Người thực hiện', t.assignee!),
                if (t.supervisor != null)
                  _buildParticipantTile('Người giám sát', t.supervisor!),
                const Divider(height: 32),
                Text('Cập nhật tiến độ & Bình luận',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                _buildStatusAction(context, controller, t),
                const SizedBox(height: 20),
                Text('Bình luận (${t.comments.length})',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                if (t.comments.isEmpty)
                  const Text('Chưa có bình luận nào.',
                      style: TextStyle(color: Colors.black54))
                else
                  ...t.comments.map(_buildCommentTile),
                const SizedBox(height: 16),
                TextField(
                  controller: _commentController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Viết bình luận / Note công việc...',
                    hintText: 'Nhập tiến độ hoặc khó khăn bạn đang gặp phải...',
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  icon: const Icon(Icons.send),
                  label: const Text('Gửi cập nhật'),
                  onPressed: () async {
                    final content = _commentController.text.trim();
                    if (content.isEmpty) return;
                    final ok = await controller.addComment(t.taskId, content);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(ok
                            ? 'Đã cập nhật bình luận công việc thành công!'
                            : 'Không thể gửi bình luận')));
                    if (ok) _commentController.clear();
                  },
                )
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatusAction(BuildContext context,
      TaskDetailController controller, TaskDetailModel t) {
    switch (t.status) {
      case 'Pending':
        return FilledButton.icon(
          icon: const Icon(Icons.play_arrow),
          label: const Text('Bắt đầu làm việc'),
          onPressed: () => controller.changeStatus(t.taskId, 'InProgress'),
        );
      case 'InProgress':
        return FilledButton.icon(
          icon: const Icon(Icons.check_circle_outline),
          label: const Text('Hoàn thành công việc'),
          onPressed: () => controller.changeStatus(t.taskId, 'Done'),
        );
      case 'Done':
        return const Chip(
          avatar: Icon(Icons.check_circle, color: Colors.white, size: 18),
          label: Text('Đã hoàn thành'),
          backgroundColor: Colors.teal,
          labelStyle: TextStyle(color: Colors.white),
        );
      default:
        return Text('Trạng thái hiện tại: ${t.status}',
            style: const TextStyle(color: Colors.black54));
    }
  }

  Widget _buildCommentTile(TaskCommentModel comment) {
    return Card(
      elevation: 0,
      color: Colors.grey.shade100,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        dense: true,
        leading: CircleAvatar(
            child: Text(comment.userFullName.isNotEmpty
                ? comment.userFullName.substring(0, 1).toUpperCase()
                : '?')),
        title: Text(
          comment.userEmail != null
              ? '${comment.userFullName} (${comment.userEmail})'
              : comment.userFullName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(comment.content),
        trailing: Text(
          DateFormat('dd/MM HH:mm').format(comment.createdAt),
          style: const TextStyle(fontSize: 11, color: Colors.black45),
        ),
      ),
    );
  }

  Widget _buildDateRow(String label, DateTime? date, {bool isAuto = false}) {
    final dateStr = date != null
        ? DateFormat('dd/MM/yyyy').format(date)
        : (isAuto ? 'Tự động kích hoạt theo trạng thái' : 'Chưa thiết lập');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(dateStr,
              style: TextStyle(
                  color: date != null ? Colors.black : Colors.blueGrey,
                  fontStyle:
                      date != null ? FontStyle.normal : FontStyle.italic)),
        ],
      ),
    );
  }

  Widget _buildParticipantTile(String roleLabel, UserModel user) {
    return Card(
      elevation: 0,
      color: Colors.grey.shade100,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
            child: Text(user.fullName.substring(0, 1).toUpperCase())),
        title: Text(user.fullName),
        subtitle: Text(user.email),
        trailing: Chip(
          label: Text(roleLabel, style: const TextStyle(fontSize: 11)),
        ),
      ),
    );
  }
}
