package com.teamtaskmanagement.repository;

import com.teamtaskmanagement.entity.ProjectMember;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface ProjectMemberRepository extends JpaRepository<ProjectMember, Integer> {
    boolean existsByProjectProjectIdAndUserUserId(Integer projectId, Integer userId);
    Optional<ProjectMember> findByProjectProjectIdAndUserUserId(Integer projectId, Integer userId);
    @EntityGraph(attributePaths = {"user", "user.role"})
    List<ProjectMember> findByProjectProjectId(Integer projectId);
    @EntityGraph(attributePaths = {"user", "user.role"})
    Page<ProjectMember> findByProjectProjectId(Integer projectId, Pageable pageable);
}
