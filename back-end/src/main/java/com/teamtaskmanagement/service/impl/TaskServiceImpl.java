package com.teamtaskmanagement.service.impl;

import com.teamtaskmanagement.dto.request.TaskTimeRequest;
import com.teamtaskmanagement.entity.Task;
import com.teamtaskmanagement.exception.ResourceNotFoundException;
import com.teamtaskmanagement.repository.TaskRepository;
import com.teamtaskmanagement.service.TaskService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class TaskServiceImpl implements TaskService {

    private final TaskRepository taskRepository;

    // Constructor Injection thuần túy
    public TaskServiceImpl(TaskRepository taskRepository) {
        this.taskRepository = taskRepository;
    }

    @Override
    public List<Task> getActiveTasksByEmail(String email) {
        return taskRepository.findByAssigneeEmailAndStatus(email, "ACTIVE");
    }

    @Override
    public List<Task> getTaskRequestsByEmail(String email) {
        return taskRepository.findByAssigneeEmailAndStatus(email, "PENDING");
    }

    @Override
    @Transactional
    public void acceptTask(Integer taskId) {
        Task task = taskRepository.findById(taskId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy Task với ID: " + taskId));
        
        task.setStatus("ACTIVE");
        taskRepository.save(task);
    }

    @Override
    @Transactional
    public void declineTask(Integer taskId) {
        Task task = taskRepository.findById(taskId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy Task với ID: " + taskId));
        
        task.setStatus("DECLINED");
        taskRepository.save(task);
    }

    @Override
    @Transactional
    public void updateTaskTime(Integer taskId, TaskTimeRequest timeRequest) {
        taskRepository.findById(taskId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy Task với ID: " + taskId));

        // ⚠️ TẠM ẨN: Do thực thể Task gốc của dự án chưa thiết kế trường startTime/endTime kiểu String.
        // Tạm thời in thông tin ra Console để đảm bảo ứng dụng không bị crash khi compile.
        System.out.println("Cập nhật thời gian cho Task [" + taskId + "]: " +
                "Start -> " + timeRequest.getStartTime() + ", End -> " + timeRequest.getEndTime());
    }

    @Override
    @Transactional
    public void addComment(Integer taskId, String content) {
        taskRepository.findById(taskId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy Task với ID: " + taskId));

        // Tạm thời ghi nhận thông tin ra cửa sổ Console log
        System.out.println("Ghi nhận bình luận mới cho Task [" + taskId + "]: " + content);
    }
}