import 'user_model.dart';

class AssignmentRequestModel {
  final int requestId;
  final int taskId;
  final String taskName;
  final UserModel assignedBy;
  final String status;
  final DateTime? respondedAt;
  final DateTime createdAt;

  AssignmentRequestModel({
    required this.requestId,
    required this.taskId,
    required this.taskName,
    required this.assignedBy,
    required this.status,
    this.respondedAt,
    required this.createdAt,
  });

  factory AssignmentRequestModel.fromJson(Map<String, dynamic> json) {
    return AssignmentRequestModel(
      requestId: json['requestId'] ?? 0,
      taskId: json['taskId'] ?? 0,
      taskName: json['taskName'] ?? 'Không có tên công việc',
      assignedBy: UserModel.fromJson(json['assignedBy']),
      status: json['status'] ?? 'Pending',
      respondedAt: json['respondedAt'] != null ? DateTime.parse(json['respondedAt']) : null,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toString()),
    );
  }
}