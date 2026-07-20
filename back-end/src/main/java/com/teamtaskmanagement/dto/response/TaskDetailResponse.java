package com.teamtaskmanagement.dto.response;

import java.time.LocalDate;
import java.util.List;

public class TaskDetailResponse {
    public Integer taskId;
    public String taskName;
    public String description;
    public LocalDate plannedStartDate;
    public LocalDate plannedEndDate;
    public LocalDate actualStartDate;
    public LocalDate actualEndDate;
    public String priority;
    public String status;
    public String type;
    public Integer projectId;
    public UserSummaryResponse assignee;
    public UserSummaryResponse supervisor;
    public List<TaskCommentResponse> comments;
}
