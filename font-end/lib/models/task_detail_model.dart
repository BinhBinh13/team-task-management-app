import 'user_model.dart';

class TaskCommentModel {
  final int? userId;
  final String userFullName;
  final String? userEmail;
  final String? userAvatarUrl;
  final String content;
  final DateTime createdAt;

  TaskCommentModel({
    this.userId,
    required this.userFullName,
    this.userEmail,
    this.userAvatarUrl,
    required this.content,
    required this.createdAt,
  });

  factory TaskCommentModel.fromJson(Map<String, dynamic> json) => TaskCommentModel(
        userId: json['userId'],
        userFullName: json['userFullName'] ?? 'Ẩn danh',
        userEmail: json['userEmail'],
        userAvatarUrl: json['userAvatarUrl'],
        content: json['content'] ?? '',
        createdAt: DateTime.parse(json['createdAt']),
      );
}

class TaskDetailModel {
  final int taskId;
  final String taskName;
  final String? description;
  final DateTime plannedStartDate;
  final DateTime plannedEndDate;
  final DateTime? actualStartDate;
  final DateTime? actualEndDate;
  final String priority;
  final String status;
  final String type;
  final int projectId;
  final UserModel? assignee;   // Người thực hiện task
  final UserModel? supervisor; // Người giám sát
  final UserModel? reporter;   // Người báo cáo tạo task
  final List<TaskCommentModel> comments;

  TaskDetailModel({
    required this.taskId,
    required this.taskName,
    this.description,
    required this.plannedStartDate,
    required this.plannedEndDate,
    this.actualStartDate,
    this.actualEndDate,
    required this.priority,
    required this.status,
    required this.type,
    required this.projectId,
    this.assignee,
    this.supervisor,
    this.reporter,
    this.comments = const [],
  });

  factory TaskDetailModel.fromJson(Map<String, dynamic> json) {
    return TaskDetailModel(
      taskId: json['taskId'] ?? 0,
      taskName: json['taskName'] ?? '',
      description: json['description'],
      plannedStartDate: DateTime.parse(json['plannedStartDate']),
      plannedEndDate: DateTime.parse(json['plannedEndDate']),
      actualStartDate: json['actualStartDate'] != null ? DateTime.parse(json['actualStartDate']) : null,
      actualEndDate: json['actualEndDate'] != null ? DateTime.parse(json['actualEndDate']) : null,
      priority: json['priority'] ?? 'Medium',
      status: json['status'] ?? 'Pending',
      type: json['type'] ?? 'Feature',
      projectId: json['projectId'] ?? 0,
      assignee: json['assignee'] != null ? UserModel.fromJson(json['assignee']) : null,
      supervisor: json['supervisor'] != null ? UserModel.fromJson(json['supervisor']) : null,
      reporter: json['reporter'] != null ? UserModel.fromJson(json['reporter']) : null,
      comments: (json['comments'] as List<dynamic>?)?.map((e) => TaskCommentModel.fromJson(e)).toList() ?? [],
    );
  }
}