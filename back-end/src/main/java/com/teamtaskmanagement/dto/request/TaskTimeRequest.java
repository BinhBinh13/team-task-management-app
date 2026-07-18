package com.teamtaskmanagement.dto.request;

public class TaskTimeRequest {
    private String startTime;
    private String endTime;

    // Getter và Setter thuần túy
    public String getStartTime() { return startTime; }
    public void setStartTime(String startTime) { this.startTime = startTime; }

    public String getEndTime() { return endTime; }
    public void setEndTime(String endTime) { this.endTime = endTime; }
}