-- Adds columns to persist the member-facing start/end time-of-day picked on the Task card.
IF COL_LENGTH('[Task]', 'start_time') IS NULL
BEGIN
    ALTER TABLE [Task] ADD start_time NVARCHAR(20) NULL;
END;

IF COL_LENGTH('[Task]', 'end_time') IS NULL
BEGIN
    ALTER TABLE [Task] ADD end_time NVARCHAR(20) NULL;
END;
