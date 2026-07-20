package com.teamtaskmanagement.repository;

import com.teamtaskmanagement.entity.Project;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.List;

public interface ProjectRepository extends JpaRepository<Project, Integer> {
    boolean existsByProjectIdAndOwnerUserId(Integer projectId, Integer ownerId);

    @EntityGraph(attributePaths = "owner")
    List<Project> findByOwnerUserId(Integer ownerId);

    @EntityGraph(attributePaths = "owner")
    @Query("select p from Project p join ProjectMember pm on pm.project = p where pm.user.userId = :userId")
    List<Project> findByMemberUserId(@Param("userId") Integer userId);
}
