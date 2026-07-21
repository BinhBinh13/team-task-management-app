class ProjectModel {
  final int projectId;
  final String projectName;
  final int? ownerId;
  final String? ownerFullName;

  ProjectModel({
    required this.projectId,
    required this.projectName,
    this.ownerId,
    this.ownerFullName,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) => ProjectModel(
        projectId: json['projectId'],
        projectName: json['projectName'] ?? '',
        ownerId: json['ownerId'],
        ownerFullName: json['ownerFullName'],
      );
}
