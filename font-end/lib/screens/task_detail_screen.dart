import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../controllers/task_detail_controller.dart';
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
            if (controller.loading) return const Center(child: CircularProgressIndicator());
            if (controller.errorMessage != null) return Center(child: Text(controller.errorMessage!, style: const TextStyle(color: Colors.red)));
            
            final t = controller.task;
            if (t == null) return const Center(child: Text('Không tìm thấy dữ liệu công việc này'));

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(t.taskName, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Chip(
                    label: Text('Trạng thái: ${t.status}', style: const TextStyle(color: Colors.teal)),
                    backgroundColor: Colors.teal.shade50,
                  ),
                ),
                const SizedBox(height: 16),
                
                Text('Mô tả công việc', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(t.description ?? 'Không có mô tả chi tiết.', style: const TextStyle(color: Colors.black54)),
                const Divider(height: 32),

                // TIẾN ĐỘ THỜI GIAN (Hiển thị Start/End thực tế và kế hoạch)
                Text('Thời gian thực hiện', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                _buildDateRow('Ngày bắt đầu (Kế hoạch):', t.plannedStartDate),
                _buildDateRow('Ngày kết thúc (Kế hoạch):', t.plannedEndDate),
                _buildDateRow('Ngày bắt đầu (Thực tế):', t.actualStartDate, isAuto: true),
                _buildDateRow('Ngày hoàn thành (Thực tế):', t.actualEndDate, isAuto: true),
                const Divider(height: 32),

                // DANH SÁCH NHỮNG NGƯỜI THAM GIA TASK (Assignee, Supervisor, Reporter)
                Text('Thành viên tham gia', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                if (t.assignee != null) _buildParticipantTile('Người thực hiện', t.assignee!),
                if (t.supervisor != null) _buildParticipantTile('Người giám sát', t.supervisor!),
                if (t.reporter != null) _buildParticipantTile('Người tạo/báo cáo', t.reporter!),
                const Divider(height: 32),

                // FORM CẬP NHẬT TRẠNG THÁI & THÊM BÌNH LUẬN
                Text('Cập nhật tiến độ & Bình luận', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: ['Pending', 'InProgress', 'Done'].contains(t.status) ? t.status : 'Pending',
                  decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Cập nhật trạng thái mới'),
                  items: const [
                    DropdownMenuItem(value: 'Pending', child: Text('Pending (Chờ xử lý)')),
                    DropdownMenuItem(value: 'InProgress', child: Text('InProgress (Đang làm)')),
                    DropdownMenuItem(value: 'Done', child: Text('Done (Hoàn thành)')),
                  ],
                  onChanged: (newStatus) {
                    if (newStatus != null) {
                      controller.changeStatus(t.taskId, newStatus);
                    }
                  },
                ),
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
                  onPressed: () {
                    if (_commentController.text.trim().isNotEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Đã cập nhật bình luận công việc thành công!'))
                      );
                      _commentController.clear();
                    }
                  },
                )
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildDateRow(String label, DateTime? date, {bool isAuto = false}) {
    final dateStr = date != null ? DateFormat('dd/MM/yyyy').format(date) : (isAuto ? 'Tự động kích hoạt theo trạng thái' : 'Chưa thiết lập');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(dateStr, style: TextStyle(color: date != null ? Colors.black : Colors.blueGrey, fontStyle: date != null ? FontStyle.normal : FontStyle.italic)),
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
          backgroundImage: user.avatarUrl != null ? NetworkImage(user.avatarUrl!) : null,
          child: user.avatarUrl == null ? Text(user.fullName.substring(0, 1).toUpperCase()) : null,
        ),
        title: Text(user.fullName),
        subtitle: Text(user.email),
        trailing: Chip(
          label: Text(roleLabel, style: const TextStyle(fontSize: 11)),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}