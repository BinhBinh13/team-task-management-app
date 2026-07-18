-- Baseline schema, generated from JPA entities (Role, User, Project, ProjectMember, Task, ActivityLog).
-- Must run before V1__auth_activity_support.sql (which adds RefreshToken and assumes these tables exist).

IF OBJECT_ID('[Role]', 'U') IS NULL
BEGIN
    CREATE TABLE [Role] (
        role_id   INT IDENTITY(1,1) PRIMARY KEY,
        role_name NVARCHAR(50) NOT NULL UNIQUE
    );
END;

IF OBJECT_ID('[User]', 'U') IS NULL
BEGIN
    CREATE TABLE [User] (
        user_id       INT IDENTITY(1,1) PRIMARY KEY,
        email         NVARCHAR(255) NOT NULL UNIQUE,
        password_hash NVARCHAR(255) NOT NULL,
        full_name     NVARCHAR(255) NOT NULL,
        phone         NVARCHAR(50) NULL,
        avatar_url    NVARCHAR(500) NULL,
        is_active     BIT NOT NULL DEFAULT 1,
        role_id       INT NULL,
        CONSTRAINT FK_User_Role FOREIGN KEY (role_id) REFERENCES [Role](role_id)
    );
END;

IF OBJECT_ID('[Project]', 'U') IS NULL
BEGIN
    CREATE TABLE [Project] (
        project_id   INT IDENTITY(1,1) PRIMARY KEY,
        project_name NVARCHAR(255) NOT NULL,
        owner_id     INT NULL,
        CONSTRAINT FK_Project_Owner FOREIGN KEY (owner_id) REFERENCES [User](user_id)
    );
END;

IF OBJECT_ID('[ProjectMember]', 'U') IS NULL
BEGIN
    CREATE TABLE [ProjectMember] (
        project_member_id INT IDENTITY(1,1) PRIMARY KEY,
        project_id         INT NOT NULL,
        user_id            INT NOT NULL,
        CONSTRAINT FK_ProjectMember_Project FOREIGN KEY (project_id) REFERENCES [Project](project_id),
        CONSTRAINT FK_ProjectMember_User FOREIGN KEY (user_id) REFERENCES [User](user_id)
    );
END;

IF OBJECT_ID('[Task]', 'U') IS NULL
BEGIN
    CREATE TABLE [Task] (
        task_id            INT IDENTITY(1,1) PRIMARY KEY,
        task_name          NVARCHAR(255) NOT NULL,
        description        NVARCHAR(MAX) NULL,
        status             NVARCHAR(50) NULL,
        priority           NVARCHAR(50) NULL,
        type               NVARCHAR(50) NULL,
        planned_start_date DATE NULL,
        planned_end_date   DATE NULL,
        actual_start_date  DATE NULL,
        actual_end_date    DATE NULL,
        project_id         INT NULL,
        assignee_id        INT NULL,
        supervisor_id      INT NULL,
        CONSTRAINT FK_Task_Project FOREIGN KEY (project_id) REFERENCES [Project](project_id),
        CONSTRAINT FK_Task_Assignee FOREIGN KEY (assignee_id) REFERENCES [User](user_id),
        CONSTRAINT FK_Task_Supervisor FOREIGN KEY (supervisor_id) REFERENCES [User](user_id)
    );
END;

IF OBJECT_ID('[ActivityLog]', 'U') IS NULL
BEGIN
    CREATE TABLE [ActivityLog] (
        log_id     INT IDENTITY(1,1) PRIMARY KEY,
        task_id    INT NULL,
        user_id    INT NULL,
        action     NVARCHAR(100) NULL,
        old_value  NVARCHAR(MAX) NULL,
        new_value  NVARCHAR(MAX) NULL,
        created_at DATETIME2 NOT NULL DEFAULT GETDATE(),
        CONSTRAINT FK_ActivityLog_Task FOREIGN KEY (task_id) REFERENCES [Task](task_id),
        CONSTRAINT FK_ActivityLog_User FOREIGN KEY (user_id) REFERENCES [User](user_id)
    );
END;
