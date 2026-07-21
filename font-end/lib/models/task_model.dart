class TaskModel {
  final int taskId;
  final String taskName;
  final String? description;
  final String? status;
  final String? priority;
  final String? type;
  final DateTime? plannedStartDate;
  final DateTime? plannedEndDate;
  final DateTime? actualStartDate;
  final DateTime? actualEndDate;
  final List<String> comments;
  final List<String> members;
  final int? assigneeUserId;

  TaskModel({
    required this.taskId,
    required this.taskName,
    this.description,
    this.status,
    this.priority,
    this.type,
    this.plannedStartDate,
    this.plannedEndDate,
    this.actualStartDate,
    this.actualEndDate,
    this.comments = const [],
    this.members = const [],
    this.assigneeUserId,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
        taskId: json['taskId'],
        taskName: json['taskName'] ?? '',
        description: json['description'],
        status: json['status'],
        priority: json['priority'],
        type: json['type'],
        plannedStartDate: json['plannedStartDate'] != null ? DateTime.tryParse(json['plannedStartDate']) : null,
        plannedEndDate: json['plannedEndDate'] != null ? DateTime.tryParse(json['plannedEndDate']) : null,
        actualStartDate: json['actualStartDate'] != null ? DateTime.tryParse(json['actualStartDate']) : null,
        actualEndDate: json['actualEndDate'] != null ? DateTime.tryParse(json['actualEndDate']) : null,
        comments: (json['comments'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
        members: (json['members'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
        assigneeUserId: json['assigneeUserId'],
      );
}
