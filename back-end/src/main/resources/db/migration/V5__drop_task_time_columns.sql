-- Removes the manual start_time/end_time-of-day columns (feature removed; superseded by
-- actual_start_date/actual_end_date which are set automatically on status transitions).
IF COL_LENGTH('[Task]', 'start_time') IS NOT NULL
BEGIN
    ALTER TABLE [Task] DROP COLUMN start_time;
END;

IF COL_LENGTH('[Task]', 'end_time') IS NOT NULL
BEGIN
    ALTER TABLE [Task] DROP COLUMN end_time;
END;
