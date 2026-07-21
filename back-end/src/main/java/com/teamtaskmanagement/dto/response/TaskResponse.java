package com.teamtaskmanagement.dto.response;

import java.time.LocalDate;
import java.util.List;

public class TaskResponse {
    public Integer taskId;
    public String taskName;
    public String description;
    public String status;
    public String priority;
    public String type;
    public LocalDate plannedStartDate;
    public LocalDate plannedEndDate;
    public LocalDate actualStartDate;
    public LocalDate actualEndDate;
    public List<String> comments;
    public List<String> members;
    public Integer assigneeUserId;
    public String assignedByName;
    public String assignedByEmail;
}
