-- Removes the generic ActivityLog audit trail (feature removed) and replaces it with a
-- dedicated task_comment table that only backs the task-comment feature.
CREATE TABLE task_comment (
    comment_id INT IDENTITY(1,1) PRIMARY KEY,
    task_id    INT NOT NULL,
    user_id    INT NOT NULL,
    content    NVARCHAR(MAX) NOT NULL,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_TaskComment_Task FOREIGN KEY (task_id) REFERENCES [Task](task_id),
    CONSTRAINT FK_TaskComment_User FOREIGN KEY (user_id) REFERENCES [User](user_id)
);

IF OBJECT_ID('[ActivityLog]', 'U') IS NOT NULL
BEGIN
    DROP TABLE [ActivityLog];
END;
