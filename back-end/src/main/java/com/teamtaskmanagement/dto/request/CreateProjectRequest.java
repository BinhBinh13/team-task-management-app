package com.teamtaskmanagement.dto.request;

import jakarta.validation.constraints.NotBlank;

public class CreateProjectRequest {
    @NotBlank(message = "projectName is required")
    private String projectName;

    public String getProjectName() { return projectName; }
    public void setProjectName(String projectName) { this.projectName = projectName; }
}
