import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';

class MemberHomeScreen extends StatefulWidget {
  const MemberHomeScreen({Key? key}) : super(key: key);

  @override
  State<MemberHomeScreen> createState() => _MemberHomeScreenState();
}

class _MemberHomeScreenState extends State<MemberHomeScreen> {
  // 1. Danh sách Yêu cầu công việc mới từ Admin (Dùng cho tính năng Chuông thông báo)
  List<Map<String, dynamic>> taskRequests = [
    {'id': '1', 'title': 'Thiết kế cơ sở dữ liệu Task', 'desc': 'Tối ưu hóa các bảng SQL Server.'},
  ];

  // 2. Danh sách Công việc đã chấp nhận làm (Active Tasks)
  List<Map<String, dynamic>> activeTasks = [
    {
      'id': '101',
      'title': 'Xây dựng API Đăng Nhập',
      'desc': 'Viết Spring Security và xử lý CORS.',
      'startTime': 'Chưa bắt đầu',
      'endTime': 'Chưa kết thúc',
      'members': ['Admin', 'member@gmail.com', 'Dev_Linh'],
      'comments': ['Đã sửa xong cấu hình CORS trên Backend']
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // THANH LAYOUT CHÍNH HIỂN THỊ "Member page"
      appBar: AppBar(
        title: const Text(
          'Member page',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.blueAccent,
        elevation: 2,
        actions: [
          // TÍNH NĂNG RESPONSE TO TASK REQUEST (ICON HÌNH CHUÔNG)
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications, color: Colors.white, size: 28),
                onPressed: () => _showNotificationBellDialog(context),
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
      body: activeTasks.isEmpty
          ? const Center(child: Text('Bạn chưa có công việc nào được chấp nhận.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: activeTasks.length,
              itemBuilder: (context, index) {
                final task = activeTasks[index];
                return _buildTaskCard(task, index);
              },
            ),
    );
  }

  // ==================== DIALOG HÌNH CHUÔNG THÔNG BÁO ====================
  void _showNotificationBellDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.assignment_turned_in, color: Colors.blueAccent),
            SizedBox(width: 8),
            Text('Yêu cầu Task mới'),
          ],
        ),
        content: taskRequests.isEmpty
            ? const Text('Không có thông báo hoặc yêu cầu task mới nào.')
            : SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: taskRequests.length,
                  itemBuilder: (context, index) {
                    final req = taskRequests[index];
                    return Card(
                      color: Colors.grey[100],
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        title: Text(req['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(req['desc']),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Nút Chấp nhận
                            IconButton(
                              icon: const Icon(Icons.check_circle, color: Colors.green, size: 28),
                              onPressed: () {
                                setState(() {
                                  // Chuyển Task Request sang danh sách Đang làm
                                  activeTasks.add({
                                    'id': req['id'],
                                    'title': req['title'],
                                    'desc': req['desc'],
                                    'startTime': 'Chưa bắt đầu',
                                    'endTime': 'Chưa kết thúc',
                                    'members': ['Admin', 'member@gmail.com'],
                                    'comments': []
                                  });
                                  taskRequests.removeAt(index);
                                });
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Đã chấp nhận thực hiện task!')),
                                );
                              },
                            ),
                            // Nút Từ chối
                            IconButton(
                              icon: const Icon(Icons.cancel, color: Colors.red, size: 28),
                              onPressed: () {
                                setState(() {
                                  taskRequests.removeAt(index);
                                });
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Đã từ chối thực hiện task.')),
                                );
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

  // ==================== CẤU TRÚC CARD HIỂN THỊ MỖI TASK ====================
  Widget _buildTaskCard(Map<String, dynamic> task, int index) {
    TextEditingController commentController = TextEditingController();

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(task['title'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 4),
            Text(task['desc'], style: TextStyle(color: Colors.grey[600])),
            const Divider(height: 24),

            // TÍNH NĂNG: HIỂN THỊ TASK DETAIL VÀ NGƯỜI THAM GIA
            ElevatedButton.icon(
              icon: const Icon(Icons.group, size: 20),
              label: const Text('Chi tiết task & Thành viên tham gia'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey[700], foregroundColor: Colors.white),
              onPressed: () => _showTaskDetailsBottomSheet(context, task),
            ),
            const SizedBox(height: 16),

            // TÍNH NĂNG: UPDATE TIME (START - END TASK)
            const Text('Thời gian thực hiện:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.play_circle_fill, color: Colors.green),
                    label: Text('Start: ${task['startTime']}'),
                    onPressed: () async {
                      TimeOfDay? time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                      if (time != null) {
                        setState(() {
                          activeTasks[index]['startTime'] = time.format(context);
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.stop_circle, color: Colors.red),
                    label: Text('End: ${task['endTime']}'),
                    onPressed: () async {
                      TimeOfDay? time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                      if (time != null) {
                        setState(() {
                          activeTasks[index]['endTime'] = time.format(context);
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // TÍNH NĂNG: COMMENT TASK
            const Text('Bình luận & Báo cáo:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...List.generate(task['comments'].length, (cIndex) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('• ${task['comments'][cIndex]}', style: const TextStyle(fontStyle: FontStyle.italic)),
            )),
            const SizedBox(height: 6),
            TextField(
              controller: commentController,
              decoration: InputDecoration(
                hintText: 'Nhập bình luận tiến độ...',
                isDense: true,
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send, color: Colors.blueAccent),
                  onPressed: () {
                    if (commentController.text.isNotEmpty) {
                      setState(() {
                        activeTasks[index]['comments'].add(commentController.text);
                      });
                      commentController.clear();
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

  // ==================== BOTTOM SHEET XEM THÀNH VIÊN VÀ CHI TIẾT ====================
  void _showTaskDetailsBottomSheet(BuildContext context, Map<String, dynamic> task) {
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
              Text(task['title'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Mô tả chi tiết: ${task['desc']}', style: const TextStyle(fontSize: 15)),
              const Divider(height: 30),
              Row(
                children: const [
                  Icon(Icons.people, color: Colors.blueAccent),
                  SizedBox(width: 8),
                  Text('Thành viên tham gia task:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: List.generate(task['members'].length, (mIndex) {
                  final memberName = task['members'][mIndex];
                  return Chip(
                    avatar: CircleAvatar(
                      backgroundColor: memberName == 'member@gmail.com' ? Colors.green : Colors.blueGrey,
                      child: Text(memberName[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 12)),
                    ),
                    label: Text(memberName),
                    backgroundColor: Colors.grey[200],
                  );
                }),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}