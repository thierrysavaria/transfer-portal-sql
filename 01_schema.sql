-- Transfer portal analysis: schema (SQL Server / T-SQL)
-- All teams, conferences and players in this repo are invented.
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'college_hockey_portal')
    CREATE DATABASE college_hockey_portal;
GO
USE college_hockey_portal;
GO

CREATE TABLE team_lookup (
    team_name  NVARCHAR(50) PRIMARY KEY,
    conference NVARCHAR(10) NOT NULL
);

-- One row per matched transfer: the season before the move and the season after.
-- Subsequent_* columns are the player's production at the new school.
CREATE TABLE master_matched_skaters_standardized (
    id             INT IDENTITY(1,1) PRIMARY KEY,
    Name           NVARCHAR(255) NOT NULL,
    Pos            CHAR(1)       NOT NULL CHECK (Pos IN ('F','D')),
    Year           INT           NOT NULL,      -- portal year
    Team           NVARCHAR(50)  NOT NULL REFERENCES team_lookup(team_name),
    EP_Team        NVARCHAR(50)  NULL REFERENCES team_lookup(team_name),
    YOE            INT,                         -- 1 = senior/grad, 2 = junior, 3 = sophomore
    GP             INT,
    Pts            INT,
    Subsequent_GP  INT,
    Subsequent_PPG FLOAT,
    Subsequent_PTS INT,
    original_league NVARCHAR(10),
    new_league      NVARCHAR(10)
);
GO
