import 'package:flutter/material.dart';
import '../../screens/task_detail_screen.dart';
import '../../screens/assignment_request_screen.dart';
import '../../screens/activity_log_screen.dart';

class AppRoutes {
  static const String activityLogs = '/activity-logs';
  static const String assignmentRequests = '/assignment-requests';
  static const String taskDetail = '/tasks';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    // Xử lý định tuyến cho URL dạng Web
    if (settings.name == assignmentRequests) {
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => const AssignmentRequestScreen(),
      );
    }
    
    if (settings.name == activityLogs) {
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => const ActivityLogScreen(projectId: 1),
      );
    }

    if (settings.name != null && settings.name!.startsWith(taskDetail)) {
      final Uri uri = Uri.parse(settings.name!);
      // Lấy ID trực tiếp từ cuối đường dẫn URL (ví dụ: /tasks/5)
      final taskId = int.tryParse(uri.pathSegments.last) ?? 
                     (settings.arguments as int? ?? 0);
      
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => TaskDetailScreen(taskId: taskId),
      );
    }

    return MaterialPageRoute(
      builder: (_) => const Scaffold(
        body: Center(child: Text('Đường dẫn URL không tồn tại')),
      ),
    );
  }
}