package com.teamtaskmanagement.dto.request;

import java.time.LocalDate;

public class UpdateTaskRequest {
    private String taskName;
    private String description;
    private String priority;
    private String type;
    private String status;
    private LocalDate plannedStartDate;
    private LocalDate plannedEndDate;
    private Integer assigneeUserId;
    private Integer supervisorUserId;
    private Boolean clearAssignee;
    private Boolean clearSupervisor;

    public String getTaskName() { return taskName; }
    public void setTaskName(String taskName) { this.taskName = taskName; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public String getPriority() { return priority; }
    public void setPriority(String priority) { this.priority = priority; }
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public LocalDate getPlannedStartDate() { return plannedStartDate; }
    public void setPlannedStartDate(LocalDate plannedStartDate) { this.plannedStartDate = plannedStartDate; }
    public LocalDate getPlannedEndDate() { return plannedEndDate; }
    public void setPlannedEndDate(LocalDate plannedEndDate) { this.plannedEndDate = plannedEndDate; }
    public Integer getAssigneeUserId() { return assigneeUserId; }
    public void setAssigneeUserId(Integer assigneeUserId) { this.assigneeUserId = assigneeUserId; }
    public Integer getSupervisorUserId() { return supervisorUserId; }
    public void setSupervisorUserId(Integer supervisorUserId) { this.supervisorUserId = supervisorUserId; }
    public Boolean getClearAssignee() { return clearAssignee; }
    public void setClearAssignee(Boolean clearAssignee) { this.clearAssignee = clearAssignee; }
    public Boolean getClearSupervisor() { return clearSupervisor; }
    public void setClearSupervisor(Boolean clearSupervisor) { this.clearSupervisor = clearSupervisor; }
}
