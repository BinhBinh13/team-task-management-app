package com.teamtaskmanagement.dto.response;

import java.time.LocalDateTime;

public class TaskCommentResponse {
    public Integer userId;
    public String userFullName;
    public String userEmail;
    public String userAvatarUrl;
    public String content;
    public LocalDateTime createdAt;
}
