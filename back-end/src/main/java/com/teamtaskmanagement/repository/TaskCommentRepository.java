package com.teamtaskmanagement.repository;

import com.teamtaskmanagement.entity.TaskComment;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface TaskCommentRepository extends JpaRepository<TaskComment, Integer> {
    @EntityGraph(attributePaths = "user")
    List<TaskComment> findByTaskTaskIdOrderByCreatedAtAsc(Integer taskId);

    List<TaskComment> findByTaskTaskId(Integer taskId);
}
