package com.teamtaskmanagement.service;

import com.teamtaskmanagement.dto.request.TaskTimeRequest;
import com.teamtaskmanagement.entity.Task;
import java.util.List;

public interface TaskService {
    List<Task> getActiveTasksByEmail(String email);
    List<Task> getTaskRequestsByEmail(String email);
    void acceptTask(Integer taskId); // Đổi thành Integer
    void declineTask(Integer taskId); // Đổi thành Integer
    void updateTaskTime(Integer taskId, TaskTimeRequest timeRequest); // Đổi thành Integer
    void addComment(Integer taskId, String content); // Đổi thành Integer
}