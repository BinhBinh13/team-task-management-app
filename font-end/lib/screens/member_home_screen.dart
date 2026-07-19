import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';
import '../controllers/task_controller.dart';

class MemberHomeScreen extends StatefulWidget {
  const MemberHomeScreen({Key? key}) : super(key: key);

  @override
  State<MemberHomeScreen> createState() => _MemberHomeScreenState();
}

class _MemberHomeScreenState extends State<MemberHomeScreen> {
  @override
  void initState() {
    super.initState();
    // Tự động gọi Database lấy thông tin Task khi vừa mở màn hình lên
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final currentUser = context.read<AuthController>().currentUser;
      if (currentUser != null && currentUser.email != null) {
        context.read<TaskController>().fetchTasksForMember(currentUser.email!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authController = context.watch<AuthController>();
    final taskController = context.watch<TaskController>();
    
    final currentUserEmail = authController.currentUser?.email ?? '';
    final activeTasks = taskController.activeTasks;
    final taskRequests = taskController.taskRequests;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Member page',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.blueAccent,
        elevation: 2,
        actions: [
          // NÚT CHUÔNG THÔNG BÁO NHẬN REQUEST TỪ ADMIN
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications, color: Colors.white, size: 28),
                onPressed: () => _showNotificationBellDialog(context, taskRequests, currentUserEmail),
              ),
              if (taskRequests.isNotEmpty)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      '${taskRequests.length}',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
            ],
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: taskController.loading
          ? const Center(child: CircularProgressIndicator())
          : taskController.errorMessage != null
              ? Center(child: Text(taskController.errorMessage!, style: const TextStyle(color: Colors.red, fontSize: 16)))
              : activeTasks.isEmpty
                  ? const Center(child: Text('Bạn chưa có công việc nào được nghiệm thu từ Database.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: activeTasks.length,
                      itemBuilder: (context, index) {
                        final task = activeTasks[index];
                        return _buildTaskCard(task, currentUserEmail);
                      },
                    ),
    );
  }

  // ==================== DIALOG XỬ LÝ CHẤP NHẬN / TỪ CHỐI TASK ====================
  void _showNotificationBellDialog(BuildContext context, List<dynamic> requests, String email) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.assignment_turned_in, color: Colors.blueAccent),
            SizedBox(width: 8),
            Text('Yêu cầu Task mới'),
          ],
        ),
        content: requests.isEmpty
            ? const Text('Không có thông báo hoặc yêu cầu task mới nào từ Admin.')
            : SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final req = requests[index];
                    return Card(
                      color: Colors.grey[100],
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        title: Text(req['title'] ?? req['taskName'] ?? 'Không tên', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(req['desc'] ?? req['description'] ?? ''),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.check_circle, color: Colors.green, size: 28),
                              onPressed: () async {
                                final success = await context.read<TaskController>().acceptTaskRequest(req['id'], email);
                                Navigator.pop(dialogContext);
                                if (success && mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã chấp nhận task thành công!')));
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.cancel, color: Colors.red, size: 28),
                              onPressed: () async {
                                final success = await context.read<TaskController>().declineTaskRequest(req['id'], email);
                                Navigator.pop(dialogContext);
                                if (success && mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã từ chối công việc.')));
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }

  // ==================== CARD TỪNG CÔNG VIỆC CHÍNH CỦA MEMBER ====================
  Widget _buildTaskCard(Map<String, dynamic> task, String email) {
    TextEditingController commentController = TextEditingController();
    final comments = task['comments'] as List<dynamic>? ?? [];

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(task['title'] ?? task['taskName'] ?? 'Nhiệm vụ', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(task['desc'] ?? task['description'] ?? '', style: TextStyle(color: Colors.grey[600])),
            const Divider(height: 24),

            // NÚT ĐỂ HIỂN THỊ TASK DETAIL VÀ THÀNH VIÊN THAM GIA
            ElevatedButton.icon(
              icon: const Icon(Icons.group, size: 20),
              label: const Text('Chi tiết task & Thành viên tham gia'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey[700], foregroundColor: Colors.white),
              onPressed: () => _showTaskDetailsBottomSheet(context, task),
            ),
            const SizedBox(height: 16),

            // CẬP NHẬT THỜI GIAN THỰC HIỆN TASK (START - END TASK)
            const Text('Thời gian thực hiện:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.play_circle_fill, color: Colors.green),
                    label: Text('Start: ${task['startTime'] ?? 'Chưa chọn'}'),
                    onPressed: () async {
                      TimeOfDay? time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                      if (time != null) {
                        context.read<TaskController>().updateTaskTime(task['id'], startTime: time.format(context));
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.stop_circle, color: Colors.red),
                    label: Text('End: ${task['endTime'] ?? 'Chưa chọn'}'),
                    onPressed: () async {
                      TimeOfDay? time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                      if (time != null) {
                        context.read<TaskController>().updateTaskTime(task['id'], endTime: time.format(context));
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // PHẦN BÌNH LUẬN (COMMENT)
            const Text('Bình luận & Tiến độ:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (comments.isNotEmpty)
              ...comments.map((comment) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• $comment', style: const TextStyle(fontStyle: FontStyle.italic)),
                  )).toList(),
            const SizedBox(height: 6),
            TextField(
              controller: commentController,
              decoration: InputDecoration(
                hintText: 'Nhập bình luận tiến độ...',
                isDense: true,
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send, color: Colors.blueAccent),
                  onPressed: () async {
                    if (commentController.text.isNotEmpty) {
                      final ok = await context.read<TaskController>().addComment(task['id'], commentController.text);
                      if (ok) commentController.clear();
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== BOTTOM SHEET CHI TIẾT VÀ THÀNH VIÊN THAM GIA ====================
  void _showTaskDetailsBottomSheet(BuildContext context, Map<String, dynamic> task) {
    final members = task['members'] as List<dynamic>? ?? ['Admin', 'member@gmail.com'];
    
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(task['title'] ?? task['taskName'] ?? 'Chi tiết', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Mô tả chi tiết: ${task['desc'] ?? task['description'] ?? "Không có mô tả."}', style: const TextStyle(fontSize: 15)),
              const Divider(height: 30),
              Row(
                children: const [
                  Icon(Icons.people, color: Colors.blueAccent),
                  SizedBox(width: 8),
                  Text('Thành viên cùng tham gia:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: members.map((member) {
                  final name = member.toString();
                  return Chip(
                    avatar: CircleAvatar(
                      backgroundColor: name == 'member@gmail.com' ? Colors.green : Colors.blueGrey,
                      child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?', style: const TextStyle(color: Colors.white, fontSize: 12)),
                    ),
                    label: Text(name),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}