package com.teamtaskmanagement.service;

import com.teamtaskmanagement.dto.request.ChangeTaskStatusRequest;
import com.teamtaskmanagement.dto.request.CreateTaskRequest;
import com.teamtaskmanagement.dto.request.UpdateTaskRequest;
import com.teamtaskmanagement.dto.response.TaskDetailResponse;
import com.teamtaskmanagement.dto.response.TaskResponse;
import java.util.List;

public interface TaskService {
    List<TaskResponse> getActiveTasksByEmail(String email);
    List<TaskResponse> getTaskRequestsByEmail(String email);
    void acceptTask(Integer taskId); // Đổi thành Integer
    void declineTask(Integer taskId); // Đổi thành Integer
    void addComment(Integer taskId, String content); // Đổi thành Integer

    List<TaskResponse> getTasksByProject(Integer projectId);
    TaskDetailResponse getTaskDetail(Integer taskId);
    TaskDetailResponse createTask(CreateTaskRequest request);
    TaskDetailResponse updateTask(Integer taskId, UpdateTaskRequest request);
    void deleteTask(Integer taskId);
    TaskDetailResponse updateStatus(Integer taskId, ChangeTaskStatusRequest request);
}