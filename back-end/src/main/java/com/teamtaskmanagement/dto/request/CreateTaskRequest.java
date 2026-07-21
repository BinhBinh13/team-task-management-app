package com.teamtaskmanagement.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import java.time.LocalDate;

public class CreateTaskRequest {
    @NotNull(message = "projectId is required")
    private Integer projectId;

    @NotBlank(message = "taskName is required")
    private String taskName;

    private String description;
    private String priority;
    private String type;

    @NotNull(message = "plannedStartDate is required")
    private LocalDate plannedStartDate;

    @NotNull(message = "plannedEndDate is required")
    private LocalDate plannedEndDate;
    private Integer assigneeUserId;
    private Integer supervisorUserId;

    public Integer getProjectId() { return projectId; }
    public void setProjectId(Integer projectId) { this.projectId = projectId; }
    public String getTaskName() { return taskName; }
    public void setTaskName(String taskName) { this.taskName = taskName; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public String getPriority() { return priority; }
    public void setPriority(String priority) { this.priority = priority; }
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
    public LocalDate getPlannedStartDate() { return plannedStartDate; }
    public void setPlannedStartDate(LocalDate plannedStartDate) { this.plannedStartDate = plannedStartDate; }
    public LocalDate getPlannedEndDate() { return plannedEndDate; }
    public void setPlannedEndDate(LocalDate plannedEndDate) { this.plannedEndDate = plannedEndDate; }
    public Integer getAssigneeUserId() { return assigneeUserId; }
    public void setAssigneeUserId(Integer assigneeUserId) { this.assigneeUserId = assigneeUserId; }
    public Integer getSupervisorUserId() { return supervisorUserId; }
    public void setSupervisorUserId(Integer supervisorUserId) { this.supervisorUserId = supervisorUserId; }
}
