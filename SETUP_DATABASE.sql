USE master;
GO
IF DB_ID('MintorDB') IS NULL
    CREATE DATABASE MintorDB;
GO
USE MintorDB;
GO


CREATE OR ALTER PROCEDURE createAllTables
AS
BEGIN
    SET NOCOUNT ON;

    CREATE TABLE [User] (
        UserID             INT IDENTITY(1,1) PRIMARY KEY,
        FirstName          VARCHAR(30)  NOT NULL,
        LastName           VARCHAR(30)  NOT NULL,
        Email              VARCHAR(100) NOT NULL UNIQUE,
        Address            VARCHAR(150) NULL,
        DateOfBirth        DATE         NULL,
        Username           VARCHAR(30)  NOT NULL UNIQUE,
        [Password]         VARCHAR(30)  NOT NULL,
        [Rank]             INT          NOT NULL CHECK ([Rank] BETWEEN 1 AND 5),
        AccountStatus      VARCHAR(20)  NOT NULL DEFAULT 'Active'
                           CHECK (AccountStatus IN ('Active', 'Suspended', 'Deactivated')),
        RegistrationDate   DATE         NOT NULL DEFAULT CAST(GETDATE() AS DATE),
        PreferredLanguage  VARCHAR(30)  NULL
    );

    CREATE TABLE UserPhone (
        UserID       INT         NOT NULL,
        PhoneNumber  VARCHAR(15) NOT NULL,
        PRIMARY KEY (UserID, PhoneNumber),
        FOREIGN KEY (UserID) REFERENCES [User](UserID)
    );

    CREATE TABLE Student (
        UserID            INT          PRIMARY KEY,
        GradeLevel        VARCHAR(30)  NULL,
        AcademicInterest  VARCHAR(100) NULL,
        FOREIGN KEY (UserID) REFERENCES [User](UserID)
    );

    CREATE TABLE Tutor (
        UserID              INT           PRIMARY KEY,
        YearsOfExperience   INT           NOT NULL DEFAULT 0 CHECK (YearsOfExperience >= 0),
        HourlyRate          DECIMAL(10,2) NOT NULL CHECK (HourlyRate > 0),
        VerificationStatus  VARCHAR(20)   NOT NULL DEFAULT 'Unverified'
                            CHECK (VerificationStatus IN ('Unverified', 'Verified')),
        FOREIGN KEY (UserID) REFERENCES [User](UserID)
    );

    CREATE TABLE Staff (
        UserID  INT PRIMARY KEY,
        FOREIGN KEY (UserID) REFERENCES [User](UserID)
    );

    CREATE TABLE SupportAgent (
        UserID  INT PRIMARY KEY,
        FOREIGN KEY (UserID) REFERENCES Staff(UserID)
    );

    CREATE TABLE TeamLead (
        UserID  INT PRIMARY KEY,
        FOREIGN KEY (UserID) REFERENCES Staff(UserID)
    );

    CREATE TABLE Course (
        CourseID         INT IDENTITY(1,1) PRIMARY KEY,
        CourseName       VARCHAR(100) NOT NULL,
        SubjectCategory  VARCHAR(50)  NOT NULL,
        [Description]    VARCHAR(255) NULL,
        [Language]       VARCHAR(30)  NOT NULL,
        CONSTRAINT UQ_Course_Name_Language UNIQUE (CourseName, [Language])
    );

    CREATE TABLE Enrolls (
        StudentID           INT          NOT NULL,
        CourseID            INT          NOT NULL,
        EnrollmentDate      DATE         NOT NULL DEFAULT CAST(GETDATE() AS DATE),
        ProgressPercentage  DECIMAL(5,2) NOT NULL DEFAULT 0
                            CHECK (ProgressPercentage BETWEEN 0 AND 100),
        [Status]            VARCHAR(20)  NOT NULL DEFAULT 'Active'
                            CHECK ([Status] IN ('Active', 'Completed', 'Withdrawn')),
        PRIMARY KEY (StudentID, CourseID),
        FOREIGN KEY (StudentID) REFERENCES Student(UserID),
        FOREIGN KEY (CourseID)  REFERENCES Course(CourseID)
    );

    /* One row per tutor-course pairing. The row may exist before a teaching
       request (Submit_Assessment creates it), so rate/approval are nullable. */
    CREATE TABLE Teaches (
        TutorID           INT           NOT NULL,
        CourseID          INT           NOT NULL,
        HourlyRate        DECIMAL(10,2) NULL CHECK (HourlyRate > 0 AND HourlyRate <= 500.00),
        ApprovalStatus    VARCHAR(20)   NULL
                          CHECK (ApprovalStatus IN ('Pending', 'Approved', 'Rejected')),
        AuthorizedDate    DATE          NULL,
        AssessmentScore   INT           NULL CHECK (AssessmentScore BETWEEN 0 AND 100),
        AssessmentResult  VARCHAR(10)   NULL CHECK (AssessmentResult IN ('Pass', 'Fail')),
        PRIMARY KEY (TutorID, CourseID),
        FOREIGN KEY (TutorID)  REFERENCES Tutor(UserID),
        FOREIGN KEY (CourseID) REFERENCES Course(CourseID),
        CONSTRAINT CK_Teaches_Result_Matches_Score CHECK (
            (AssessmentScore IS NULL AND AssessmentResult IS NULL)
         OR (AssessmentScore >= 60 AND AssessmentResult = 'Pass')
         OR (AssessmentScore <  60 AND AssessmentResult = 'Fail')),
        CONSTRAINT CK_Teaches_Request_Has_Rate CHECK (
            ApprovalStatus IS NULL OR HourlyRate IS NOT NULL),
        CONSTRAINT CK_Teaches_Approved_Has_Date CHECK (
            ApprovalStatus <> 'Approved' OR AuthorizedDate IS NOT NULL)
    );

    CREATE TABLE AvailabilitySlot (
        TutorID    INT         NOT NULL,
        SlotNo     INT         NOT NULL CHECK (SlotNo >= 1),
        DayOfWeek  VARCHAR(10) NOT NULL
                   CHECK (DayOfWeek IN ('Monday', 'Tuesday', 'Wednesday', 'Thursday',
                                        'Friday', 'Saturday', 'Sunday')),
        StartTime  TIME        NOT NULL,
        EndTime    TIME        NOT NULL,
        PRIMARY KEY (TutorID, SlotNo),
        FOREIGN KEY (TutorID) REFERENCES Tutor(UserID),
        CONSTRAINT CK_Slot_Start_Before_End CHECK (StartTime < EndTime)
    );

    CREATE TABLE [Session] (
        SessionID           INT IDENTITY(1,1) PRIMARY KEY,
        ScheduledStartTime  DATETIME    NOT NULL,
        Duration            INT         NOT NULL CHECK (Duration BETWEEN 30 AND 180),
        SessionType         VARCHAR(20) NOT NULL CHECK (SessionType IN ('One-on-One', 'Group')),
        MaxCapacity         INT         NOT NULL,
        [Status]            VARCHAR(20) NOT NULL DEFAULT 'Scheduled'
                            CHECK ([Status] IN ('Scheduled', 'Completed', 'Cancelled')),
        CourseID            INT         NOT NULL,
        OwnerTutorID        INT         NOT NULL,
        CoverTutorID        INT         NULL,
        SlotTutorID         INT         NULL,
        SlotNo              INT         NULL,
        FOREIGN KEY (CourseID)     REFERENCES Course(CourseID),
        FOREIGN KEY (OwnerTutorID) REFERENCES Tutor(UserID),
        FOREIGN KEY (CoverTutorID) REFERENCES Tutor(UserID),
        /* Removing a slot must not delete session history: unlink it instead. */
        FOREIGN KEY (SlotTutorID, SlotNo) REFERENCES AvailabilitySlot(TutorID, SlotNo)
            ON DELETE SET NULL,
        CONSTRAINT CK_Session_Type_Capacity CHECK (
            (SessionType = 'One-on-One' AND MaxCapacity = 1)
         OR (SessionType = 'Group'      AND MaxCapacity BETWEEN 2 AND 20)),
        CONSTRAINT CK_Session_Cover_Not_Owner CHECK (
            CoverTutorID IS NULL OR CoverTutorID <> OwnerTutorID),
        CONSTRAINT CK_Session_Slot_Is_Owners CHECK (
            SlotTutorID IS NULL OR SlotTutorID = OwnerTutorID)
    );

    CREATE TABLE Attends (
        StudentID         INT          NOT NULL,
        SessionID         INT          NOT NULL,
        AttendanceStatus  VARCHAR(20)  NULL
                          CHECK (AttendanceStatus IN ('Attended', 'Absent', 'Excused')),
        Feedback          VARCHAR(500) NULL,
        PRIMARY KEY (StudentID, SessionID),
        FOREIGN KEY (StudentID) REFERENCES Student(UserID),
        FOREIGN KEY (SessionID) REFERENCES [Session](SessionID)
    );

    CREATE TABLE TimeOffRequest (
        RequestID              INT IDENTITY(1,1) PRIMARY KEY,
        StartDate              DATE         NOT NULL,
        EndDate                DATE         NOT NULL,
        Reason                 VARCHAR(255) NULL,
        ApprovalStatus         VARCHAR(20)  NOT NULL DEFAULT 'Pending'
                               CHECK (ApprovalStatus IN ('Pending', 'Approved', 'Rejected')),
        TutorID                INT          NOT NULL,
        ApprovedByTeamLeadID   INT          NULL,
        FOREIGN KEY (TutorID)              REFERENCES Tutor(UserID),
        FOREIGN KEY (ApprovedByTeamLeadID) REFERENCES TeamLead(UserID),
        CONSTRAINT CK_TimeOff_Dates CHECK (EndDate >= StartDate)
    );

    CREATE TABLE Wallet (
        WalletID   INT IDENTITY(1,1) PRIMARY KEY,
        StudentID  INT NOT NULL UNIQUE,
        FOREIGN KEY (StudentID) REFERENCES Student(UserID)
    );

    CREATE TABLE [Transaction] (
        TransactionID    INT IDENTITY(1,1) PRIMARY KEY,
        Amount           DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
        TransactionType  VARCHAR(20)   NOT NULL
                         CHECK (TransactionType IN ('Top-Up', 'Session Payment', 'Refund')),
        TransactionDate  DATETIME      NOT NULL DEFAULT GETDATE(),
        [Status]         VARCHAR(20)   NOT NULL CHECK ([Status] IN ('Pending', 'Completed')),
        WalletID         INT           NOT NULL,
        SessionID        INT           NULL,
        FOREIGN KEY (WalletID)  REFERENCES Wallet(WalletID),
        FOREIGN KEY (SessionID) REFERENCES [Session](SessionID),
        /* Top-ups are not tied to a session; payments and refunds are. */
        CONSTRAINT CK_Transaction_Session_Link CHECK (
            (TransactionType = 'Top-Up' AND SessionID IS NULL)
         OR (TransactionType <> 'Top-Up' AND SessionID IS NOT NULL)),
        /* Only session payments can be Pending. */
        CONSTRAINT CK_Transaction_Pending_Only_Payment CHECK (
            [Status] = 'Completed' OR TransactionType = 'Session Payment')
    );

    CREATE TABLE Review (
        ReviewID        INT IDENTITY(1,1) PRIMARY KEY,
        Rating          INT          NOT NULL CHECK (Rating BETWEEN 1 AND 5),
        Comments        VARCHAR(500) NULL,
        SubmissionDate  DATE         NOT NULL DEFAULT CAST(GETDATE() AS DATE),
        StudentID       INT          NOT NULL,
        SessionID       INT          NOT NULL,
        FOREIGN KEY (StudentID) REFERENCES Student(UserID),
        FOREIGN KEY (SessionID) REFERENCES [Session](SessionID),
        CONSTRAINT UQ_Review_Student_Session UNIQUE (StudentID, SessionID)
    );

    CREATE TABLE Dispute (
        DisputeID              INT IDENTITY(1,1) PRIMARY KEY,
        SubmissionDate         DATE         NOT NULL DEFAULT CAST(GETDATE() AS DATE),
        [Description]          VARCHAR(500) NOT NULL,
        Category               VARCHAR(20)  NOT NULL
                               CHECK (Category IN ('Payment', 'Conduct', 'Quality')),
        [Status]               VARCHAR(20)  NOT NULL DEFAULT 'Open'
                               CHECK ([Status] IN ('Open', 'Escalated', 'Resolved')),
        RaisedByUserID         INT          NOT NULL,
        HandledByAgentID       INT          NULL,   
        EscalatedToTeamLeadID  INT          NULL,
        SessionID              INT          NULL,
        TransactionID          INT          NULL,
        FOREIGN KEY (RaisedByUserID)        REFERENCES [User](UserID),
        FOREIGN KEY (HandledByAgentID)      REFERENCES SupportAgent(UserID),
        FOREIGN KEY (EscalatedToTeamLeadID) REFERENCES TeamLead(UserID),
        FOREIGN KEY (SessionID)             REFERENCES [Session](SessionID),
        FOREIGN KEY (TransactionID)         REFERENCES [Transaction](TransactionID),
        CONSTRAINT CK_Dispute_Payment_Needs_Transaction CHECK (
            Category <> 'Payment' OR TransactionID IS NOT NULL),
        CONSTRAINT CK_Dispute_Has_Handler CHECK (
            HandledByAgentID IS NOT NULL OR EscalatedToTeamLeadID IS NOT NULL),
        CONSTRAINT CK_Dispute_Escalated_Has_TeamLead CHECK (
            [Status] <> 'Escalated' OR EscalatedToTeamLeadID IS NOT NULL)
    );

    CREATE TABLE Document (
        DocumentID          INT IDENTITY(1,1) PRIMARY KEY,
        DocumentType        VARCHAR(30)  NOT NULL
                            CHECK (DocumentType IN ('Tutor Certification', 'Government ID',
                                                    'Dispute Evidence')),
        [Description]       VARCHAR(255) NULL,
        [FileName]          VARCHAR(100) NOT NULL,
        StorageLocation     VARCHAR(255) NOT NULL,
        FileSize            INT          NOT NULL CHECK (FileSize > 0),
        UploadDate          DATE         NOT NULL DEFAULT CAST(GETDATE() AS DATE),
        VerificationStatus  VARCHAR(20)  NOT NULL DEFAULT 'Pending'
                            CHECK (VerificationStatus IN ('Pending', 'Verified', 'Rejected')),
        UploadedByUserID    INT          NOT NULL,
        DisputeID           INT          NULL,
        VerifiedByAgentID   INT          NULL,
        FOREIGN KEY (UploadedByUserID)  REFERENCES [User](UserID),
        FOREIGN KEY (DisputeID)         REFERENCES Dispute(DisputeID),
        FOREIGN KEY (VerifiedByAgentID) REFERENCES SupportAgent(UserID),
        /* Dispute Evidence must be linked to a dispute; other types must not be. */
        CONSTRAINT CK_Document_Dispute_Link CHECK (
            (DocumentType = 'Dispute Evidence' AND DisputeID IS NOT NULL)
         OR (DocumentType <> 'Dispute Evidence' AND DisputeID IS NULL))
    );
END;
GO


CREATE OR ALTER PROCEDURE dropAllTables
AS
BEGIN
    SET NOCOUNT ON;

    DROP TABLE IF EXISTS Document;
    DROP TABLE IF EXISTS Dispute;
    DROP TABLE IF EXISTS Review;
    DROP TABLE IF EXISTS [Transaction];
    DROP TABLE IF EXISTS Wallet;
    DROP TABLE IF EXISTS TimeOffRequest;
    DROP TABLE IF EXISTS Attends;
    DROP TABLE IF EXISTS [Session];
    DROP TABLE IF EXISTS AvailabilitySlot;
    DROP TABLE IF EXISTS Teaches;
    DROP TABLE IF EXISTS Enrolls;
    DROP TABLE IF EXISTS Course;
    DROP TABLE IF EXISTS SupportAgent;
    DROP TABLE IF EXISTS TeamLead;
    DROP TABLE IF EXISTS Staff;
    DROP TABLE IF EXISTS Tutor;
    DROP TABLE IF EXISTS Student;
    DROP TABLE IF EXISTS UserPhone;
    DROP TABLE IF EXISTS [User];
END;
GO


CREATE OR ALTER PROCEDURE dropAllProceduresFunctionsViews
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sql NVARCHAR(MAX) = N'';

    SELECT @sql = @sql +
           CASE o.type
               WHEN 'P'  THEN N'DROP PROCEDURE '
               WHEN 'V'  THEN N'DROP VIEW '
               ELSE           N'DROP FUNCTION '
           END
           + QUOTENAME(SCHEMA_NAME(o.schema_id)) + N'.' + QUOTENAME(o.name) + N';'
           + CHAR(13) + CHAR(10)
    FROM sys.objects AS o
    WHERE o.type IN ('P', 'FN', 'IF', 'TF', 'V')
      AND o.is_ms_shipped = 0
      AND o.object_id <> @@PROCID;

    IF @sql <> N''
        EXEC sp_executesql @sql;
END;
GO


CREATE OR ALTER PROCEDURE clearAllTables
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM Document;
    DELETE FROM Dispute;
    DELETE FROM Review;
    DELETE FROM [Transaction];
    DELETE FROM Wallet;
    DELETE FROM TimeOffRequest;
    DELETE FROM Attends;
    DELETE FROM [Session];
    DELETE FROM AvailabilitySlot;
    DELETE FROM Teaches;
    DELETE FROM Enrolls;
    DELETE FROM Course;
    DELETE FROM SupportAgent;
    DELETE FROM TeamLead;
    DELETE FROM Staff;
    DELETE FROM Tutor;
    DELETE FROM Student;
    DELETE FROM UserPhone;
    DELETE FROM [User];

    /* RESEED 0 makes the next ID 1 only if the table has been used before.
       For a table that never had a row, RESEED 0 would make the next ID 0,
       so those tables are skipped (their next ID is already 1). */
    DECLARE @tbl NVARCHAR(300);

    DECLARE id_cursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT QUOTENAME(SCHEMA_NAME(t.schema_id)) + N'.' + QUOTENAME(t.name)
        FROM sys.identity_columns AS ic
        JOIN sys.tables AS t ON t.object_id = ic.object_id
        WHERE t.is_ms_shipped = 0
          AND ic.last_value IS NOT NULL;

    OPEN id_cursor;
    FETCH NEXT FROM id_cursor INTO @tbl;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        DBCC CHECKIDENT (@tbl, RESEED, 0) WITH NO_INFOMSGS;
        FETCH NEXT FROM id_cursor INTO @tbl;
    END;
    CLOSE id_cursor;
    DEALLOCATE id_cursor;
END;
GO


IF OBJECT_ID('dbo.[User]', 'U') IS NULL
    EXEC createAllTables;





GO


CREATE OR ALTER VIEW allUserProfiles
AS
SELECT
    u.UserID                          AS user_id,
    u.FirstName + ' ' + u.LastName    AS full_name,
    u.Username                        AS username,
    u.Email                           AS email,
    CASE
        WHEN s.UserID  IS NOT NULL AND t.UserID IS NOT NULL THEN 'Peer Tutor'
        WHEN t.UserID  IS NOT NULL                          THEN 'Tutor'
        WHEN s.UserID  IS NOT NULL                          THEN 'Student'
        WHEN sa.UserID IS NOT NULL                          THEN 'Support Agent'
        WHEN tl.UserID IS NOT NULL                          THEN 'Team Lead'
    END                               AS role,
    u.AccountStatus                   AS account_status,
    u.RegistrationDate                AS registration_date
FROM [User] AS u
LEFT JOIN Student      AS s  ON s.UserID  = u.UserID
LEFT JOIN Tutor        AS t  ON t.UserID  = u.UserID
LEFT JOIN SupportAgent AS sa ON sa.UserID = u.UserID
LEFT JOIN TeamLead     AS tl ON tl.UserID = u.UserID;
GO


CREATE OR ALTER VIEW CourseCatalog
AS
SELECT
    c.CourseID         AS course_id,
    c.CourseName       AS course_name,
    c.SubjectCategory  AS subject_category,
    c.[Language]       AS [language],
    (SELECT COUNT(*)
     FROM Teaches AS te
     WHERE te.CourseID = c.CourseID
       AND te.ApprovalStatus = 'Approved')  AS approved_tutors,
    (SELECT COUNT(*)
     FROM Enrolls AS e
     WHERE e.CourseID = c.CourseID
       AND e.[Status] = 'Active')           AS active_enrollments
FROM Course AS c;
GO


CREATE OR ALTER VIEW TutorProfiles
AS
SELECT
    t.UserID                         AS tutor_id,
    u.FirstName + ' ' + u.LastName   AS tutor_name,
    t.YearsOfExperience              AS years_of_experience,
    t.HourlyRate                     AS hourly_rate,
    t.VerificationStatus             AS verification_status,
    r.avg_rating,
    ISNULL(r.reviews_count, 0)       AS reviews_count,
    (SELECT COUNT(*)
     FROM Teaches AS te
     WHERE te.TutorID = t.UserID
       AND te.ApprovalStatus = 'Approved') AS approved_courses
FROM Tutor AS t
JOIN [User] AS u ON u.UserID = t.UserID
OUTER APPLY (
    SELECT CAST(AVG(CAST(rv.Rating AS DECIMAL(5,2))) AS DECIMAL(3,2)) AS avg_rating,
           COUNT(*)                                                 AS reviews_count
    FROM Review AS rv
    JOIN [Session] AS se ON se.SessionID = rv.SessionID
    WHERE COALESCE(se.CoverTutorID, se.OwnerTutorID) = t.UserID
) AS r;
GO


CREATE OR ALTER VIEW UpcomingSessions
AS
SELECT
    se.SessionID                        AS session_id,
    c.CourseName                        AS course_name,
    u.FirstName + ' ' + u.LastName      AS tutor_name,
    se.ScheduledStartTime               AS scheduled_start_time,
    se.Duration                         AS duration,
    se.SessionType                      AS session_type,
    se.MaxCapacity                      AS max_capacity,
    b.booked_count,
    se.MaxCapacity - b.booked_count     AS seats_left
FROM [Session] AS se
JOIN Course AS c ON c.CourseID = se.CourseID
JOIN [User] AS u ON u.UserID   = COALESCE(se.CoverTutorID, se.OwnerTutorID)
CROSS APPLY (
    SELECT COUNT(*) AS booked_count
    FROM Attends AS a
    WHERE a.SessionID = se.SessionID
) AS b
WHERE se.[Status] = 'Scheduled'
  AND se.ScheduledStartTime > GETDATE();
GO


CREATE OR ALTER VIEW PendingTeachingRequests
AS
SELECT
    te.TutorID                        AS tutor_id,
    u.FirstName + ' ' + u.LastName    AS tutor_name,
    te.CourseID                       AS course_id,
    c.CourseName                      AS course_name,
    CAST(CASE WHEN EXISTS (SELECT 1 FROM Student AS s WHERE s.UserID = te.TutorID)
              THEN 1 ELSE 0 END AS BIT) AS is_peer_tutor,
    te.AssessmentScore                AS assessment_score,
    te.HourlyRate                     AS hourly_rate
FROM Teaches AS te
JOIN [User] AS u ON u.UserID   = te.TutorID
JOIN Course AS c ON c.CourseID = te.CourseID
WHERE te.ApprovalStatus = 'Pending';
GO


CREATE OR ALTER VIEW PendingTimeOffRequests
AS
SELECT
    tr.RequestID                      AS request_id,
    tr.TutorID                        AS tutor_id,
    u.FirstName + ' ' + u.LastName    AS tutor_name,
    tr.StartDate                      AS start_date,
    tr.EndDate                        AS end_date,
    tr.Reason                         AS reason,
    (SELECT COUNT(*)
     FROM [Session] AS se
     WHERE se.[Status] = 'Scheduled'
       AND COALESCE(se.CoverTutorID, se.OwnerTutorID) = tr.TutorID
       AND CAST(se.ScheduledStartTime AS DATE) BETWEEN tr.StartDate AND tr.EndDate
    )                                 AS overlapping_sessions
FROM TimeOffRequest AS tr
JOIN [User] AS u ON u.UserID = tr.TutorID
WHERE tr.ApprovalStatus = 'Pending';
GO


CREATE OR ALTER VIEW OpenDisputes
AS
SELECT
    d.DisputeID                         AS dispute_id,
    ru.FirstName + ' ' + ru.LastName    AS raised_by,
    d.Category                          AS category,
    d.[Status]                          AS status,
    d.SubmissionDate                    AS submission_date,
    hu.FirstName + ' ' + hu.LastName    AS handler_name,
    DATEDIFF(DAY, d.SubmissionDate, CAST(GETDATE() AS DATE)) AS days_open
FROM Dispute AS d
JOIN [User] AS ru ON ru.UserID = d.RaisedByUserID
LEFT JOIN [User] AS hu
       ON hu.UserID = CASE WHEN d.[Status] = 'Escalated'
                           THEN d.EscalatedToTeamLeadID
                           ELSE d.HandledByAgentID END
WHERE d.[Status] IN ('Open', 'Escalated');
GO


CREATE OR ALTER VIEW StaffWorkload
AS
SELECT
    st.UserID                          AS staff_id,
    u.FirstName + ' ' + u.LastName     AS staff_name,
    CASE
        WHEN tl.UserID IS NOT NULL THEN 'Team Lead'
        WHEN sa.UserID IS NOT NULL THEN 'Support Agent'
    END                                AS role,
    ISNULL(w.open_disputes, 0)         AS open_disputes,
    ISNULL(w.escalated_disputes, 0)    AS escalated_disputes,
    ISNULL(w.resolved_disputes, 0)     AS resolved_disputes
FROM Staff AS st
JOIN [User] AS u ON u.UserID = st.UserID
LEFT JOIN SupportAgent AS sa ON sa.UserID = st.UserID
LEFT JOIN TeamLead     AS tl ON tl.UserID = st.UserID
OUTER APPLY (
    SELECT
        SUM(CASE WHEN d.[Status] = 'Open'      THEN 1 ELSE 0 END) AS open_disputes,
        SUM(CASE WHEN d.[Status] = 'Escalated' THEN 1 ELSE 0 END) AS escalated_disputes,
        SUM(CASE WHEN d.[Status] = 'Resolved'  THEN 1 ELSE 0 END) AS resolved_disputes
    FROM Dispute AS d
    WHERE COALESCE(d.EscalatedToTeamLeadID, d.HandledByAgentID) = st.UserID
) AS w;
GO


CREATE OR ALTER VIEW TopRatedTutors
AS
SELECT TOP 10
    t.UserID                                    AS tutor_id,
    u.FirstName + ' ' + u.LastName              AS tutor_name,
    CAST(r.avg_exact AS DECIMAL(3,2))           AS avg_rating,
    r.reviews_count,
    (SELECT COUNT(*)
     FROM [Session] AS se
     WHERE se.[Status] = 'Completed'
       AND COALESCE(se.CoverTutorID, se.OwnerTutorID) = t.UserID
    )                                           AS completed_sessions
FROM Tutor AS t
JOIN [User] AS u ON u.UserID = t.UserID
CROSS APPLY (
    SELECT AVG(CAST(rv.Rating AS DECIMAL(9,6))) AS avg_exact,
           COUNT(*)                             AS reviews_count
    FROM Review AS rv
    JOIN [Session] AS se ON se.SessionID = rv.SessionID
    WHERE COALESCE(se.CoverTutorID, se.OwnerTutorID) = t.UserID
) AS r
WHERE r.reviews_count >= 3
ORDER BY r.avg_exact DESC, r.reviews_count DESC, t.UserID ASC;
GO





GO


CREATE OR ALTER PROCEDURE Student_Register
    @first_name          VARCHAR(30),
    @last_name           VARCHAR(30),
    @username            VARCHAR(30),
    @password            VARCHAR(30),
    @email               VARCHAR(100),
    @phone               VARCHAR(15),
    @address             VARCHAR(150),
    @date_of_birth       DATE,
    @preferred_language  VARCHAR(30),
    @grade_level         VARCHAR(30),
    @academic_interest   VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@first_name)), '') IS NULL
       OR NULLIF(LTRIM(RTRIM(@last_name)), '') IS NULL
       OR NULLIF(LTRIM(RTRIM(@username)), '') IS NULL
       OR NULLIF(@password, '') IS NULL
       OR NULLIF(LTRIM(RTRIM(@email)), '') IS NULL
        THROW 50001, 'First name, last name, username, password and email are required.', 1;

    IF @date_of_birth > CAST(GETDATE() AS DATE)
        THROW 50002, 'Date of birth cannot be in the future.', 1;

    IF EXISTS (SELECT 1 FROM [User] WHERE Username = @username)
        THROW 50003, 'Username is already taken.', 1;

    IF EXISTS (SELECT 1 FROM [User] WHERE Email = @email)
        THROW 50004, 'Email is already registered.', 1;

    BEGIN TRANSACTION;

        INSERT INTO [User] (FirstName, LastName, Email, Address, DateOfBirth,
                            Username, [Password], [Rank], AccountStatus,
                            RegistrationDate, PreferredLanguage)
        VALUES (@first_name, @last_name, @email, @address, @date_of_birth,
                @username, @password, 5, 'Active',
                CAST(GETDATE() AS DATE), @preferred_language);

        DECLARE @user_id INT = SCOPE_IDENTITY();

        IF NULLIF(LTRIM(RTRIM(@phone)), '') IS NOT NULL
            INSERT INTO UserPhone (UserID, PhoneNumber) VALUES (@user_id, @phone);

        INSERT INTO Student (UserID, GradeLevel, AcademicInterest)
        VALUES (@user_id, @grade_level, @academic_interest);

        INSERT INTO Wallet (StudentID) VALUES (@user_id);

    COMMIT TRANSACTION;
END;
GO


CREATE OR ALTER PROCEDURE Tutor_Register
    @first_name           VARCHAR(30),
    @last_name            VARCHAR(30),
    @username             VARCHAR(30),
    @password             VARCHAR(30),
    @email                VARCHAR(100),
    @phone                VARCHAR(15),
    @address              VARCHAR(150),
    @date_of_birth        DATE,
    @preferred_language   VARCHAR(30),
    @years_of_experience  INT,
    @hourly_rate          DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@first_name)), '') IS NULL
       OR NULLIF(LTRIM(RTRIM(@last_name)), '') IS NULL
       OR NULLIF(LTRIM(RTRIM(@username)), '') IS NULL
       OR NULLIF(@password, '') IS NULL
       OR NULLIF(LTRIM(RTRIM(@email)), '') IS NULL
        THROW 50001, 'First name, last name, username, password and email are required.', 1;

    IF @date_of_birth > CAST(GETDATE() AS DATE)
        THROW 50002, 'Date of birth cannot be in the future.', 1;

    IF @years_of_experience IS NULL OR @years_of_experience < 0
        THROW 50005, 'Years of experience must be 0 or more.', 1;

    IF @hourly_rate IS NULL OR @hourly_rate <= 0
        THROW 50006, 'Hourly rate must be greater than 0.', 1;

    IF EXISTS (SELECT 1 FROM [User] WHERE Username = @username)
        THROW 50003, 'Username is already taken.', 1;

    IF EXISTS (SELECT 1 FROM [User] WHERE Email = @email)
        THROW 50004, 'Email is already registered.', 1;

    BEGIN TRANSACTION;

        INSERT INTO [User] (FirstName, LastName, Email, Address, DateOfBirth,
                            Username, [Password], [Rank], AccountStatus,
                            RegistrationDate, PreferredLanguage)
        VALUES (@first_name, @last_name, @email, @address, @date_of_birth,
                @username, @password, 3, 'Active',
                CAST(GETDATE() AS DATE), @preferred_language);

        DECLARE @user_id INT = SCOPE_IDENTITY();

        IF NULLIF(LTRIM(RTRIM(@phone)), '') IS NOT NULL
            INSERT INTO UserPhone (UserID, PhoneNumber) VALUES (@user_id, @phone);

        INSERT INTO Tutor (UserID, YearsOfExperience, HourlyRate, VerificationStatus)
        VALUES (@user_id, @years_of_experience, @hourly_rate, 'Unverified');

    COMMIT TRANSACTION;
END;
GO


CREATE OR ALTER PROCEDURE Add_Phone_Number
    @user_id  INT,
    @phone    VARCHAR(15)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM [User] WHERE UserID = @user_id)
        THROW 50010, 'User does not exist.', 1;

    IF NULLIF(LTRIM(RTRIM(@phone)), '') IS NULL
        THROW 50011, 'Phone number is required.', 1;

    IF EXISTS (SELECT 1 FROM UserPhone WHERE UserID = @user_id AND PhoneNumber = @phone)
        THROW 50012, 'This phone number is already recorded for the user.', 1;

    INSERT INTO UserPhone (UserID, PhoneNumber) VALUES (@user_id, @phone);
END;
GO


CREATE OR ALTER FUNCTION StudentLoginValidation
(
    @username  VARCHAR(30),
    @password  VARCHAR(30)
)
RETURNS BIT
AS
BEGIN
    DECLARE @success BIT = 0;

    IF EXISTS (
        SELECT 1
        FROM [User] AS u
        JOIN Student AS s ON s.UserID = u.UserID
        WHERE u.Username = @username
          AND u.[Password] = @password COLLATE Latin1_General_CS_AS
          AND u.AccountStatus = 'Active'
    )
        SET @success = 1;

    RETURN @success;
END;
GO


CREATE OR ALTER FUNCTION TutorLoginValidation
(
    @username  VARCHAR(30),
    @password  VARCHAR(30)
)
RETURNS BIT
AS
BEGIN
    DECLARE @success BIT = 0;

    IF EXISTS (
        SELECT 1
        FROM [User] AS u
        JOIN Tutor AS t ON t.UserID = u.UserID
        WHERE u.Username = @username
          AND u.[Password] = @password COLLATE Latin1_General_CS_AS
          AND u.AccountStatus = 'Active'
    )
        SET @success = 1;

    RETURN @success;
END;
GO


CREATE OR ALTER FUNCTION StaffLoginValidation
(
    @username  VARCHAR(30),
    @password  VARCHAR(30)
)
RETURNS BIT
AS
BEGIN
    DECLARE @success BIT = 0;

    IF EXISTS (
        SELECT 1
        FROM [User] AS u
        JOIN Staff AS st ON st.UserID = u.UserID
        WHERE u.Username = @username
          AND u.[Password] = @password COLLATE Latin1_General_CS_AS
          AND u.AccountStatus = 'Active'
          AND (   EXISTS (SELECT 1 FROM SupportAgent AS sa WHERE sa.UserID = u.UserID)
               OR EXISTS (SELECT 1 FROM TeamLead     AS tl WHERE tl.UserID = u.UserID))
    )
        SET @success = 1;

    RETURN @success;
END;
GO


CREATE OR ALTER PROCEDURE Change_Password
    @user_id              INT,
    @old_password         VARCHAR(30),
    @new_password         VARCHAR(30),
    @new_password_repeat  VARCHAR(30),
    @success              BIT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @success = 0;

    IF NULLIF(@new_password, '') IS NULL
       OR @new_password_repeat IS NULL
       OR @new_password <> @new_password_repeat COLLATE Latin1_General_CS_AS
       OR @new_password = @old_password COLLATE Latin1_General_CS_AS
        RETURN;

    UPDATE [User]
    SET [Password] = @new_password
    WHERE UserID = @user_id
      AND [Password] = @old_password COLLATE Latin1_General_CS_AS;

    IF @@ROWCOUNT = 1
        SET @success = 1;
END;
GO





GO



/* Outstanding amount paid by a wallet for a session: payments − refunds. */
CREATE OR ALTER FUNCTION helper_OutstandingPayment
(
    @wallet_id   INT,
    @session_id  INT
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @outstanding DECIMAL(10,2);

    SELECT @outstanding =
           ISNULL(SUM(CASE WHEN TransactionType = 'Session Payment' THEN Amount
                           WHEN TransactionType = 'Refund' AND [Status] = 'Completed' THEN -Amount
                           ELSE 0 END), 0)
    FROM [Transaction]
    WHERE WalletID = @wallet_id
      AND SessionID = @session_id;

    RETURN @outstanding;
END;
GO

/* Removes a booking and adds a Completed Refund for its outstanding payment.
   No eligibility checks here – the caller does them. Payments are never touched. */
CREATE OR ALTER PROCEDURE helper_CancelBooking
    @student_id  INT,
    @session_id  INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @wallet_id INT = (SELECT WalletID FROM Wallet WHERE StudentID = @student_id);
    DECLARE @refund DECIMAL(10,2) = dbo.helper_OutstandingPayment(@wallet_id, @session_id);

    BEGIN TRANSACTION;

        DELETE FROM Attends
        WHERE StudentID = @student_id AND SessionID = @session_id;

        IF @refund > 0
            INSERT INTO [Transaction] (Amount, TransactionType, TransactionDate, [Status],
                                       WalletID, SessionID)
            VALUES (@refund, 'Refund', GETDATE(), 'Completed', @wallet_id, @session_id);

    COMMIT TRANSACTION;
END;
GO


CREATE OR ALTER PROCEDURE Top_Up_Wallet
    @student_id  INT,
    @amount      DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @wallet_id INT = (SELECT WalletID FROM Wallet WHERE StudentID = @student_id);

    IF @wallet_id IS NULL
        THROW 51001, 'Student or wallet does not exist.', 1;

    IF @amount IS NULL OR @amount <= 0 OR @amount > 1000.00
        THROW 51002, 'Top-up amount must be greater than 0 and at most 1000.00.', 1;

    INSERT INTO [Transaction] (Amount, TransactionType, TransactionDate, [Status],
                               WalletID, SessionID)
    VALUES (@amount, 'Top-Up', GETDATE(), 'Completed', @wallet_id, NULL);
END;
GO


CREATE OR ALTER FUNCTION Wallet_Available_Balance
(
    @student_id  INT
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @balance DECIMAL(10,2);

    SELECT @balance =
           ISNULL(SUM(CASE
                        WHEN tr.TransactionType IN ('Top-Up', 'Refund')
                             AND tr.[Status] = 'Completed'       THEN  tr.Amount
                        WHEN tr.TransactionType = 'Session Payment' THEN -tr.Amount
                        ELSE 0
                      END), 0)
    FROM Wallet AS w
    JOIN [Transaction] AS tr ON tr.WalletID = w.WalletID
    WHERE w.StudentID = @student_id;

    RETURN ISNULL(@balance, 0);
END;
GO


CREATE OR ALTER PROCEDURE Enroll_In_Course
    @student_id  INT,
    @course_id   INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Student WHERE UserID = @student_id)
        THROW 51010, 'Student does not exist.', 1;

    IF NOT EXISTS (SELECT 1 FROM Course WHERE CourseID = @course_id)
        THROW 51011, 'Course does not exist.', 1;

    DECLARE @status VARCHAR(20) =
        (SELECT [Status] FROM Enrolls WHERE StudentID = @student_id AND CourseID = @course_id);

    IF @status IN ('Active', 'Completed')
        THROW 51012, 'Student already has an Active or Completed enrollment in this course.', 1;

    IF @status = 'Withdrawn'
        UPDATE Enrolls
        SET [Status] = 'Active'
        WHERE StudentID = @student_id AND CourseID = @course_id;
    ELSE
        INSERT INTO Enrolls (StudentID, CourseID, EnrollmentDate, ProgressPercentage, [Status])
        VALUES (@student_id, @course_id, CAST(GETDATE() AS DATE), 0, 'Active');
END;
GO


CREATE OR ALTER PROCEDURE Withdraw_From_Course
    @student_id  INT,
    @course_id   INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM Enrolls
                   WHERE StudentID = @student_id AND CourseID = @course_id
                     AND [Status] = 'Active')
        THROW 51020, 'Only an Active enrollment can be withdrawn.', 1;

    BEGIN TRANSACTION;

        UPDATE Enrolls
        SET [Status] = 'Withdrawn'
        WHERE StudentID = @student_id AND CourseID = @course_id;

        DECLARE @session_id INT;
        DECLARE booking_cursor CURSOR LOCAL FAST_FORWARD FOR
            SELECT a.SessionID
            FROM Attends AS a
            JOIN [Session] AS se ON se.SessionID = a.SessionID
            WHERE a.StudentID = @student_id
              AND se.CourseID = @course_id
              AND se.[Status] = 'Scheduled'
              AND se.ScheduledStartTime > GETDATE();

        OPEN booking_cursor;
        FETCH NEXT FROM booking_cursor INTO @session_id;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            EXEC helper_CancelBooking @student_id, @session_id;
            FETCH NEXT FROM booking_cursor INTO @session_id;
        END;
        CLOSE booking_cursor;
        DEALLOCATE booking_cursor;

    COMMIT TRANSACTION;
END;
GO


CREATE OR ALTER PROCEDURE Book_Session
    @student_id  INT,
    @session_id  INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRANSACTION;

    IF NOT EXISTS (SELECT 1
                   FROM Student AS s
                   JOIN [User] AS u ON u.UserID = s.UserID
                   WHERE s.UserID = @student_id AND u.AccountStatus = 'Active')
        THROW 51030, 'Student account does not exist or is not Active.', 1;

    /* Lock the session row so two bookings cannot take the last seat. */
    DECLARE @start DATETIME, @duration INT, @capacity INT, @status VARCHAR(20),
            @course_id INT, @tutor_id INT;

    SELECT @start     = ScheduledStartTime,
           @duration  = Duration,
           @capacity  = MaxCapacity,
           @status    = [Status],
           @course_id = CourseID,
           @tutor_id  = COALESCE(CoverTutorID, OwnerTutorID)
    FROM [Session] WITH (UPDLOCK, HOLDLOCK)
    WHERE SessionID = @session_id;

    IF @status IS NULL
        THROW 51031, 'Session does not exist.', 1;

    IF @status <> 'Scheduled' OR @start <= GETDATE()
        THROW 51032, 'Session is not Scheduled or has already started.', 1;

    IF NOT EXISTS (SELECT 1 FROM Enrolls
                   WHERE StudentID = @student_id AND CourseID = @course_id
                     AND [Status] = 'Active')
        THROW 51033, 'Student has no Active enrollment in the session''s course.', 1;

    IF EXISTS (SELECT 1 FROM Attends WHERE StudentID = @student_id AND SessionID = @session_id)
        THROW 51034, 'Student already booked this session.', 1;

    IF (SELECT COUNT(*) FROM Attends WHERE SessionID = @session_id) >= @capacity
        THROW 51035, 'Session has no free seats.', 1;

    IF @tutor_id = @student_id
        THROW 51036, 'A student cannot book a session they deliver.', 1;

    DECLARE @end DATETIME = DATEADD(MINUTE, @duration, @start);

    IF EXISTS (SELECT 1
               FROM Attends AS a
               JOIN [Session] AS se ON se.SessionID = a.SessionID
               WHERE a.StudentID = @student_id
                 AND se.[Status] = 'Scheduled'
                 AND se.ScheduledStartTime < @end
                 AND DATEADD(MINUTE, se.Duration, se.ScheduledStartTime) > @start)
        THROW 51037, 'Student already booked another session that overlaps this one.', 1;

    DECLARE @rate DECIMAL(10,2) =
        (SELECT HourlyRate FROM Teaches
         WHERE TutorID = @tutor_id AND CourseID = @course_id);

    IF @rate IS NULL
        THROW 51038, 'No hourly rate is recorded for the session''s tutor and course.', 1;

    DECLARE @price DECIMAL(10,2) = ROUND(@rate * @duration / 60.0, 2);

    IF dbo.Wallet_Available_Balance(@student_id) < @price
        THROW 51039, 'Insufficient wallet balance: payment cannot be made.', 1;

    INSERT INTO Attends (StudentID, SessionID, AttendanceStatus, Feedback)
    VALUES (@student_id, @session_id, NULL, NULL);

    INSERT INTO [Transaction] (Amount, TransactionType, TransactionDate, [Status],
                               WalletID, SessionID)
    VALUES (@price, 'Session Payment', GETDATE(), 'Pending',
            (SELECT WalletID FROM Wallet WHERE StudentID = @student_id), @session_id);

    COMMIT TRANSACTION;
END;
GO


CREATE OR ALTER PROCEDURE Cancel_Booking
    @student_id  INT,
    @session_id  INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Attends WHERE StudentID = @student_id AND SessionID = @session_id)
        THROW 51040, 'Booking does not exist.', 1;

    IF NOT EXISTS (SELECT 1 FROM [Session]
                   WHERE SessionID = @session_id
                     AND [Status] = 'Scheduled'
                     AND ScheduledStartTime >= DATEADD(HOUR, 24, GETDATE()))
        THROW 51041, 'Only bookings of Scheduled sessions can be cancelled, at least 24 hours before the start.', 1;

    EXEC helper_CancelBooking @student_id, @session_id;
END;
GO


CREATE OR ALTER PROCEDURE Submit_Session_Feedback
    @student_id  INT,
    @session_id  INT,
    @feedback    VARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1
                   FROM Attends AS a
                   JOIN [Session] AS se ON se.SessionID = a.SessionID
                   WHERE a.StudentID = @student_id
                     AND a.SessionID = @session_id
                     AND a.AttendanceStatus = 'Attended'
                     AND se.[Status] = 'Completed')
        THROW 51050, 'Feedback is only allowed for a Completed session the student Attended.', 1;

    UPDATE Attends
    SET Feedback = @feedback
    WHERE StudentID = @student_id AND SessionID = @session_id;
END;
GO


CREATE OR ALTER PROCEDURE Submit_Review
    @student_id  INT,
    @session_id  INT,
    @rating      INT,
    @comments    VARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1
                   FROM Attends AS a
                   JOIN [Session] AS se ON se.SessionID = a.SessionID
                   WHERE a.StudentID = @student_id
                     AND a.SessionID = @session_id
                     AND a.AttendanceStatus = 'Attended'
                     AND se.[Status] = 'Completed')
        THROW 51060, 'A review is only allowed for a Completed session the student Attended.', 1;

    IF @rating IS NULL OR @rating NOT BETWEEN 1 AND 5
        THROW 51061, 'Rating must be an integer from 1 to 5.', 1;

    IF EXISTS (SELECT 1 FROM Review WHERE StudentID = @student_id AND SessionID = @session_id)
        THROW 51062, 'The student already reviewed this session.', 1;

    INSERT INTO Review (Rating, Comments, SubmissionDate, StudentID, SessionID)
    VALUES (@rating, @comments, CAST(GETDATE() AS DATE), @student_id, @session_id);
END;
GO


CREATE OR ALTER PROCEDURE Apply_As_Peer_Tutor
    @student_id   INT,
    @course_id    INT,
    @hourly_rate  DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM Enrolls
                   WHERE StudentID = @student_id AND CourseID = @course_id
                     AND [Status] = 'Completed')
        THROW 51070, 'The student''s enrollment in this course is not Completed.', 1;

    IF EXISTS (SELECT 1 FROM Teaches
               WHERE TutorID = @student_id AND CourseID = @course_id
                 AND ApprovalStatus IN ('Pending', 'Approved'))
        THROW 51071, 'A Pending or Approved teaching request already exists for this course.', 1;

    IF @hourly_rate IS NULL OR @hourly_rate <= 0 OR @hourly_rate > 500.00
        THROW 51072, 'Hourly rate must be greater than 0 and at most 500.00.', 1;

    BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM Tutor WHERE UserID = @student_id)
        BEGIN
            INSERT INTO Tutor (UserID, YearsOfExperience, HourlyRate, VerificationStatus)
            VALUES (@student_id, 0, @hourly_rate, 'Unverified');

            UPDATE [User] SET [Rank] = 4 WHERE UserID = @student_id;
        END;

        IF EXISTS (SELECT 1 FROM Teaches WHERE TutorID = @student_id AND CourseID = @course_id)
            UPDATE Teaches
            SET HourlyRate     = @hourly_rate,
                ApprovalStatus = 'Pending',
                AuthorizedDate = NULL
            WHERE TutorID = @student_id AND CourseID = @course_id;
        ELSE
            INSERT INTO Teaches (TutorID, CourseID, HourlyRate, ApprovalStatus,
                                 AuthorizedDate, AssessmentScore, AssessmentResult)
            VALUES (@student_id, @course_id, @hourly_rate, 'Pending', NULL, NULL, NULL);

    COMMIT TRANSACTION;
END;
GO


CREATE OR ALTER FUNCTION My_Upcoming_Sessions
(
    @student_id  INT
)
RETURNS TABLE
AS
RETURN
    SELECT
        se.SessionID                      AS session_id,
        c.CourseName                      AS course_name,
        u.FirstName + ' ' + u.LastName    AS tutor_name,
        se.ScheduledStartTime             AS scheduled_start_time,
        se.Duration                       AS duration,
        se.SessionType                    AS session_type,
        p.Amount                          AS price
    FROM Attends AS a
    JOIN [Session] AS se ON se.SessionID = a.SessionID
    JOIN Course    AS c  ON c.CourseID   = se.CourseID
    JOIN [User]    AS u  ON u.UserID     = COALESCE(se.CoverTutorID, se.OwnerTutorID)
    JOIN Wallet    AS w  ON w.StudentID  = a.StudentID
    OUTER APPLY (
        SELECT TOP 1 tr.Amount
        FROM [Transaction] AS tr
        WHERE tr.WalletID = w.WalletID
          AND tr.SessionID = se.SessionID
          AND tr.TransactionType = 'Session Payment'
        ORDER BY tr.TransactionID DESC
    ) AS p
    WHERE a.StudentID = @student_id
      AND se.[Status] = 'Scheduled'
      AND se.ScheduledStartTime > GETDATE();
GO


CREATE OR ALTER FUNCTION My_Wallet_Statement
(
    @student_id  INT
)
RETURNS TABLE
AS
RETURN
    SELECT
        tr.TransactionID     AS transaction_id,
        tr.TransactionDate   AS transaction_date,
        tr.TransactionType   AS transaction_type,
        tr.Amount            AS amount,
        tr.[Status]          AS status,
        tr.SessionID         AS session_id,
        CAST(SUM(CASE
                   WHEN tr.TransactionType IN ('Top-Up', 'Refund')
                        AND tr.[Status] = 'Completed'          THEN  tr.Amount
                   WHEN tr.TransactionType = 'Session Payment' THEN -tr.Amount
                   ELSE 0
                 END)
             OVER (ORDER BY tr.TransactionDate, tr.TransactionID
                   ROWS UNBOUNDED PRECEDING) AS DECIMAL(10,2)) AS running_balance
    FROM Wallet AS w
    JOIN [Transaction] AS tr ON tr.WalletID = w.WalletID
    WHERE w.StudentID = @student_id;
GO


CREATE OR ALTER FUNCTION My_Learning_Summary
(
    @student_id  INT
)
RETURNS TABLE
AS
RETURN
    SELECT
        e.CourseID                    AS course_id,
        c.CourseName                  AS course_name,
        e.[Status]                    AS enrollment_status,
        e.ProgressPercentage          AS progress_percentage,
        ISNULL(x.sessions_attended, 0)              AS sessions_attended,
        CAST(ISNULL(x.minutes, 0) / 60.0 AS DECIMAL(10,2)) AS hours_learned
    FROM Enrolls AS e
    JOIN Course AS c ON c.CourseID = e.CourseID
    OUTER APPLY (
        SELECT COUNT(*)         AS sessions_attended,
               SUM(se.Duration) AS minutes
        FROM Attends AS a
        JOIN [Session] AS se ON se.SessionID = a.SessionID
        WHERE a.StudentID = e.StudentID
          AND se.CourseID = e.CourseID
          AND se.[Status] = 'Completed'
          AND a.AttendanceStatus = 'Attended'
    ) AS x
    WHERE e.StudentID = @student_id;
GO





GO



/* Day name independent of the server's language / DATEFIRST settings.
   Day 0 (1900-01-01) was a Monday. */
CREATE OR ALTER FUNCTION helper_DayName (@d DATETIME)
RETURNS VARCHAR(10)
AS
BEGIN
    RETURN CHOOSE(DATEDIFF(DAY, 0, @d) % 7 + 1,
                  'Monday', 'Tuesday', 'Wednesday', 'Thursday',
                  'Friday', 'Saturday', 'Sunday');
END;
GO

/* SlotNo of the tutor's availability slot that fully contains the period
   [start, start + duration], or NULL if none does. */
CREATE OR ALTER FUNCTION helper_ContainingSlot
(
    @tutor_id  INT,
    @start     DATETIME,
    @duration  INT
)
RETURNS INT
AS
BEGIN
    DECLARE @end DATETIME = DATEADD(MINUTE, @duration, @start);
    DECLARE @slot_no INT;

    SELECT TOP 1 @slot_no = SlotNo
    FROM AvailabilitySlot
    WHERE TutorID   = @tutor_id
      AND DayOfWeek = dbo.helper_DayName(@start)
      AND CAST(@start AS DATE) = CAST(@end AS DATE)      -- does not run past midnight
      AND StartTime <= CAST(@start AS TIME)
      AND EndTime   >= CAST(@end   AS TIME)
    ORDER BY SlotNo;

    RETURN @slot_no;
END;
GO

/* 1 if the tutor can take over the session (Cancel_Session, Review_Time_Off):
   Active account, approved for the course, a slot that contains the session,
   no other overlapping Scheduled session they deliver, no Approved time-off
   covering the session's day, and not already its delivering tutor. */
CREATE OR ALTER FUNCTION helper_IsEligibleSubstitute
(
    @tutor_id    INT,
    @session_id  INT
)
RETURNS BIT
AS
BEGIN
    DECLARE @start DATETIME, @duration INT, @course_id INT, @delivering INT;

    SELECT @start      = ScheduledStartTime,
           @duration   = Duration,
           @course_id  = CourseID,
           @delivering = COALESCE(CoverTutorID, OwnerTutorID)
    FROM [Session]
    WHERE SessionID = @session_id;

    DECLARE @end DATETIME = DATEADD(MINUTE, @duration, @start);

    IF @start IS NULL OR @tutor_id IS NULL OR @tutor_id = @delivering
        RETURN 0;

    IF NOT EXISTS (SELECT 1 FROM Tutor AS t JOIN [User] AS u ON u.UserID = t.UserID
                   WHERE t.UserID = @tutor_id AND u.AccountStatus = 'Active')
        RETURN 0;

    IF NOT EXISTS (SELECT 1 FROM Teaches
                   WHERE TutorID = @tutor_id AND CourseID = @course_id
                     AND ApprovalStatus = 'Approved')
        RETURN 0;

    IF dbo.helper_ContainingSlot(@tutor_id, @start, @duration) IS NULL
        RETURN 0;

    IF EXISTS (SELECT 1 FROM [Session] AS se
               WHERE se.SessionID <> @session_id
                 AND se.[Status] = 'Scheduled'
                 AND COALESCE(se.CoverTutorID, se.OwnerTutorID) = @tutor_id
                 AND se.ScheduledStartTime < @end
                 AND DATEADD(MINUTE, se.Duration, se.ScheduledStartTime) > @start)
        RETURN 0;

    IF EXISTS (SELECT 1 FROM TimeOffRequest
               WHERE TutorID = @tutor_id
                 AND ApprovalStatus = 'Approved'
                 AND CAST(@start AS DATE) BETWEEN StartDate AND EndDate)
        RETURN 0;

    RETURN 1;
END;
GO

/* Cancels a session and gives every booked student a Completed Refund of
   their outstanding payment. Bookings are kept as history. No checks. */
CREATE OR ALTER PROCEDURE helper_CancelSessionWithRefunds
    @session_id  INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRANSACTION;

        UPDATE [Session] SET [Status] = 'Cancelled' WHERE SessionID = @session_id;

        INSERT INTO [Transaction] (Amount, TransactionType, TransactionDate, [Status],
                                   WalletID, SessionID)
        SELECT x.outstanding, 'Refund', GETDATE(), 'Completed', x.WalletID, @session_id
        FROM (
            SELECT w.WalletID,
                   dbo.helper_OutstandingPayment(w.WalletID, @session_id) AS outstanding
            FROM Attends AS a
            JOIN Wallet  AS w ON w.StudentID = a.StudentID
            WHERE a.SessionID = @session_id
        ) AS x
        WHERE x.outstanding > 0;

    COMMIT TRANSACTION;
END;
GO


CREATE OR ALTER PROCEDURE Add_Availability_Slot
    @tutor_id     INT,
    @day_of_week  VARCHAR(10),
    @start_time   TIME,
    @end_time     TIME
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM Tutor WHERE UserID = @tutor_id)
        THROW 52001, 'Tutor does not exist.', 1;

    IF @day_of_week NOT IN ('Monday', 'Tuesday', 'Wednesday', 'Thursday',
                            'Friday', 'Saturday', 'Sunday') OR @day_of_week IS NULL
        THROW 52002, 'Day of week must be Monday to Sunday.', 1;

    IF @start_time IS NULL OR @end_time IS NULL OR @start_time >= @end_time
        THROW 52003, 'Start time must be before end time.', 1;

    BEGIN TRANSACTION;

        IF EXISTS (SELECT 1 FROM AvailabilitySlot WITH (UPDLOCK, HOLDLOCK)
                   WHERE TutorID = @tutor_id
                     AND DayOfWeek = @day_of_week
                     AND StartTime < @end_time
                     AND EndTime   > @start_time)
            THROW 52004, 'The slot overlaps another slot on the same day.', 1;

        INSERT INTO AvailabilitySlot (TutorID, SlotNo, DayOfWeek, StartTime, EndTime)
        SELECT @tutor_id, ISNULL(MAX(SlotNo), 0) + 1, @day_of_week, @start_time, @end_time
        FROM AvailabilitySlot
        WHERE TutorID = @tutor_id;

    COMMIT TRANSACTION;
END;
GO


CREATE OR ALTER PROCEDURE Remove_Availability_Slot
    @tutor_id  INT,
    @slot_no   INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @day VARCHAR(10), @slot_start TIME, @slot_end TIME;

    SELECT @day = DayOfWeek, @slot_start = StartTime, @slot_end = EndTime
    FROM AvailabilitySlot
    WHERE TutorID = @tutor_id AND SlotNo = @slot_no;

    IF @day IS NULL
        THROW 52010, 'Availability slot does not exist.', 1;

    IF EXISTS (SELECT 1 FROM [Session] AS se
               WHERE COALESCE(se.CoverTutorID, se.OwnerTutorID) = @tutor_id
                 AND se.[Status] = 'Scheduled'
                 AND se.ScheduledStartTime > GETDATE()
                 AND dbo.helper_DayName(se.ScheduledStartTime) = @day
                 AND CAST(se.ScheduledStartTime AS DATE)
                     = CAST(DATEADD(MINUTE, se.Duration, se.ScheduledStartTime) AS DATE)
                 AND CAST(se.ScheduledStartTime AS TIME) >= @slot_start
                 AND CAST(DATEADD(MINUTE, se.Duration, se.ScheduledStartTime) AS TIME) <= @slot_end)
        THROW 52011, 'A Scheduled session you deliver that has not started falls in this slot.', 1;

    DELETE FROM AvailabilitySlot WHERE TutorID = @tutor_id AND SlotNo = @slot_no;
END;
GO


CREATE OR ALTER PROCEDURE Submit_Assessment
    @tutor_id   INT,
    @course_id  INT,
    @score      INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Tutor WHERE UserID = @tutor_id)
        THROW 52020, 'Tutor does not exist.', 1;

    IF NOT EXISTS (SELECT 1 FROM Course WHERE CourseID = @course_id)
        THROW 52021, 'Course does not exist.', 1;

    IF @score IS NULL OR @score NOT BETWEEN 0 AND 100
        THROW 52022, 'Score must be from 0 to 100.', 1;

    DECLARE @result VARCHAR(10) = CASE WHEN @score >= 60 THEN 'Pass' ELSE 'Fail' END;

    IF EXISTS (SELECT 1 FROM Teaches
               WHERE TutorID = @tutor_id AND CourseID = @course_id
                 AND AssessmentResult = 'Pass')
        THROW 52023, 'The tutor already passed the assessment for this course.', 1;

    IF EXISTS (SELECT 1 FROM Teaches WHERE TutorID = @tutor_id AND CourseID = @course_id)
        UPDATE Teaches
        SET AssessmentScore = @score, AssessmentResult = @result
        WHERE TutorID = @tutor_id AND CourseID = @course_id;
    ELSE
        INSERT INTO Teaches (TutorID, CourseID, HourlyRate, ApprovalStatus,
                             AuthorizedDate, AssessmentScore, AssessmentResult)
        VALUES (@tutor_id, @course_id, NULL, NULL, NULL, @score, @result);
END;
GO


CREATE OR ALTER PROCEDURE Request_To_Teach
    @tutor_id     INT,
    @course_id    INT,
    @hourly_rate  DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;

    IF @hourly_rate IS NULL OR @hourly_rate <= 0 OR @hourly_rate > 500.00
        THROW 52030, 'Hourly rate must be greater than 0 and at most 500.00.', 1;

    IF NOT EXISTS (SELECT 1 FROM Teaches
                   WHERE TutorID = @tutor_id AND CourseID = @course_id
                     AND AssessmentResult = 'Pass')
        THROW 52031, 'The tutor has not passed the assessment for this course.', 1;

    IF EXISTS (SELECT 1 FROM Teaches
               WHERE TutorID = @tutor_id AND CourseID = @course_id
                 AND ApprovalStatus IN ('Pending', 'Approved'))
        THROW 52032, 'A Pending or Approved request already exists for this course.', 1;

    /* The row exists (passed assessment); a new or Rejected request becomes Pending. */
    UPDATE Teaches
    SET HourlyRate     = @hourly_rate,
        ApprovalStatus = 'Pending',
        AuthorizedDate = NULL
    WHERE TutorID = @tutor_id AND CourseID = @course_id;
END;
GO


CREATE OR ALTER PROCEDURE Update_Course_Rate
    @tutor_id   INT,
    @course_id  INT,
    @new_rate   DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Teaches
                   WHERE TutorID = @tutor_id AND CourseID = @course_id
                     AND ApprovalStatus = 'Approved')
        THROW 52040, 'The tutor is not approved to teach this course.', 1;

    IF @new_rate IS NULL OR @new_rate <= 0 OR @new_rate > 500.00
        THROW 52041, 'Hourly rate must be greater than 0 and at most 500.00.', 1;

    UPDATE Teaches
    SET HourlyRate = @new_rate
    WHERE TutorID = @tutor_id AND CourseID = @course_id;
END;
GO


CREATE OR ALTER PROCEDURE Create_Session
    @tutor_id              INT,
    @course_id             INT,
    @scheduled_start_time  DATETIME,
    @duration              INT,
    @session_type          VARCHAR(20),
    @max_capacity          INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM Tutor AS t JOIN [User] AS u ON u.UserID = t.UserID
                   WHERE t.UserID = @tutor_id AND u.AccountStatus = 'Active')
        THROW 52050, 'Tutor account does not exist or is not Active.', 1;

    IF NOT EXISTS (SELECT 1 FROM Teaches
                   WHERE TutorID = @tutor_id AND CourseID = @course_id
                     AND ApprovalStatus = 'Approved')
        THROW 52051, 'The tutor is not approved to teach this course.', 1;

    IF @scheduled_start_time IS NULL OR @scheduled_start_time <= GETDATE()
        THROW 52052, 'The start time must be in the future.', 1;

    IF @duration IS NULL OR @duration NOT BETWEEN 30 AND 180
        THROW 52053, 'Duration must be between 30 and 180 minutes.', 1;

    IF NOT (   (@session_type = 'One-on-One' AND @max_capacity = 1)
            OR (@session_type = 'Group'      AND @max_capacity BETWEEN 2 AND 20))
        THROW 52054, 'One-on-One sessions need capacity 1; Group sessions need capacity 2 to 20.', 1;

    DECLARE @slot_no INT = dbo.helper_ContainingSlot(@tutor_id, @scheduled_start_time, @duration);

    IF @slot_no IS NULL
        THROW 52055, 'The session does not fit inside any of your availability slots.', 1;

    DECLARE @end DATETIME = DATEADD(MINUTE, @duration, @scheduled_start_time);

    BEGIN TRANSACTION;

        IF EXISTS (SELECT 1 FROM [Session] AS se WITH (UPDLOCK, HOLDLOCK)
                   WHERE se.[Status] = 'Scheduled'
                     AND COALESCE(se.CoverTutorID, se.OwnerTutorID) = @tutor_id
                     AND se.ScheduledStartTime < @end
                     AND DATEADD(MINUTE, se.Duration, se.ScheduledStartTime) > @scheduled_start_time)
            THROW 52056, 'The session overlaps another Scheduled session you deliver.', 1;

        IF EXISTS (SELECT 1 FROM TimeOffRequest
                   WHERE TutorID = @tutor_id
                     AND ApprovalStatus IN ('Pending', 'Approved')
                     AND CAST(@scheduled_start_time AS DATE) BETWEEN StartDate AND EndDate)
            THROW 52057, 'The session falls on a day covered by your Pending or Approved time off.', 1;

        INSERT INTO [Session] (ScheduledStartTime, Duration, SessionType, MaxCapacity, [Status],
                               CourseID, OwnerTutorID, CoverTutorID, SlotTutorID, SlotNo)
        VALUES (@scheduled_start_time, @duration, @session_type, @max_capacity, 'Scheduled',
                @course_id, @tutor_id, NULL, @tutor_id, @slot_no);

    COMMIT TRANSACTION;
END;
GO


CREATE OR ALTER PROCEDURE Mark_Attendance
    @session_id         INT,
    @tutor_id           INT,
    @student_id         INT,
    @attendance_status  VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    IF @attendance_status IS NULL OR @attendance_status NOT IN ('Attended', 'Absent', 'Excused')
        THROW 52060, 'Attendance status must be Attended, Absent or Excused.', 1;

    IF NOT EXISTS (SELECT 1 FROM [Session]
                   WHERE SessionID = @session_id
                     AND COALESCE(CoverTutorID, OwnerTutorID) = @tutor_id)
        THROW 52061, 'Session does not exist or you are not its delivering tutor.', 1;

    IF NOT EXISTS (SELECT 1 FROM [Session]
                   WHERE SessionID = @session_id
                     AND [Status] = 'Scheduled'
                     AND ScheduledStartTime <= GETDATE())
        THROW 52062, 'Attendance can only be marked after the session started and while it is Scheduled.', 1;

    IF NOT EXISTS (SELECT 1 FROM Attends WHERE SessionID = @session_id AND StudentID = @student_id)
        THROW 52063, 'The student is not booked in this session.', 1;

    UPDATE Attends
    SET AttendanceStatus = @attendance_status
    WHERE SessionID = @session_id AND StudentID = @student_id;
END;
GO


CREATE OR ALTER PROCEDURE Complete_Session
    @session_id  INT,
    @tutor_id    INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRANSACTION;

    DECLARE @status VARCHAR(20), @end DATETIME, @delivering INT;

    SELECT @status     = [Status],
           @end        = DATEADD(MINUTE, Duration, ScheduledStartTime),
           @delivering = COALESCE(CoverTutorID, OwnerTutorID)
    FROM [Session] WITH (UPDLOCK, HOLDLOCK)
    WHERE SessionID = @session_id;

    IF @status IS NULL
        THROW 52070, 'Session does not exist.', 1;

    IF @status <> 'Scheduled'
        THROW 52071, 'Only a Scheduled session can be completed.', 1;

    IF @end > GETDATE()
        THROW 52072, 'The session has not ended yet.', 1;

    IF @delivering <> @tutor_id
        THROW 52073, 'You are not the delivering tutor of this session.', 1;

    IF NOT EXISTS (SELECT 1 FROM Attends WHERE SessionID = @session_id)
        THROW 52074, 'The session has no bookings: nothing to process.', 1;

    IF EXISTS (SELECT 1 FROM Attends WHERE SessionID = @session_id AND AttendanceStatus IS NULL)
        THROW 52075, 'Every booking needs an attendance status before completing the session.', 1;

    UPDATE [Session] SET [Status] = 'Completed' WHERE SessionID = @session_id;

    UPDATE tr
    SET tr.[Status] = 'Completed'
    FROM [Transaction] AS tr
    WHERE tr.TransactionID IN (
        SELECT MAX(p.TransactionID)
        FROM Attends AS a
        JOIN Wallet AS w ON w.StudentID = a.StudentID
        JOIN [Transaction] AS p ON p.WalletID = w.WalletID
                               AND p.SessionID = a.SessionID
                               AND p.TransactionType = 'Session Payment'
        WHERE a.SessionID = @session_id
          AND a.AttendanceStatus IN ('Attended', 'Absent')
        GROUP BY w.WalletID
    )
      AND tr.[Status] = 'Pending';

    INSERT INTO [Transaction] (Amount, TransactionType, TransactionDate, [Status],
                               WalletID, SessionID)
    SELECT x.outstanding, 'Refund', GETDATE(), 'Completed', x.WalletID, @session_id
    FROM (
        SELECT w.WalletID,
               dbo.helper_OutstandingPayment(w.WalletID, @session_id) AS outstanding
        FROM Attends AS a
        JOIN Wallet AS w ON w.StudentID = a.StudentID
        WHERE a.SessionID = @session_id
          AND a.AttendanceStatus = 'Excused'
    ) AS x
    WHERE x.outstanding > 0;

    COMMIT TRANSACTION;
END;
GO


CREATE OR ALTER PROCEDURE Cancel_Session
    @session_id           INT,
    @tutor_id             INT,
    @substitute_tutor_id  INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRANSACTION;

    DECLARE @status VARCHAR(20), @start DATETIME, @owner INT, @delivering INT;

    SELECT @status     = [Status],
           @start      = ScheduledStartTime,
           @owner      = OwnerTutorID,
           @delivering = COALESCE(CoverTutorID, OwnerTutorID)
    FROM [Session] WITH (UPDLOCK, HOLDLOCK)
    WHERE SessionID = @session_id;

    IF @status IS NULL
        THROW 52080, 'Session does not exist.', 1;

    IF @status <> 'Scheduled' OR @start <= GETDATE()
        THROW 52081, 'Session is not Scheduled or has already started.', 1;

    IF @delivering <> @tutor_id
        THROW 52082, 'You are not the delivering tutor of this session.', 1;

    IF @substitute_tutor_id IS NOT NULL
    BEGIN
        IF dbo.helper_IsEligibleSubstitute(@substitute_tutor_id, @session_id) = 0
            THROW 52083, 'The substitute tutor is not eligible for this session.', 1;

        UPDATE [Session]
        SET CoverTutorID = CASE WHEN @substitute_tutor_id = @owner
                                THEN NULL ELSE @substitute_tutor_id END
        WHERE SessionID = @session_id;
    END
    ELSE
        EXEC helper_CancelSessionWithRefunds @session_id;

    COMMIT TRANSACTION;
END;
GO


CREATE OR ALTER PROCEDURE Update_Enrollment_Progress
    @tutor_id             INT,
    @student_id           INT,
    @course_id            INT,
    @progress_percentage  DECIMAL(5,2)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1
                   FROM [Session] AS se
                   JOIN Attends AS a ON a.SessionID = se.SessionID
                   WHERE se.CourseID = @course_id
                     AND se.[Status] = 'Completed'
                     AND COALESCE(se.CoverTutorID, se.OwnerTutorID) = @tutor_id
                     AND a.StudentID = @student_id
                     AND a.AttendanceStatus = 'Attended')
        THROW 52090, 'You did not deliver a Completed session of this course that the student Attended.', 1;

    DECLARE @current DECIMAL(5,2), @status VARCHAR(20);

    SELECT @current = ProgressPercentage, @status = [Status]
    FROM Enrolls
    WHERE StudentID = @student_id AND CourseID = @course_id;

    IF @status IS NULL OR @status <> 'Active'
        THROW 52091, 'The student has no Active enrollment in this course.', 1;

    IF @progress_percentage IS NULL OR @progress_percentage NOT BETWEEN 0 AND 100
        THROW 52092, 'Progress must be from 0 to 100.', 1;

    IF @progress_percentage <= @current
        THROW 52093, 'Progress can only increase.', 1;

    UPDATE Enrolls
    SET ProgressPercentage = @progress_percentage,
        [Status] = CASE WHEN @progress_percentage = 100 THEN 'Completed' ELSE [Status] END
    WHERE StudentID = @student_id AND CourseID = @course_id;
END;
GO


CREATE OR ALTER PROCEDURE Submit_Time_Off_Request
    @tutor_id    INT,
    @start_date  DATE,
    @end_date    DATE,
    @reason      VARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Tutor WHERE UserID = @tutor_id)
        THROW 52100, 'Tutor does not exist.', 1;

    IF @start_date IS NULL OR @start_date < CAST(GETDATE() AS DATE)
        THROW 52101, 'Start date must be today or later.', 1;

    IF @end_date IS NULL OR @end_date < @start_date
        THROW 52102, 'End date must be on or after the start date.', 1;

    IF EXISTS (SELECT 1 FROM TimeOffRequest
               WHERE TutorID = @tutor_id
                 AND ApprovalStatus IN ('Pending', 'Approved')
                 AND StartDate <= @end_date
                 AND EndDate   >= @start_date)
        THROW 52103, 'The period overlaps another Pending or Approved time-off request.', 1;

    DECLARE @status VARCHAR(20) =
        CASE WHEN EXISTS (SELECT 1 FROM [Session]
                          WHERE [Status] = 'Scheduled'
                            AND COALESCE(CoverTutorID, OwnerTutorID) = @tutor_id
                            AND CAST(ScheduledStartTime AS DATE) BETWEEN @start_date AND @end_date)
             THEN 'Pending'
             ELSE 'Approved' END;

    INSERT INTO TimeOffRequest (StartDate, EndDate, Reason, ApprovalStatus,
                                TutorID, ApprovedByTeamLeadID)
    VALUES (@start_date, @end_date, @reason, @status, @tutor_id, NULL);
END;
GO


CREATE OR ALTER FUNCTION My_Schedule
(
    @tutor_id   INT,
    @from_date  DATE,
    @to_date    DATE
)
RETURNS TABLE
AS
RETURN
    SELECT
        se.SessionID           AS session_id,
        c.CourseName           AS course_name,
        se.ScheduledStartTime  AS scheduled_start_time,
        se.Duration            AS duration,
        se.SessionType         AS session_type,
        se.[Status]            AS status,
        (SELECT COUNT(*) FROM Attends AS a WHERE a.SessionID = se.SessionID) AS booked_count,
        CAST(CASE WHEN se.CoverTutorID = @tutor_id THEN 1 ELSE 0 END AS BIT) AS is_covering
    FROM [Session] AS se
    JOIN Course AS c ON c.CourseID = se.CourseID
    WHERE COALESCE(se.CoverTutorID, se.OwnerTutorID) = @tutor_id
      AND CAST(se.ScheduledStartTime AS DATE) BETWEEN @from_date AND @to_date;
GO


CREATE OR ALTER FUNCTION My_Earnings
(
    @tutor_id   INT,
    @from_date  DATE,
    @to_date    DATE
)
RETURNS TABLE
AS
RETURN
    SELECT
        COUNT(*)                                            AS completed_sessions,
        CAST(ISNULL(SUM(p.paid), 0)          AS DECIMAL(10,2)) AS gross_amount,
        CAST(ISNULL(SUM(p.paid), 0) * 0.15   AS DECIMAL(10,2)) AS platform_commission,
        CAST(ISNULL(SUM(p.paid), 0)
             - CAST(ISNULL(SUM(p.paid), 0) * 0.15 AS DECIMAL(10,2))
                                             AS DECIMAL(10,2)) AS net_earnings
    FROM [Session] AS se
    CROSS APPLY (
        SELECT ISNULL(SUM(tr.Amount), 0) AS paid
        FROM [Transaction] AS tr
        WHERE tr.SessionID = se.SessionID
          AND tr.TransactionType = 'Session Payment'
          AND tr.[Status] = 'Completed'
    ) AS p
    WHERE se.[Status] = 'Completed'
      AND COALESCE(se.CoverTutorID, se.OwnerTutorID) = @tutor_id
      AND CAST(se.ScheduledStartTime AS DATE) BETWEEN @from_date AND @to_date;
GO


CREATE OR ALTER FUNCTION My_Rating_Summary
(
    @tutor_id  INT
)
RETURNS TABLE
AS
RETURN
    SELECT
        CAST(AVG(CAST(rv.Rating AS DECIMAL(5,2))) AS DECIMAL(3,2)) AS avg_rating,
        COUNT(*)                                                   AS reviews_count,
        ISNULL(SUM(CASE WHEN rv.Rating = 5 THEN 1 ELSE 0 END), 0)  AS five_star,
        ISNULL(SUM(CASE WHEN rv.Rating = 4 THEN 1 ELSE 0 END), 0)  AS four_star,
        ISNULL(SUM(CASE WHEN rv.Rating = 3 THEN 1 ELSE 0 END), 0)  AS three_star,
        ISNULL(SUM(CASE WHEN rv.Rating = 2 THEN 1 ELSE 0 END), 0)  AS two_star,
        ISNULL(SUM(CASE WHEN rv.Rating = 1 THEN 1 ELSE 0 END), 0)  AS one_star
    FROM Review AS rv                 -- aggregate without GROUP BY: always one row
    JOIN [Session] AS se ON se.SessionID = rv.SessionID
    WHERE COALESCE(se.CoverTutorID, se.OwnerTutorID) = @tutor_id;
GO




GO



/* 1 if @user_id is an Active staff member in the given role
   ('Support Agent', 'Team Lead' or 'Any'). */
CREATE OR ALTER FUNCTION helper_IsActiveStaff
(
    @user_id  INT,
    @role     VARCHAR(20)
)
RETURNS BIT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM [User] AS u
        WHERE u.UserID = @user_id
          AND u.AccountStatus = 'Active'
          AND (   (@role IN ('Support Agent', 'Any')
                   AND EXISTS (SELECT 1 FROM SupportAgent WHERE UserID = u.UserID))
               OR (@role IN ('Team Lead', 'Any')
                   AND EXISTS (SELECT 1 FROM TeamLead WHERE UserID = u.UserID)))
    )
        RETURN 1;
    RETURN 0;
END;
GO

/* Active Team Lead with the fewest Escalated disputes; ties: smallest ID.
   NULL if there is none. Raise_Dispute uses it too. */
CREATE OR ALTER FUNCTION helper_LeastBusyTeamLead ()
RETURNS INT
AS
BEGIN
    DECLARE @id INT;

    SELECT TOP 1 @id = tl.UserID
    FROM TeamLead AS tl
    JOIN [User] AS u ON u.UserID = tl.UserID
    WHERE u.AccountStatus = 'Active'
    ORDER BY (SELECT COUNT(*) FROM Dispute AS d
              WHERE d.EscalatedToTeamLeadID = tl.UserID
                AND d.[Status] = 'Escalated'),
             tl.UserID;

    RETURN @id;
END;
GO


CREATE OR ALTER PROCEDURE Verify_Document
    @document_id       INT,
    @support_agent_id  INT,
    @decision          VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF dbo.helper_IsActiveStaff(@support_agent_id, 'Support Agent') = 0
        THROW 53001, 'Only an Active Support Agent can verify documents.', 1;

    IF @decision IS NULL OR @decision NOT IN ('Verified', 'Rejected')
        THROW 53002, 'Decision must be Verified or Rejected.', 1;

    DECLARE @type VARCHAR(30), @uploader INT;

    SELECT @type = DocumentType, @uploader = UploadedByUserID
    FROM Document
    WHERE DocumentID = @document_id AND VerificationStatus = 'Pending';

    IF @type IS NULL
        THROW 53003, 'Document does not exist or is not Pending.', 1;

    BEGIN TRANSACTION;

        UPDATE Document
        SET VerificationStatus = @decision,
            VerifiedByAgentID  = @support_agent_id
        WHERE DocumentID = @document_id;

        IF @decision = 'Verified' AND @type = 'Tutor Certification'
            UPDATE Tutor
            SET VerificationStatus = 'Verified'
            WHERE UserID = @uploader;

    COMMIT TRANSACTION;
END;
GO


CREATE OR ALTER PROCEDURE Review_Teaching_Request
    @tutor_id          INT,
    @course_id         INT,
    @support_agent_id  INT,
    @decision          VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    IF dbo.helper_IsActiveStaff(@support_agent_id, 'Support Agent') = 0
        THROW 53010, 'Only an Active Support Agent can review teaching requests.', 1;

    IF @decision IS NULL OR @decision NOT IN ('Approved', 'Rejected')
        THROW 53011, 'Decision must be Approved or Rejected.', 1;

    IF NOT EXISTS (SELECT 1 FROM Teaches
                   WHERE TutorID = @tutor_id AND CourseID = @course_id
                     AND ApprovalStatus = 'Pending')
        THROW 53012, 'No Pending teaching request exists for this tutor and course.', 1;

    IF @decision = 'Approved'
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM Teaches
                       WHERE TutorID = @tutor_id AND CourseID = @course_id
                         AND AssessmentResult = 'Pass')
            THROW 53013, 'Cannot approve: the tutor has not passed the assessment for this course.', 1;

        IF NOT EXISTS (SELECT 1 FROM Tutor
                       WHERE UserID = @tutor_id AND VerificationStatus = 'Verified')
           AND NOT EXISTS (SELECT 1 FROM Enrolls
                           WHERE StudentID = @tutor_id AND CourseID = @course_id
                             AND [Status] = 'Completed')
            THROW 53014, 'Cannot approve: the tutor is not Verified and has no Completed enrollment in the course.', 1;

        UPDATE Teaches
        SET ApprovalStatus = 'Approved',
            AuthorizedDate = CAST(GETDATE() AS DATE)
        WHERE TutorID = @tutor_id AND CourseID = @course_id;
    END
    ELSE
        UPDATE Teaches
        SET ApprovalStatus = 'Rejected',
            AuthorizedDate = NULL
        WHERE TutorID = @tutor_id AND CourseID = @course_id;
END;
GO


CREATE OR ALTER PROCEDURE Escalate_Dispute
    @dispute_id        INT,
    @support_agent_id  INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF dbo.helper_IsActiveStaff(@support_agent_id, 'Support Agent') = 0
        THROW 53020, 'Only an Active Support Agent can escalate disputes.', 1;

    BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM Dispute WITH (UPDLOCK, HOLDLOCK)
                       WHERE DisputeID = @dispute_id
                         AND [Status] = 'Open'
                         AND HandledByAgentID = @support_agent_id)
            THROW 53021, 'Dispute does not exist, is not Open, or is not assigned to you.', 1;

        DECLARE @team_lead_id INT = dbo.helper_LeastBusyTeamLead();

        IF @team_lead_id IS NULL
            THROW 53022, 'There is no Active Team Lead to escalate to.', 1;

        UPDATE Dispute
        SET [Status] = 'Escalated',
            EscalatedToTeamLeadID = @team_lead_id
        WHERE DisputeID = @dispute_id;

    COMMIT TRANSACTION;
END;
GO


CREATE OR ALTER PROCEDURE Create_Staff
    @first_name          VARCHAR(30),
    @last_name           VARCHAR(30),
    @username            VARCHAR(30),
    @password            VARCHAR(30),
    @email               VARCHAR(100),
    @phone               VARCHAR(15),
    @address             VARCHAR(150),
    @date_of_birth       DATE,
    @preferred_language  VARCHAR(30),
    @role                VARCHAR(20),
    @team_lead_id        INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF dbo.helper_IsActiveStaff(@team_lead_id, 'Team Lead') = 0
        THROW 53030, 'Only an Active Team Lead can create staff accounts.', 1;

    IF @role IS NULL OR @role NOT IN ('Support Agent', 'Team Lead')
        THROW 53031, 'Role must be Support Agent or Team Lead.', 1;

    IF NULLIF(LTRIM(RTRIM(@first_name)), '') IS NULL
       OR NULLIF(LTRIM(RTRIM(@last_name)), '') IS NULL
       OR NULLIF(LTRIM(RTRIM(@username)), '') IS NULL
       OR NULLIF(@password, '') IS NULL
       OR NULLIF(LTRIM(RTRIM(@email)), '') IS NULL
        THROW 53032, 'First name, last name, username, password and email are required.', 1;

    IF @date_of_birth > CAST(GETDATE() AS DATE)
        THROW 53033, 'Date of birth cannot be in the future.', 1;

    IF EXISTS (SELECT 1 FROM [User] WHERE Username = @username)
        THROW 53034, 'Username is already taken.', 1;

    IF EXISTS (SELECT 1 FROM [User] WHERE Email = @email)
        THROW 53035, 'Email is already registered.', 1;

    BEGIN TRANSACTION;

        INSERT INTO [User] (FirstName, LastName, Email, Address, DateOfBirth,
                            Username, [Password], [Rank], AccountStatus,
                            RegistrationDate, PreferredLanguage)
        VALUES (@first_name, @last_name, @email, @address, @date_of_birth,
                @username, @password,
                CASE WHEN @role = 'Team Lead' THEN 2 ELSE 3 END,
                'Active', CAST(GETDATE() AS DATE), @preferred_language);

        DECLARE @user_id INT = SCOPE_IDENTITY();

        IF NULLIF(LTRIM(RTRIM(@phone)), '') IS NOT NULL
            INSERT INTO UserPhone (UserID, PhoneNumber) VALUES (@user_id, @phone);

        INSERT INTO Staff (UserID) VALUES (@user_id);

        IF @role = 'Team Lead'
            INSERT INTO TeamLead (UserID) VALUES (@user_id);
        ELSE
            INSERT INTO SupportAgent (UserID) VALUES (@user_id);

    COMMIT TRANSACTION;
END;
GO


CREATE OR ALTER PROCEDURE Review_Time_Off
    @request_id    INT,
    @team_lead_id  INT,
    @decision      VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF dbo.helper_IsActiveStaff(@team_lead_id, 'Team Lead') = 0
        THROW 53040, 'Only an Active Team Lead can review time-off requests.', 1;

    IF @decision IS NULL OR @decision NOT IN ('Approved', 'Rejected')
        THROW 53041, 'Decision must be Approved or Rejected.', 1;

    BEGIN TRANSACTION;

    DECLARE @tutor_id INT, @start_date DATE, @end_date DATE;

    SELECT @tutor_id = TutorID, @start_date = StartDate, @end_date = EndDate
    FROM TimeOffRequest WITH (UPDLOCK, HOLDLOCK)
    WHERE RequestID = @request_id AND ApprovalStatus = 'Pending';

    IF @tutor_id IS NULL
        THROW 53042, 'Time-off request does not exist or is not Pending.', 1;

    IF @decision = 'Approved'
    BEGIN
        DECLARE @session_id INT, @owner INT, @substitute INT;

        DECLARE session_cursor CURSOR LOCAL STATIC FOR
            SELECT SessionID, OwnerTutorID
            FROM [Session]
            WHERE [Status] = 'Scheduled'
              AND COALESCE(CoverTutorID, OwnerTutorID) = @tutor_id
              AND CAST(ScheduledStartTime AS DATE) BETWEEN @start_date AND @end_date
            ORDER BY ScheduledStartTime, SessionID;

        OPEN session_cursor;
        FETCH NEXT FROM session_cursor INTO @session_id, @owner;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @substitute = NULL;

            /* Workloads are recomputed per session, so earlier hand-overs count. */
            SELECT TOP 1 @substitute = t.UserID
            FROM Tutor AS t
            WHERE t.UserID <> @tutor_id
              AND dbo.helper_IsEligibleSubstitute(t.UserID, @session_id) = 1
            ORDER BY (SELECT COUNT(*) FROM [Session] AS s
                      WHERE s.[Status] = 'Scheduled'
                        AND s.ScheduledStartTime > GETDATE()
                        AND COALESCE(s.CoverTutorID, s.OwnerTutorID) = t.UserID),
                     t.UserID;

            IF @substitute IS NOT NULL
                UPDATE [Session]
                SET CoverTutorID = CASE WHEN @substitute = @owner THEN NULL ELSE @substitute END
                WHERE SessionID = @session_id;
            ELSE
                EXEC helper_CancelSessionWithRefunds @session_id;

            FETCH NEXT FROM session_cursor INTO @session_id, @owner;
        END;

        CLOSE session_cursor;
        DEALLOCATE session_cursor;
    END;

    UPDATE TimeOffRequest
    SET ApprovalStatus = @decision,
        ApprovedByTeamLeadID = @team_lead_id
    WHERE RequestID = @request_id;

    COMMIT TRANSACTION;
END;
GO


CREATE OR ALTER PROCEDURE Suspend_Account
    @user_id       INT,
    @team_lead_id  INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF dbo.helper_IsActiveStaff(@team_lead_id, 'Team Lead') = 0
        THROW 53050, 'Only an Active Team Lead can suspend accounts.', 1;

    IF EXISTS (SELECT 1 FROM Staff WHERE UserID = @user_id)
        THROW 53051, 'Staff accounts cannot be suspended.', 1;

    IF NOT EXISTS (SELECT 1 FROM [User] WHERE UserID = @user_id AND AccountStatus = 'Active')
        THROW 53052, 'User does not exist or the account is not Active.', 1;

    BEGIN TRANSACTION;

        UPDATE [User] SET AccountStatus = 'Suspended' WHERE UserID = @user_id;

        DECLARE @id INT;

        IF EXISTS (SELECT 1 FROM Tutor WHERE UserID = @user_id)
        BEGIN
            DECLARE tutor_cursor CURSOR LOCAL STATIC FOR
                SELECT SessionID
                FROM [Session]
                WHERE [Status] = 'Scheduled'
                  AND ScheduledStartTime > GETDATE()
                  AND COALESCE(CoverTutorID, OwnerTutorID) = @user_id;

            OPEN tutor_cursor;
            FETCH NEXT FROM tutor_cursor INTO @id;
            WHILE @@FETCH_STATUS = 0
            BEGIN
                EXEC helper_CancelSessionWithRefunds @id;
                FETCH NEXT FROM tutor_cursor INTO @id;
            END;
            CLOSE tutor_cursor;
            DEALLOCATE tutor_cursor;

            UPDATE Teaches
            SET ApprovalStatus = 'Rejected'
            WHERE TutorID = @user_id AND ApprovalStatus = 'Pending';

            UPDATE TimeOffRequest
            SET ApprovalStatus = 'Rejected',
                ApprovedByTeamLeadID = @team_lead_id
            WHERE TutorID = @user_id AND ApprovalStatus = 'Pending';
        END;

        IF EXISTS (SELECT 1 FROM Student WHERE UserID = @user_id)
        BEGIN
            DECLARE student_cursor CURSOR LOCAL STATIC FOR
                SELECT a.SessionID
                FROM Attends AS a
                JOIN [Session] AS se ON se.SessionID = a.SessionID
                WHERE a.StudentID = @user_id
                  AND se.[Status] = 'Scheduled'
                  AND se.ScheduledStartTime > GETDATE();

            OPEN student_cursor;
            FETCH NEXT FROM student_cursor INTO @id;
            WHILE @@FETCH_STATUS = 0
            BEGIN
                EXEC helper_CancelBooking @user_id, @id;
                FETCH NEXT FROM student_cursor INTO @id;
            END;
            CLOSE student_cursor;
            DEALLOCATE student_cursor;
        END;

    COMMIT TRANSACTION;
END;
GO


CREATE OR ALTER PROCEDURE Reactivate_Account
    @user_id       INT,
    @team_lead_id  INT
AS
BEGIN
    SET NOCOUNT ON;

    IF dbo.helper_IsActiveStaff(@team_lead_id, 'Team Lead') = 0
        THROW 53060, 'Only an Active Team Lead can reactivate accounts.', 1;

    IF NOT EXISTS (SELECT 1 FROM [User] WHERE UserID = @user_id AND AccountStatus = 'Suspended')
        THROW 53061, 'User does not exist or the account is not Suspended.', 1;

    UPDATE [User] SET AccountStatus = 'Active' WHERE UserID = @user_id;
END;
GO


CREATE OR ALTER PROCEDURE Add_Course
    @course_name       VARCHAR(100),
    @subject_category  VARCHAR(50),
    @description       VARCHAR(255),
    @language          VARCHAR(30),
    @team_lead_id      INT
AS
BEGIN
    SET NOCOUNT ON;

    IF dbo.helper_IsActiveStaff(@team_lead_id, 'Team Lead') = 0
        THROW 53070, 'Only an Active Team Lead can add courses.', 1;

    IF NULLIF(LTRIM(RTRIM(@course_name)), '') IS NULL
       OR NULLIF(LTRIM(RTRIM(@subject_category)), '') IS NULL
       OR NULLIF(LTRIM(RTRIM(@language)), '') IS NULL
        THROW 53071, 'Course name, subject category and language are required.', 1;

    IF EXISTS (SELECT 1 FROM Course WHERE CourseName = @course_name AND [Language] = @language)
        THROW 53072, 'A course with this name already exists in this language.', 1;

    INSERT INTO Course (CourseName, SubjectCategory, [Description], [Language])
    VALUES (@course_name, @subject_category, @description, @language);
END;
GO


CREATE OR ALTER PROCEDURE Resolve_Dispute
    @dispute_id     INT,
    @staff_id       INT,
    @refund_amount  DECIMAL(10,2) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRANSACTION;

    DECLARE @status VARCHAR(20), @agent INT, @team_lead INT, @transaction_id INT;

    SELECT @status         = [Status],
           @agent          = HandledByAgentID,
           @team_lead      = EscalatedToTeamLeadID,
           @transaction_id = TransactionID
    FROM Dispute WITH (UPDLOCK, HOLDLOCK)
    WHERE DisputeID = @dispute_id;

    IF @status IS NULL
        THROW 53080, 'Dispute does not exist.', 1;

    IF @status = 'Resolved'
        THROW 53081, 'Dispute is already Resolved.', 1;

    IF @status = 'Open'
       AND NOT (@staff_id = @agent AND dbo.helper_IsActiveStaff(@staff_id, 'Support Agent') = 1)
        THROW 53082, 'An Open dispute can only be resolved by its Support Agent.', 1;

    IF @status = 'Escalated'
       AND NOT (@staff_id = @team_lead AND dbo.helper_IsActiveStaff(@staff_id, 'Team Lead') = 1)
        THROW 53083, 'An Escalated dispute can only be resolved by its Team Lead.', 1;

    IF @refund_amount < 0
        THROW 53084, 'Refund amount cannot be negative.', 1;

    IF @refund_amount > 0
    BEGIN
        IF @status = 'Open' AND @refund_amount > 200.00
            THROW 53085, 'A Support Agent can refund at most 200.00.', 1;

        DECLARE @pay_amount DECIMAL(10,2), @wallet_id INT, @session_id INT;

        SELECT @pay_amount = Amount, @wallet_id = WalletID, @session_id = SessionID
        FROM [Transaction]
        WHERE TransactionID = @transaction_id
          AND TransactionType = 'Session Payment';

        IF @pay_amount IS NULL
            THROW 53086, 'A refund needs the dispute to be linked to a Session Payment transaction.', 1;

        DECLARE @already_refunded DECIMAL(10,2) =
            (SELECT ISNULL(SUM(Amount), 0) FROM [Transaction]
             WHERE WalletID = @wallet_id AND SessionID = @session_id
               AND TransactionType = 'Refund' AND [Status] = 'Completed');

        IF @refund_amount > @pay_amount - @already_refunded
            THROW 53087, 'Refund exceeds the payment amount minus refunds already recorded.', 1;

        INSERT INTO [Transaction] (Amount, TransactionType, TransactionDate, [Status],
                                   WalletID, SessionID)
        VALUES (@refund_amount, 'Refund', GETDATE(), 'Completed', @wallet_id, @session_id);
    END;

    UPDATE Dispute SET [Status] = 'Resolved' WHERE DisputeID = @dispute_id;

    COMMIT TRANSACTION;
END;
GO


CREATE OR ALTER FUNCTION Revenue_Report
(
    @from_date  DATE,
    @to_date    DATE
)
RETURNS TABLE
AS
RETURN
    SELECT
        g.subject_category,
        g.completed_sessions,
        g.gross_revenue,
        CAST(g.gross_revenue - CAST(g.gross_revenue * 0.15 AS DECIMAL(10,2))
             AS DECIMAL(10,2))                           AS tutor_payouts,
        CAST(g.gross_revenue * 0.15 AS DECIMAL(10,2))    AS platform_commission
    FROM (
        SELECT
            c.SubjectCategory                           AS subject_category,
            COUNT(*)                                    AS completed_sessions,
            CAST(SUM(p.paid) AS DECIMAL(10,2))          AS gross_revenue
        FROM [Session] AS se
        JOIN Course AS c ON c.CourseID = se.CourseID
        CROSS APPLY (
            SELECT ISNULL(SUM(tr.Amount), 0) AS paid
            FROM [Transaction] AS tr
            WHERE tr.SessionID = se.SessionID
              AND tr.TransactionType = 'Session Payment'
              AND tr.[Status] = 'Completed'
        ) AS p
        WHERE se.[Status] = 'Completed'
          AND CAST(se.ScheduledStartTime AS DATE) BETWEEN @from_date AND @to_date
        GROUP BY c.SubjectCategory
    ) AS g;
GO




GO



/* Active Support Agent with the fewest Open disputes; ties: smallest ID.
   NULL if there is none. */
CREATE OR ALTER FUNCTION helper_LeastBusySupportAgent ()
RETURNS INT
AS
BEGIN
    DECLARE @id INT;

    SELECT TOP 1 @id = sa.UserID
    FROM SupportAgent AS sa
    JOIN [User] AS u ON u.UserID = sa.UserID
    WHERE u.AccountStatus = 'Active'
    ORDER BY (SELECT COUNT(*) FROM Dispute AS d
              WHERE d.HandledByAgentID = sa.UserID
                AND d.[Status] = 'Open'),
             sa.UserID;

    RETURN @id;
END;
GO


CREATE OR ALTER PROCEDURE Raise_Dispute
    @user_id         INT,
    @category        VARCHAR(20),
    @description     VARCHAR(500),
    @session_id      INT = NULL,
    @transaction_id  INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM Student WHERE UserID = @user_id)
       AND NOT EXISTS (SELECT 1 FROM Tutor WHERE UserID = @user_id)
        THROW 54001, 'Only students and tutors can raise disputes.', 1;

    IF NOT EXISTS (SELECT 1 FROM [User] WHERE UserID = @user_id AND AccountStatus = 'Active')
        THROW 54002, 'The user account is not Active.', 1;

    IF @category IS NULL OR @category NOT IN ('Payment', 'Conduct', 'Quality')
        THROW 54003, 'Category must be Payment, Conduct or Quality.', 1;

    IF NULLIF(LTRIM(RTRIM(@description)), '') IS NULL
        THROW 54004, 'A description is required.', 1;

    IF @category = 'Payment' AND @transaction_id IS NULL
        THROW 54005, 'A Payment dispute needs a transaction.', 1;

    IF @session_id IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM Attends
                       WHERE SessionID = @session_id AND StudentID = @user_id)
       AND NOT EXISTS (SELECT 1 FROM [Session]
                       WHERE SessionID = @session_id
                         AND COALESCE(CoverTutorID, OwnerTutorID) = @user_id)
        THROW 54006, 'The session must be one you booked or delivered.', 1;

    DECLARE @amount DECIMAL(10,2);

    IF @transaction_id IS NOT NULL
    BEGIN
        SELECT @amount = tr.Amount
        FROM [Transaction] AS tr
        LEFT JOIN Wallet    AS w  ON w.WalletID   = tr.WalletID
        LEFT JOIN [Session] AS se ON se.SessionID = tr.SessionID
        WHERE tr.TransactionID = @transaction_id
          AND (   w.StudentID = @user_id
               OR (tr.TransactionType = 'Session Payment'
                   AND COALESCE(se.CoverTutorID, se.OwnerTutorID) = @user_id));

        IF @amount IS NULL
            THROW 54007, 'The transaction must belong to your wallet or be a payment for a session you delivered.', 1;
    END;

    DECLARE @status VARCHAR(20), @agent INT = NULL, @team_lead INT = NULL;

    BEGIN TRANSACTION;

        IF @amount > 200.00
        BEGIN
            SET @status    = 'Escalated';
            SET @team_lead = dbo.helper_LeastBusyTeamLead();
            IF @team_lead IS NULL
                THROW 54008, 'There is no Active Team Lead to assign the dispute to.', 1;
        END
        ELSE
        BEGIN
            SET @status = 'Open';
            SET @agent  = dbo.helper_LeastBusySupportAgent();
            IF @agent IS NULL
                THROW 54009, 'There is no Active Support Agent to assign the dispute to.', 1;
        END;

        INSERT INTO Dispute (SubmissionDate, [Description], Category, [Status],
                             RaisedByUserID, HandledByAgentID, EscalatedToTeamLeadID,
                             SessionID, TransactionID)
        VALUES (CAST(GETDATE() AS DATE), @description, @category, @status,
                @user_id, @agent, @team_lead, @session_id, @transaction_id);

    COMMIT TRANSACTION;
END;
GO


CREATE OR ALTER PROCEDURE Upload_Document
    @user_id           INT,
    @document_type     VARCHAR(30),
    @description       VARCHAR(255),
    @file_name         VARCHAR(100),
    @storage_location  VARCHAR(255),
    @file_size         INT,
    @dispute_id        INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM [User] WHERE UserID = @user_id)
        THROW 54020, 'User does not exist.', 1;

    IF @document_type IS NULL
       OR @document_type NOT IN ('Tutor Certification', 'Government ID', 'Dispute Evidence')
        THROW 54021, 'Document type must be Tutor Certification, Government ID or Dispute Evidence.', 1;

    IF NULLIF(LTRIM(RTRIM(@file_name)), '') IS NULL
       OR NULLIF(LTRIM(RTRIM(@storage_location)), '') IS NULL
        THROW 54022, 'File name and storage location are required.', 1;

    IF @file_size IS NULL OR @file_size <= 0
        THROW 54023, 'File size must be greater than 0.', 1;

    IF @document_type = 'Dispute Evidence'
       AND NOT EXISTS (SELECT 1 FROM Dispute
                       WHERE DisputeID = @dispute_id AND RaisedByUserID = @user_id)
        THROW 54024, 'Dispute Evidence must be linked to a dispute you raised.', 1;

    IF @document_type <> 'Dispute Evidence' AND @dispute_id IS NOT NULL
        THROW 54025, 'Only Dispute Evidence can be linked to a dispute.', 1;

    INSERT INTO Document (DocumentType, [Description], [FileName], StorageLocation, FileSize,
                          UploadDate, VerificationStatus, UploadedByUserID, DisputeID,
                          VerifiedByAgentID)
    VALUES (@document_type, @description, @file_name, @storage_location, @file_size,
            CAST(GETDATE() AS DATE), 'Pending', @user_id, @dispute_id, NULL);
END;
GO


CREATE OR ALTER FUNCTION Search_Tutors
(
    @student_id  INT,
    @course_id   INT,
    @max_rate    DECIMAL(10,2) = NULL
)
RETURNS TABLE
AS
RETURN
    SELECT
        t.UserID                          AS tutor_id,
        u.FirstName + ' ' + u.LastName    AS tutor_name,
        CAST(CASE WHEN EXISTS (SELECT 1 FROM Student AS s WHERE s.UserID = t.UserID)
                  THEN 1 ELSE 0 END AS BIT) AS is_peer_tutor,
        te.HourlyRate                     AS hourly_rate,
        r.avg_rating,
        r.reviews_count,
        ns.next_session_start
    FROM Tutor AS t
    JOIN [User]  AS u  ON u.UserID = t.UserID
    JOIN Teaches AS te ON te.TutorID = t.UserID
                      AND te.CourseID = @course_id
                      AND te.ApprovalStatus = 'Approved'
    OUTER APPLY (
        SELECT CAST(AVG(CAST(rv.Rating AS DECIMAL(5,2))) AS DECIMAL(3,2)) AS avg_rating,
               COUNT(*)                                                 AS reviews_count
        FROM Review AS rv
        JOIN [Session] AS se ON se.SessionID = rv.SessionID
        WHERE COALESCE(se.CoverTutorID, se.OwnerTutorID) = t.UserID
    ) AS r
    OUTER APPLY (
        SELECT MIN(se.ScheduledStartTime) AS next_session_start
        FROM [Session] AS se
        WHERE se.CourseID = @course_id
          AND se.[Status] = 'Scheduled'
          AND se.ScheduledStartTime > GETDATE()
          AND COALESCE(se.CoverTutorID, se.OwnerTutorID) = t.UserID
          AND (SELECT COUNT(*) FROM Attends AS a WHERE a.SessionID = se.SessionID)
              < se.MaxCapacity
    ) AS ns
    WHERE u.AccountStatus = 'Active'
      AND t.UserID <> @student_id
      AND (@max_rate IS NULL OR te.HourlyRate <= @max_rate);
GO


CREATE OR ALTER FUNCTION Reconcile_Session_Payments ()
RETURNS TABLE
AS
RETURN
    SELECT session_id, student_id, payment_amount, refunded_amount, issue
    FROM (
        SELECT
            a.SessionID                           AS session_id,
            a.StudentID                           AS student_id,
            CAST(m.paid     AS DECIMAL(10,2))     AS payment_amount,
            CAST(m.refunded AS DECIMAL(10,2))     AS refunded_amount,
            CASE
                WHEN m.payments = 0
                    THEN 'Missing Payment'
                WHEN se.[Status] = 'Completed'
                     AND m.latest_status = 'Pending'
                     AND m.refunded < m.paid
                    THEN 'Unreleased Payment'
                WHEN se.[Status] = 'Cancelled'
                     AND m.refunded < m.paid
                    THEN 'Missing Refund'
            END                                   AS issue
        FROM Attends AS a
        JOIN [Session] AS se ON se.SessionID = a.SessionID
        LEFT JOIN Wallet AS w ON w.StudentID = a.StudentID
        CROSS APPLY (
            SELECT
                ISNULL(SUM(CASE WHEN tr.TransactionType = 'Session Payment'
                                THEN 1 ELSE 0 END), 0)  AS payments,
                ISNULL(SUM(CASE WHEN tr.TransactionType = 'Session Payment'
                                THEN tr.Amount END), 0) AS paid,
                ISNULL(SUM(CASE WHEN tr.TransactionType = 'Refund' AND tr.[Status] = 'Completed'
                                THEN tr.Amount END), 0) AS refunded
            FROM [Transaction] AS tr
            WHERE tr.WalletID = w.WalletID
              AND tr.SessionID = a.SessionID
        ) AS agg
        OUTER APPLY (
            SELECT TOP 1 p.[Status] AS latest_status
            FROM [Transaction] AS p
            WHERE p.WalletID = w.WalletID
              AND p.SessionID = a.SessionID
              AND p.TransactionType = 'Session Payment'
            ORDER BY p.TransactionID DESC
        ) AS lp
        CROSS APPLY (
            SELECT agg.payments, agg.paid, agg.refunded, lp.latest_status
        ) AS m
    ) AS x
    WHERE x.issue IS NOT NULL;
GO


CREATE OR ALTER FUNCTION Platform_Health_Snapshot ()
RETURNS TABLE
AS
RETURN
    SELECT
        (SELECT COUNT(*) FROM Tutor AS t JOIN [User] AS u ON u.UserID = t.UserID
         WHERE u.AccountStatus = 'Active')                                AS active_tutors,
        (SELECT COUNT(*) FROM Student AS s JOIN [User] AS u ON u.UserID = s.UserID
         WHERE u.AccountStatus = 'Active')                                AS active_students,
        (SELECT COUNT(*) FROM [Session]
         WHERE CAST(ScheduledStartTime AS DATE) = CAST(GETDATE() AS DATE)
           AND [Status] <> 'Cancelled')                                   AS sessions_today,
        (SELECT COUNT(*) FROM [Transaction]
         WHERE TransactionType = 'Session Payment'
           AND CAST(TransactionDate AS DATE) = CAST(GETDATE() AS DATE))   AS bookings_today,
        (SELECT COUNT(*) FROM Dispute
         WHERE [Status] IN ('Open', 'Escalated'))                         AS open_disputes,
        (SELECT COUNT(*) FROM TimeOffRequest
         WHERE ApprovalStatus = 'Pending')                                AS pending_time_off_requests;
GO


GO

USE MintorDB;
GO

IF OBJECT_ID('dbo.h_Admin', 'U') IS NULL
    CREATE TABLE dbo.h_Admin (
        UserID INT NOT NULL PRIMARY KEY
    );
GO

CREATE OR ALTER FUNCTION dbo.h_UserIdentity (@username VARCHAR(30))
RETURNS TABLE
AS
RETURN
    SELECT
        u.UserID                          AS user_id,
        u.FirstName + ' ' + u.LastName    AS full_name,
        u.AccountStatus                   AS account_status,
        CAST(CASE WHEN EXISTS (SELECT 1 FROM Student s WHERE s.UserID = u.UserID)
                  THEN 1 ELSE 0 END AS BIT) AS is_student,
        CAST(CASE WHEN EXISTS (SELECT 1 FROM Tutor t WHERE t.UserID = u.UserID)
                  THEN 1 ELSE 0 END AS BIT) AS is_tutor,
        CASE WHEN EXISTS (SELECT 1 FROM dbo.h_Admin a WHERE a.UserID = u.UserID)    THEN 'Admin'
             WHEN EXISTS (SELECT 1 FROM TeamLead tl WHERE tl.UserID = u.UserID)     THEN 'TeamLead'
             WHEN EXISTS (SELECT 1 FROM SupportAgent sa WHERE sa.UserID = u.UserID) THEN 'SupportAgent'
        END                               AS staff_role
    FROM [User] AS u
    WHERE u.Username = @username;
GO

CREATE OR ALTER FUNCTION dbo.h_StudentProfile (@student_id INT)
RETURNS TABLE
AS
RETURN
    SELECT
        u.UserID                                 AS student_id,
        u.FirstName + ' ' + u.LastName           AS full_name,
        dbo.Wallet_Available_Balance(u.UserID)   AS available_balance,
        nx.session_id                            AS next_session_id,
        nx.course_name                           AS next_course_name,
        nx.tutor_name                            AS next_tutor_name,
        nx.scheduled_start_time                  AS next_start_time,
        nx.duration                              AS next_duration
    FROM [User] AS u
    JOIN Student AS s ON s.UserID = u.UserID
    OUTER APPLY (
        SELECT TOP 1 m.session_id, m.course_name, m.tutor_name,
                     m.scheduled_start_time, m.duration
        FROM dbo.My_Upcoming_Sessions(u.UserID) AS m
        ORDER BY m.scheduled_start_time
    ) AS nx
    WHERE u.UserID = @student_id;
GO

CREATE OR ALTER FUNCTION dbo.h_TutorProfile (@tutor_id INT)
RETURNS TABLE
AS
RETURN
    SELECT
        u.UserID                          AS tutor_id,
        u.FirstName + ' ' + u.LastName    AS full_name,
        t.VerificationStatus              AS verification_status,
        t.YearsOfExperience               AS years_of_experience,
        t.HourlyRate                      AS default_hourly_rate,
        (SELECT COUNT(*) FROM Teaches AS te
         WHERE te.TutorID = u.UserID AND te.ApprovalStatus = 'Approved') AS approved_courses
    FROM [User] AS u
    JOIN Tutor AS t ON t.UserID = u.UserID
    WHERE u.UserID = @tutor_id;
GO

CREATE OR ALTER FUNCTION dbo.h_TutorApprovedCourses (@tutor_id INT)
RETURNS TABLE
AS
RETURN
    SELECT
        c.CourseID                                 AS course_id,
        c.CourseName                               AS course_name,
        c.SubjectCategory                          AS subject_category,
        c.[Language]                               AS course_language,
        COALESCE(te.HourlyRate, t.HourlyRate)      AS hourly_rate,
        te.AuthorizedDate                          AS authorized_date
    FROM Teaches AS te
    JOIN Course  AS c ON c.CourseID = te.CourseID
    JOIN Tutor   AS t ON t.UserID   = te.TutorID
    WHERE te.TutorID = @tutor_id
      AND te.ApprovalStatus = 'Approved';
GO

/* The base schema has no agent-to-Team-Lead link, so this table holds it.
   No foreign keys on purpose, so dropAllTables still works. */
IF OBJECT_ID('dbo.h_AgentTeamLead', 'U') IS NULL
    CREATE TABLE dbo.h_AgentTeamLead (
        AgentID     INT NOT NULL PRIMARY KEY,
        TeamLeadID  INT NOT NULL
    );
GO

CREATE OR ALTER PROCEDURE dbo.h_SetAgentTeamLead
    @agent_id      INT,
    @team_lead_id  INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM SupportAgent WHERE UserID = @agent_id)
        THROW 59001, 'Support Agent does not exist.', 1;
    IF NOT EXISTS (SELECT 1 FROM TeamLead WHERE UserID = @team_lead_id)
        THROW 59002, 'Team Lead does not exist.', 1;

    UPDATE dbo.h_AgentTeamLead SET TeamLeadID = @team_lead_id WHERE AgentID = @agent_id;
    IF @@ROWCOUNT = 0
        INSERT INTO dbo.h_AgentTeamLead (AgentID, TeamLeadID) VALUES (@agent_id, @team_lead_id);
END;
GO

CREATE OR ALTER FUNCTION dbo.h_StaffProfile (@staff_id INT)
RETURNS TABLE
AS
RETURN
    SELECT
        u.UserID                          AS staff_id,
        u.FirstName + ' ' + u.LastName    AS full_name,
        CASE WHEN tl.UserID IS NOT NULL THEN 'Team Lead' ELSE 'Support Agent' END AS role_name,
        lead.FirstName + ' ' + lead.LastName AS team_lead_name
    FROM [User] AS u
    JOIN Staff AS st ON st.UserID = u.UserID
    LEFT JOIN TeamLead            AS tl   ON tl.UserID   = u.UserID
    LEFT JOIN dbo.h_AgentTeamLead AS link ON link.AgentID = u.UserID
    LEFT JOIN [User]              AS lead ON lead.UserID = link.TeamLeadID
    WHERE u.UserID = @staff_id;
GO

CREATE OR ALTER FUNCTION dbo.h_MyPhones (@user_id INT)
RETURNS TABLE
AS
RETURN
    SELECT PhoneNumber AS phone_number
    FROM UserPhone
    WHERE UserID = @user_id;
GO

GO


CREATE OR ALTER VIEW dbo.h_PendingDocuments
AS
SELECT d.DocumentID AS document_id,
       d.DocumentType AS document_type,
       d.[Description] AS description,
       d.[FileName] AS file_name,
       d.StorageLocation AS storage_location,
       d.FileSize AS file_size,
       d.UploadDate AS upload_date,
       d.VerificationStatus AS verification_status,
       d.UploadedByUserID AS uploader_id,
       u.FirstName + ' ' + u.LastName AS uploader_name,
       d.DisputeID AS dispute_id,
       t.VerificationStatus AS tutor_verification_status
FROM dbo.Document AS d
JOIN dbo.[User] AS u ON u.UserID = d.UploadedByUserID
LEFT JOIN dbo.Tutor AS t ON t.UserID = d.UploadedByUserID
WHERE d.VerificationStatus = 'Pending';
GO

CREATE OR ALTER VIEW dbo.h_TeamLeadList
AS
SELECT tl.UserID AS team_lead_id,
       u.FirstName + ' ' + u.LastName AS team_lead_name,
       u.Username AS username
FROM dbo.TeamLead AS tl
JOIN dbo.[User] AS u ON u.UserID = tl.UserID
WHERE u.AccountStatus = 'Active';
GO

CREATE OR ALTER FUNCTION dbo.h_MyTimeOffRequests (@tutor_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT r.RequestID AS request_id,
           r.TutorID AS tutor_id,
           r.StartDate AS start_date,
           r.EndDate AS end_date,
           r.Reason AS reason,
           r.ApprovalStatus AS approval_status,
           r.ApprovedByTeamLeadID AS team_lead_id,
           u.FirstName + ' ' + u.LastName AS team_lead_name
    FROM dbo.TimeOffRequest AS r
    LEFT JOIN dbo.[User] AS u ON u.UserID = r.ApprovedByTeamLeadID
    WHERE r.TutorID = @tutor_id
);
GO

CREATE OR ALTER VIEW dbo.h_TeachingRequestEligibility
AS
SELECT p.tutor_id, p.tutor_name, p.course_id, p.course_name,
       p.is_peer_tutor, p.assessment_score, p.hourly_rate,
       tp.verification_status,
       te.AssessmentResult AS assessment_result,
       CAST(CASE WHEN e.[Status] = 'Completed' THEN 1 ELSE 0 END AS BIT)
           AS completed_enrollment,
       CAST(CASE WHEN te.AssessmentResult = 'Pass'
                 AND (tp.verification_status = 'Verified' OR e.[Status] = 'Completed')
                 THEN 1 ELSE 0 END AS BIT) AS can_be_approved
FROM dbo.PendingTeachingRequests AS p
JOIN dbo.TutorProfiles AS tp ON tp.tutor_id = p.tutor_id
JOIN dbo.Teaches AS te ON te.TutorID = p.tutor_id AND te.CourseID = p.course_id
LEFT JOIN dbo.Enrolls AS e ON e.StudentID = p.tutor_id AND e.CourseID = p.course_id;
GO

-- For a delivering tutor, all bookings are affected; for a student, only
-- their booking is affected. OR avoids double-counting a peer tutor.
CREATE OR ALTER FUNCTION dbo.h_SuspensionPreview (@user_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT s.SessionID AS session_id, c.CourseName AS course_name,
           s.ScheduledStartTime AS scheduled_start_time,
           CAST(CASE WHEN COALESCE(s.CoverTutorID, s.OwnerTutorID) = @user_id
                     THEN 1 ELSE 0 END AS BIT) AS session_will_be_cancelled,
           COUNT(a.StudentID) AS affected_bookings,
           SUM(CASE WHEN a.StudentID IS NOT NULL AND
                       dbo.helper_OutstandingPayment(w.WalletID, s.SessionID) > 0
                    THEN 1 ELSE 0 END) AS bookings_to_refund,
           SUM(CASE WHEN a.StudentID IS NOT NULL AND
                       dbo.helper_OutstandingPayment(w.WalletID, s.SessionID) > 0
                    THEN dbo.helper_OutstandingPayment(w.WalletID, s.SessionID)
                    ELSE CAST(0 AS DECIMAL(10,2)) END) AS refund_total
    FROM dbo.[Session] AS s
    JOIN dbo.Course AS c ON c.CourseID = s.CourseID
    LEFT JOIN dbo.Attends AS a ON a.SessionID = s.SessionID
         AND (COALESCE(s.CoverTutorID, s.OwnerTutorID) = @user_id OR a.StudentID = @user_id)
    LEFT JOIN dbo.Wallet AS w ON w.StudentID = a.StudentID
    WHERE s.[Status] = 'Scheduled' AND s.ScheduledStartTime > GETDATE()
      AND (COALESCE(s.CoverTutorID, s.OwnerTutorID) = @user_id OR a.StudentID = @user_id)
    GROUP BY s.SessionID, c.CourseName, s.ScheduledStartTime,
             s.CoverTutorID, s.OwnerTutorID
);
GO

-- Read affected session IDs from My_Schedule BEFORE the
-- decision. Read this helper before and after the decision for each ID.
-- Difference in total_refunds is the newly recorded refund amount.
CREATE OR ALTER FUNCTION dbo.h_TimeOffSessionOutcome (@session_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT s.SessionID AS session_id, c.CourseName AS course_name,
           s.ScheduledStartTime AS scheduled_start_time,
           s.[Status] AS status,
           COALESCE(s.CoverTutorID, s.OwnerTutorID) AS delivering_tutor_id,
           u.FirstName + ' ' + u.LastName AS delivering_tutor_name,
           (SELECT COUNT(*) FROM dbo.Attends AS a
            WHERE a.SessionID = s.SessionID) AS booked_count,
           (SELECT ISNULL(SUM(tr.Amount), 0)
            FROM dbo.[Transaction] AS tr
            WHERE tr.SessionID = s.SessionID
              AND tr.TransactionType = 'Refund'
              AND tr.[Status] = 'Completed') AS total_refunds,
           (SELECT ISNULL(SUM(CASE
                 WHEN dbo.helper_OutstandingPayment(w.WalletID, a.SessionID) > 0
                 THEN dbo.helper_OutstandingPayment(w.WalletID, a.SessionID)
                 ELSE 0 END), 0)
            FROM dbo.Attends AS a
            JOIN dbo.Wallet AS w ON w.StudentID = a.StudentID
            WHERE a.SessionID = s.SessionID) AS potential_refund
    FROM dbo.[Session] AS s
    JOIN dbo.Course AS c ON c.CourseID = s.CourseID
    JOIN dbo.[User] AS u ON u.UserID = COALESCE(s.CoverTutorID, s.OwnerTutorID)
    WHERE s.SessionID = @session_id
);
GO


CREATE OR ALTER FUNCTION dbo.h_MyDocuments
(
    @user_id  INT
)
RETURNS TABLE
AS
RETURN
    SELECT
        d.DocumentID                        AS document_id,
        d.DocumentType                      AS document_type,
        d.[Description]                     AS description,
        d.[FileName]                        AS file_name,
        d.FileSize                          AS file_size,
        d.UploadDate                        AS upload_date,
        d.VerificationStatus                AS verification_status,
        d.DisputeID                         AS dispute_id,
        v.FirstName + ' ' + v.LastName      AS verified_by
    FROM Document AS d
    LEFT JOIN [User] AS v ON v.UserID = d.VerifiedByAgentID
    WHERE d.UploadedByUserID = @user_id;
GO

CREATE OR ALTER FUNCTION dbo.h_DocumentFile
(
    @user_id      INT,
    @document_id  INT
)
RETURNS TABLE
AS
RETURN
    SELECT
        d.[FileName]        AS file_name,
        d.StorageLocation   AS storage_location
    FROM Document AS d
    LEFT JOIN Dispute AS di ON di.DisputeID = d.DisputeID
    WHERE d.DocumentID = @document_id
      AND (   d.UploadedByUserID = @user_id
           OR EXISTS (SELECT 1 FROM SupportAgent AS sa WHERE sa.UserID = @user_id)
           OR COALESCE(di.EscalatedToTeamLeadID, di.HandledByAgentID) = @user_id);
GO

CREATE OR ALTER FUNCTION dbo.h_DisputeDetails
(
    @staff_id  INT
)
RETURNS TABLE
AS
RETURN
    SELECT
        d.DisputeID                             AS dispute_id,
        d.Category                              AS category,
        d.[Description]                         AS description,
        d.[Status]                              AS status,
        d.SubmissionDate                        AS submission_date,
        DATEDIFF(DAY, d.SubmissionDate, CAST(GETDATE() AS DATE)) AS days_open,
        ru.FirstName + ' ' + ru.LastName        AS raised_by,
        ru.Email                                AS raised_by_email,

        se.SessionID                            AS session_id,
        c.CourseName                            AS course_name,
        tu.FirstName + ' ' + tu.LastName        AS tutor_name,
        se.ScheduledStartTime                   AS scheduled_start_time,
        se.Duration                             AS duration,
        se.[Status]                             AS session_status,
        a.AttendanceStatus                      AS attendance_status,

        tr.TransactionID                        AS transaction_id,
        tr.TransactionType                      AS transaction_type,
        tr.TransactionDate                      AS transaction_date,
        tr.Amount                               AS payment_amount,
        tr.[Status]                             AS payment_status,
        pu.FirstName + ' ' + pu.LastName        AS paid_by,
        ISNULL(rf.already_refunded, 0)          AS already_refunded,

        CAST(CASE
               WHEN d.[Status] = 'Resolved' OR tr.TransactionID IS NULL
                    OR tr.TransactionType <> 'Session Payment'                      THEN 0
               WHEN tr.Amount - ISNULL(rf.already_refunded, 0) <= 0                 THEN 0
               WHEN d.[Status] = 'Open'
                    AND tr.Amount - ISNULL(rf.already_refunded, 0) > 200.00         THEN 200.00
               ELSE tr.Amount - ISNULL(rf.already_refunded, 0)
             END AS DECIMAL(10,2))              AS max_refund
    FROM Dispute AS d
    JOIN [User]             AS ru ON ru.UserID        = d.RaisedByUserID
    LEFT JOIN [Transaction] AS tr ON tr.TransactionID = d.TransactionID
    LEFT JOIN Wallet        AS w  ON w.WalletID       = tr.WalletID
    LEFT JOIN [User]        AS pu ON pu.UserID        = w.StudentID
    LEFT JOIN [Session]     AS se ON se.SessionID     = COALESCE(d.SessionID, tr.SessionID)
    LEFT JOIN Course        AS c  ON c.CourseID       = se.CourseID
    LEFT JOIN [User]        AS tu ON tu.UserID        = COALESCE(se.CoverTutorID, se.OwnerTutorID)
    LEFT JOIN Attends       AS a  ON a.SessionID      = se.SessionID
                                 AND a.StudentID      = d.RaisedByUserID
    OUTER APPLY (
        SELECT SUM(x.Amount) AS already_refunded
        FROM [Transaction] AS x
        WHERE x.WalletID        = tr.WalletID
          AND x.SessionID       = tr.SessionID
          AND x.TransactionType = 'Refund'
          AND x.[Status]        = 'Completed'
    ) AS rf
    WHERE COALESCE(d.EscalatedToTeamLeadID, d.HandledByAgentID) = @staff_id;
GO

CREATE OR ALTER FUNCTION dbo.h_DisputeEvidence
(
    @staff_id    INT,
    @dispute_id  INT
)
RETURNS TABLE
AS
RETURN
    SELECT
        doc.DocumentID      AS document_id,
        doc.[FileName]      AS file_name,
        doc.[Description]   AS description,
        doc.FileSize        AS file_size,
        doc.UploadDate      AS upload_date
    FROM Document AS doc
    JOIN Dispute  AS d ON d.DisputeID = doc.DisputeID
    WHERE doc.DisputeID = @dispute_id
      AND COALESCE(d.EscalatedToTeamLeadID, d.HandledByAgentID) = @staff_id;
GO

CREATE OR ALTER FUNCTION dbo.h_MyDisputes
(
    @user_id  INT
)
RETURNS TABLE
AS
RETURN
    SELECT
        d.DisputeID                         AS dispute_id,
        d.Category                          AS category,
        d.[Description]                     AS description,
        d.[Status]                          AS status,
        d.SubmissionDate                    AS submission_date,
        hu.FirstName + ' ' + hu.LastName    AS handler_name,
        c.CourseName                        AS course_name,
        se.ScheduledStartTime               AS scheduled_start_time,
        tr.TransactionType                  AS transaction_type,
        tr.Amount                           AS payment_amount,
        (SELECT COUNT(*) FROM Document AS doc
         WHERE doc.DisputeID = d.DisputeID) AS evidence_count
    FROM Dispute AS d
    LEFT JOIN [User]        AS hu ON hu.UserID = COALESCE(d.EscalatedToTeamLeadID, d.HandledByAgentID)
    LEFT JOIN [Transaction] AS tr ON tr.TransactionID = d.TransactionID
    LEFT JOIN [Session]     AS se ON se.SessionID = COALESCE(d.SessionID, tr.SessionID)
    LEFT JOIN Course        AS c  ON c.CourseID   = se.CourseID
    WHERE d.RaisedByUserID = @user_id;
GO

CREATE OR ALTER FUNCTION dbo.h_MyPayments
(
    @student_id  INT
)
RETURNS TABLE
AS
RETURN
    SELECT
        ws.transaction_id,
        ws.transaction_date,
        ws.amount,
        ws.status,
        ws.session_id,
        c.CourseName                        AS course_name,
        se.ScheduledStartTime               AS scheduled_start_time,
        u.FirstName + ' ' + u.LastName      AS tutor_name
    FROM dbo.My_Wallet_Statement(@student_id) AS ws
    JOIN [Session] AS se ON se.SessionID = ws.session_id
    JOIN Course    AS c  ON c.CourseID   = se.CourseID
    JOIN [User]    AS u  ON u.UserID     = COALESCE(se.CoverTutorID, se.OwnerTutorID)
    WHERE ws.transaction_type = 'Session Payment';
GO

CREATE OR ALTER FUNCTION dbo.h_MyDeliveredPayments
(
    @tutor_id  INT
)
RETURNS TABLE
AS
RETURN
    SELECT
        tr.TransactionID                    AS transaction_id,
        tr.TransactionDate                  AS transaction_date,
        tr.Amount                           AS amount,
        tr.[Status]                         AS status,
        se.SessionID                        AS session_id,
        c.CourseName                        AS course_name,
        se.ScheduledStartTime               AS scheduled_start_time,
        u.FirstName + ' ' + u.LastName      AS student_name
    FROM [Transaction] AS tr
    JOIN [Session] AS se ON se.SessionID = tr.SessionID
    JOIN Course    AS c  ON c.CourseID   = se.CourseID
    JOIN Wallet    AS w  ON w.WalletID   = tr.WalletID
    JOIN [User]    AS u  ON u.UserID     = w.StudentID
    WHERE tr.TransactionType = 'Session Payment'
      AND COALESCE(se.CoverTutorID, se.OwnerTutorID) = @tutor_id;
GO

CREATE OR ALTER FUNCTION dbo.h_PaymentWarnings ()
RETURNS TABLE
AS
RETURN
    SELECT
        r.session_id,
        c.CourseName                        AS course_name,
        se.ScheduledStartTime               AS scheduled_start_time,
        se.[Status]                         AS session_status,
        u.FirstName + ' ' + u.LastName      AS student_name,
        r.payment_amount,
        r.refunded_amount,
        r.issue
    FROM dbo.Reconcile_Session_Payments() AS r
    JOIN [Session] AS se ON se.SessionID = r.session_id
    JOIN Course    AS c  ON c.CourseID   = se.CourseID
    JOIN [User]    AS u  ON u.UserID     = r.student_id;
GO


CREATE OR ALTER FUNCTION dbo.h_MyAvailability
(
    @tutor_id  INT
)
RETURNS TABLE
AS
RETURN
    SELECT
        s.SlotNo        AS slot_no,
        s.DayOfWeek     AS day_of_week,
        CASE s.DayOfWeek WHEN 'Monday'    THEN 1 WHEN 'Tuesday'  THEN 2
                         WHEN 'Wednesday' THEN 3 WHEN 'Thursday' THEN 4
                         WHEN 'Friday'    THEN 5 WHEN 'Saturday' THEN 6
                         ELSE 7 END AS day_order,
        s.StartTime     AS start_time,
        s.EndTime       AS end_time,
        (SELECT COUNT(*)
         FROM [Session] AS se
         WHERE COALESCE(se.CoverTutorID, se.OwnerTutorID) = s.TutorID
           AND se.[Status] = 'Scheduled'
           AND se.ScheduledStartTime > GETDATE()
           AND dbo.helper_DayName(se.ScheduledStartTime) = s.DayOfWeek
           AND CAST(se.ScheduledStartTime AS DATE)
               = CAST(DATEADD(MINUTE, se.Duration, se.ScheduledStartTime) AS DATE)
           AND CAST(se.ScheduledStartTime AS TIME) >= s.StartTime
           AND CAST(DATEADD(MINUTE, se.Duration, se.ScheduledStartTime) AS TIME) <= s.EndTime
        )               AS upcoming_sessions
    FROM AvailabilitySlot AS s
    WHERE s.TutorID = @tutor_id;
GO

CREATE OR ALTER FUNCTION dbo.h_MyTeachingCourses
(
    @tutor_id  INT
)
RETURNS TABLE
AS
RETURN
    SELECT
        te.CourseID             AS course_id,
        c.CourseName            AS course_name,
        c.SubjectCategory       AS subject_category,
        c.[Language]            AS [language],
        te.AssessmentScore      AS assessment_score,
        te.AssessmentResult     AS assessment_result,
        te.ApprovalStatus       AS approval_status,
        te.HourlyRate           AS hourly_rate,
        te.AuthorizedDate       AS authorized_date,
        CAST(CASE WHEN t.VerificationStatus = 'Verified'
                    OR EXISTS (SELECT 1 FROM Enrolls AS e
                               WHERE e.StudentID = te.TutorID
                                 AND e.CourseID  = te.CourseID
                                 AND e.[Status]  = 'Completed')
                  THEN 1 ELSE 0 END AS BIT) AS can_be_approved
    FROM Teaches AS te
    JOIN Course  AS c ON c.CourseID = te.CourseID
    JOIN Tutor   AS t ON t.UserID   = te.TutorID
    WHERE te.TutorID = @tutor_id;
GO

CREATE OR ALTER FUNCTION dbo.h_MyScheduleActions
(
    @tutor_id   INT,
    @from_date  DATE,
    @to_date    DATE
)
RETURNS TABLE
AS
RETURN
    SELECT
        s.session_id,
        s.course_name,
        s.scheduled_start_time,
        DATEADD(MINUTE, s.duration, s.scheduled_start_time) AS end_time,
        s.duration,
        s.session_type,
        s.status,
        s.booked_count,
        s.is_covering,
        x.unmarked_count,
        CASE
            WHEN s.status <> 'Scheduled' OR s.scheduled_start_time > GETDATE()      THEN 'None'
            WHEN s.booked_count = 0                                                 THEN 'No bookings'
            WHEN x.unmarked_count > 0                                               THEN 'Mark attendance'
            WHEN DATEADD(MINUTE, s.duration, s.scheduled_start_time) > GETDATE()    THEN 'Wait for the end'
            ELSE 'Complete'
        END                                                 AS needed_action
    FROM dbo.My_Schedule(@tutor_id, @from_date, @to_date) AS s
    CROSS APPLY (
        SELECT COUNT(*) AS unmarked_count
        FROM Attends AS a
        WHERE a.SessionID = s.session_id
          AND a.AttendanceStatus IS NULL
    ) AS x;
GO

CREATE OR ALTER FUNCTION dbo.h_SessionBookings
(
    @tutor_id    INT,
    @session_id  INT
)
RETURNS TABLE
AS
RETURN
    SELECT
        a.StudentID                         AS student_id,
        u.FirstName + ' ' + u.LastName      AS student_name,
        a.AttendanceStatus                  AS attendance_status,
        p.Amount                            AS payment_amount,
        p.[Status]                          AS payment_status,
        dbo.helper_OutstandingPayment(w.WalletID, a.SessionID) AS outstanding
    FROM Attends AS a
    JOIN [Session]   AS se ON se.SessionID = a.SessionID
    JOIN [User]      AS u  ON u.UserID     = a.StudentID
    LEFT JOIN Wallet AS w  ON w.StudentID  = a.StudentID
    OUTER APPLY (
        SELECT TOP 1 tr.Amount, tr.[Status]
        FROM [Transaction] AS tr
        WHERE tr.WalletID = w.WalletID
          AND tr.SessionID = a.SessionID
          AND tr.TransactionType = 'Session Payment'
        ORDER BY tr.TransactionID DESC
    ) AS p
    WHERE a.SessionID = @session_id
      AND COALESCE(se.CoverTutorID, se.OwnerTutorID) = @tutor_id;
GO

CREATE OR ALTER FUNCTION dbo.h_EligibleSubstitutes
(
    @tutor_id    INT,
    @session_id  INT
)
RETURNS TABLE
AS
RETURN
    SELECT
        tp.tutor_id,
        tp.tutor_name,
        tp.avg_rating,
        tp.reviews_count,
        (SELECT COUNT(*)
         FROM [Session] AS s
         WHERE s.[Status] = 'Scheduled'
           AND s.ScheduledStartTime > GETDATE()
           AND COALESCE(s.CoverTutorID, s.OwnerTutorID) = tp.tutor_id) AS upcoming_sessions
    FROM TutorProfiles AS tp
    WHERE EXISTS (SELECT 1 FROM [Session] AS se
                  WHERE se.SessionID = @session_id
                    AND COALESCE(se.CoverTutorID, se.OwnerTutorID) = @tutor_id)
      AND dbo.helper_IsEligibleSubstitute(tp.tutor_id, @session_id) = 1;
GO


CREATE OR ALTER FUNCTION dbo.h_MyPastSessions
(
    @student_id  INT
)
RETURNS TABLE
AS
RETURN
    SELECT
        se.SessionID                        AS session_id,
        c.CourseName                        AS course_name,
        u.FirstName + ' ' + u.LastName      AS tutor_name,
        se.ScheduledStartTime               AS scheduled_start_time,
        se.Duration                         AS duration,
        se.SessionType                      AS session_type,
        se.[Status]                         AS session_status,
        a.AttendanceStatus                  AS attendance_status,
        a.Feedback                          AS feedback,
        r.Rating                            AS rating,
        r.Comments                          AS review_comments,
        CAST(CASE WHEN se.[Status] = 'Completed' AND a.AttendanceStatus = 'Attended'
                  THEN 1 ELSE 0 END AS BIT) AS can_review,
        CAST(CASE WHEN se.[Status] = 'Completed' AND a.AttendanceStatus = 'Attended'
                   AND r.ReviewID IS NULL
                  THEN 1 ELSE 0 END AS BIT) AS waiting_for_review
    FROM Attends AS a
    JOIN [Session]   AS se ON se.SessionID = a.SessionID
    JOIN Course      AS c  ON c.CourseID   = se.CourseID
    JOIN [User]      AS u  ON u.UserID     = COALESCE(se.CoverTutorID, se.OwnerTutorID)
    LEFT JOIN Review AS r  ON r.StudentID  = a.StudentID AND r.SessionID = a.SessionID
    WHERE a.StudentID = @student_id
      AND (se.[Status] <> 'Scheduled' OR se.ScheduledStartTime <= GETDATE());
GO

CREATE OR ALTER FUNCTION dbo.h_MyUpcomingBookings
(
    @student_id  INT
)
RETURNS TABLE
AS
RETURN
    SELECT
        m.session_id,
        se.CourseID                         AS course_id,
        m.course_name,
        m.tutor_name,
        m.scheduled_start_time,
        m.duration,
        m.session_type,
        m.price,
        dbo.helper_OutstandingPayment(w.WalletID, m.session_id)      AS refund_amount,
        DATEDIFF(MINUTE, GETDATE(), m.scheduled_start_time)          AS minutes_left,
        CAST(CASE WHEN m.scheduled_start_time >= DATEADD(HOUR, 24, GETDATE())
                  THEN 1 ELSE 0 END AS BIT)                          AS can_cancel
    FROM dbo.My_Upcoming_Sessions(@student_id) AS m
    JOIN [Session] AS se ON se.SessionID = m.session_id
    JOIN Wallet    AS w  ON w.StudentID  = @student_id;
GO

CREATE OR ALTER FUNCTION dbo.h_BookableSessions
(
    @student_id  INT
)
RETURNS TABLE
AS
RETURN
    SELECT
        us.session_id,
        se.CourseID                                             AS course_id,
        us.course_name,
        COALESCE(se.CoverTutorID, se.OwnerTutorID)              AS tutor_id,
        us.tutor_name,
        us.scheduled_start_time,
        us.duration,
        us.session_type,
        us.max_capacity,
        us.seats_left,
        CAST(ROUND(te.HourlyRate * us.duration / 60.0, 2) AS DECIMAL(10,2)) AS price,
        CAST(CASE WHEN EXISTS (SELECT 1 FROM Enrolls AS e
                               WHERE e.StudentID = @student_id
                                 AND e.CourseID  = se.CourseID
                                 AND e.[Status]  = 'Active')
                  THEN 1 ELSE 0 END AS BIT)                     AS is_enrolled,
        CAST(CASE WHEN EXISTS (SELECT 1 FROM Attends AS a
                               WHERE a.StudentID = @student_id
                                 AND a.SessionID = us.session_id)
                  THEN 1 ELSE 0 END AS BIT)                     AS already_booked
    FROM UpcomingSessions AS us
    JOIN [Session] AS se ON se.SessionID = us.session_id
    LEFT JOIN Teaches AS te ON te.TutorID  = COALESCE(se.CoverTutorID, se.OwnerTutorID)
                           AND te.CourseID = se.CourseID;
GO

CREATE OR ALTER FUNCTION dbo.h_MyLearningDetails
(
    @student_id  INT
)
RETURNS TABLE
AS
RETURN
    SELECT
        m.course_id,
        m.course_name,
        m.enrollment_status,
        m.progress_percentage,
        m.sessions_attended,
        m.hours_learned,
        e.EnrollmentDate                    AS enrollment_date,
        p.days_enrolled,
        CASE WHEN m.enrollment_status = 'Active' AND p.days_left <= 1825
             THEN DATEADD(DAY, CAST(p.days_left AS INT), CAST(GETDATE() AS DATE))
        END                                 AS estimated_finish_date
    FROM dbo.My_Learning_Summary(@student_id) AS m
    JOIN Enrolls AS e ON e.StudentID = @student_id AND e.CourseID = m.course_id
    CROSS APPLY (
        SELECT DATEDIFF(DAY, e.EnrollmentDate, CAST(GETDATE() AS DATE)) AS days_enrolled,
               CEILING(CASE WHEN DATEDIFF(DAY, e.EnrollmentDate, CAST(GETDATE() AS DATE)) < 1 THEN 1
                            ELSE DATEDIFF(DAY, e.EnrollmentDate, CAST(GETDATE() AS DATE)) END
                       * (100.0 - m.progress_percentage)
                       / NULLIF(m.progress_percentage, 0))                AS days_left
    ) AS p;
GO

CREATE OR ALTER FUNCTION dbo.h_MyStudents
(
    @tutor_id  INT
)
RETURNS TABLE
AS
RETURN
    SELECT
        a.StudentID                         AS student_id,
        u.FirstName + ' ' + u.LastName      AS student_name,
        se.CourseID                         AS course_id,
        c.CourseName                        AS course_name,
        e.ProgressPercentage                AS progress_percentage,
        e.[Status]                          AS enrollment_status,
        COUNT(*)                            AS sessions_with_me,
        MAX(se.ScheduledStartTime)          AS last_session
    FROM [Session] AS se
    JOIN Attends AS a ON a.SessionID = se.SessionID AND a.AttendanceStatus = 'Attended'
    JOIN [User]  AS u ON u.UserID    = a.StudentID
    JOIN Course  AS c ON c.CourseID  = se.CourseID
    JOIN Enrolls AS e ON e.StudentID = a.StudentID AND e.CourseID = se.CourseID
    WHERE se.[Status] = 'Completed'
      AND COALESCE(se.CoverTutorID, se.OwnerTutorID) = @tutor_id
    GROUP BY a.StudentID, u.FirstName, u.LastName, se.CourseID, c.CourseName,
             e.ProgressPercentage, e.[Status];
GO

PRINT 'All helpers are installed.';
GO

GO

/* The admin is a staff member who is both a Team Lead and a Support Agent, so every
   staff procedure accepts them, plus a row in dbo.h_Admin (created at the top of this file). */

CREATE OR ALTER FUNCTION dbo.h_IsAdmin (@user_id INT)
RETURNS BIT
AS
BEGIN
    RETURN CASE WHEN EXISTS (
        SELECT 1 FROM dbo.h_Admin AS a
        JOIN [User] AS u ON u.UserID = a.UserID
        WHERE a.UserID = @user_id AND u.AccountStatus = 'Active') THEN 1 ELSE 0 END;
END;
GO

/* Same as the base versions, but the admin only gets new disputes when nobody else can. */
CREATE OR ALTER FUNCTION helper_LeastBusyTeamLead ()
RETURNS INT
AS
BEGIN
    DECLARE @id INT;
    SELECT TOP 1 @id = tl.UserID
    FROM TeamLead AS tl
    JOIN [User] AS u ON u.UserID = tl.UserID
    WHERE u.AccountStatus = 'Active'
    ORDER BY CASE WHEN tl.UserID IN (SELECT UserID FROM dbo.h_Admin) THEN 1 ELSE 0 END,
             (SELECT COUNT(*) FROM Dispute AS d
              WHERE d.EscalatedToTeamLeadID = tl.UserID AND d.[Status] = 'Escalated'),
             tl.UserID;
    RETURN @id;
END;
GO

CREATE OR ALTER FUNCTION helper_LeastBusySupportAgent ()
RETURNS INT
AS
BEGIN
    DECLARE @id INT;
    SELECT TOP 1 @id = sa.UserID
    FROM SupportAgent AS sa
    JOIN [User] AS u ON u.UserID = sa.UserID
    WHERE u.AccountStatus = 'Active'
    ORDER BY CASE WHEN sa.UserID IN (SELECT UserID FROM dbo.h_Admin) THEN 1 ELSE 0 END,
             (SELECT COUNT(*) FROM Dispute AS d
              WHERE d.HandledByAgentID = sa.UserID AND d.[Status] = 'Open'),
             sa.UserID;
    RETURN @id;
END;
GO

CREATE OR ALTER FUNCTION dbo.h_AdminUsers ()
RETURNS TABLE
AS
RETURN
    SELECT
        u.UserID                        AS user_id,
        u.FirstName + ' ' + u.LastName  AS full_name,
        u.Username                      AS username,
        u.Email                         AS email,
        u.AccountStatus                 AS account_status,
        u.RegistrationDate              AS registration_date,
        CASE WHEN a.UserID  IS NOT NULL THEN 'Admin'
             WHEN tl.UserID IS NOT NULL THEN 'Team Lead'
             WHEN sa.UserID IS NOT NULL THEN 'Support Agent'
             WHEN s.UserID IS NOT NULL AND t.UserID IS NOT NULL THEN 'Peer Tutor'
             WHEN t.UserID  IS NOT NULL THEN 'Tutor'
             WHEN s.UserID  IS NOT NULL THEN 'Student'
             ELSE 'No role' END         AS role,
        (SELECT COUNT(*) FROM [Session] AS se WHERE se.OwnerTutorID = u.UserID) AS sessions_owned,
        (SELECT COUNT(*) FROM Attends AS at WHERE at.StudentID = u.UserID)      AS bookings,
        (SELECT COUNT(*) FROM [Transaction] AS tr
         JOIN Wallet AS w ON w.WalletID = tr.WalletID WHERE w.StudentID = u.UserID) AS wallet_transactions
    FROM [User] AS u
    LEFT JOIN dbo.h_Admin   AS a  ON a.UserID  = u.UserID
    LEFT JOIN TeamLead      AS tl ON tl.UserID = u.UserID
    LEFT JOIN SupportAgent  AS sa ON sa.UserID = u.UserID
    LEFT JOIN Student       AS s  ON s.UserID  = u.UserID
    LEFT JOIN Tutor         AS t  ON t.UserID  = u.UserID;
GO

/* Profile pictures. The image file lives in App_Data/avatars; this table only remembers its name.
   No foreign keys, like the other helper tables. */
IF OBJECT_ID('dbo.h_ProfilePicture', 'U') IS NULL
    CREATE TABLE dbo.h_ProfilePicture (
        UserID      INT          NOT NULL PRIMARY KEY,
        FileName    VARCHAR(100) NOT NULL,
        UploadedAt  DATETIME     NOT NULL DEFAULT GETDATE()
    );
GO

CREATE OR ALTER PROCEDURE dbo.h_SetProfilePicture
    @user_id    INT,
    @file_name  VARCHAR(100),
    @old_file   VARCHAR(100) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM [User] WHERE UserID = @user_id)
        THROW 59201, 'This user does not exist.', 1;
    IF NULLIF(LTRIM(RTRIM(@file_name)), '') IS NULL
        THROW 59202, 'A file name is required.', 1;

    SELECT @old_file = FileName FROM dbo.h_ProfilePicture WHERE UserID = @user_id;

    UPDATE dbo.h_ProfilePicture SET FileName = @file_name, UploadedAt = GETDATE() WHERE UserID = @user_id;
    IF @@ROWCOUNT = 0
        INSERT INTO dbo.h_ProfilePicture (UserID, FileName) VALUES (@user_id, @file_name);
END;
GO

CREATE OR ALTER PROCEDURE dbo.h_RemoveProfilePicture
    @user_id   INT,
    @old_file  VARCHAR(100) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT @old_file = FileName FROM dbo.h_ProfilePicture WHERE UserID = @user_id;
    IF @old_file IS NULL
        THROW 59203, 'There is no profile picture to remove.', 1;
    DELETE FROM dbo.h_ProfilePicture WHERE UserID = @user_id;
END;
GO

/* Deletes a user and everything that only makes sense with them: a tutor's sessions
   (with their bookings, payments and refunds), a student's wallet, bookings and reviews,
   and disputes and documents they raised. Payments and refunds of a deleted session go
   together, so other students' balances stay correct. Work a deleted staff member was
   assigned (disputes, verified documents, time-off decisions) moves to the admin. */
CREATE OR ALTER PROCEDURE dbo.h_Admin_DeleteUser
    @admin_id INT,
    @user_id  INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF dbo.h_IsAdmin(@admin_id) = 0
        THROW 59101, 'Only the admin can delete users.', 1;
    IF NOT EXISTS (SELECT 1 FROM [User] WHERE UserID = @user_id)
        THROW 59102, 'This user does not exist.', 1;
    IF EXISTS (SELECT 1 FROM dbo.h_Admin WHERE UserID = @user_id)
        THROW 59103, 'The admin account cannot be deleted.', 1;

    DECLARE @sessions   TABLE (SessionID INT PRIMARY KEY);
    DECLARE @tx         TABLE (TransactionID INT PRIMARY KEY);
    DECLARE @disputes   TABLE (DisputeID INT PRIMARY KEY);
    DECLARE @wallet INT = (SELECT WalletID FROM Wallet WHERE StudentID = @user_id);

    BEGIN TRANSACTION;

        INSERT INTO @sessions SELECT SessionID FROM [Session] WHERE OwnerTutorID = @user_id;

        UPDATE [Session] SET CoverTutorID = NULL WHERE CoverTutorID = @user_id;

        INSERT INTO @tx
        SELECT TransactionID FROM [Transaction]
        WHERE SessionID IN (SELECT SessionID FROM @sessions)
           OR (@wallet IS NOT NULL AND WalletID = @wallet);

        INSERT INTO @disputes
        SELECT DisputeID FROM Dispute
        WHERE RaisedByUserID = @user_id
           OR SessionID IN (SELECT SessionID FROM @sessions)
           OR TransactionID IN (SELECT TransactionID FROM @tx);

        DELETE FROM Document
        WHERE DisputeID IN (SELECT DisputeID FROM @disputes) OR UploadedByUserID = @user_id;
        DELETE FROM Dispute WHERE DisputeID IN (SELECT DisputeID FROM @disputes);

        UPDATE Dispute  SET HandledByAgentID = @admin_id      WHERE HandledByAgentID = @user_id;
        UPDATE Dispute  SET EscalatedToTeamLeadID = @admin_id WHERE EscalatedToTeamLeadID = @user_id;
        UPDATE Document SET VerifiedByAgentID = @admin_id     WHERE VerifiedByAgentID = @user_id;
        UPDATE TimeOffRequest SET ApprovedByTeamLeadID = @admin_id WHERE ApprovedByTeamLeadID = @user_id;
        UPDATE dbo.h_AgentTeamLead SET TeamLeadID = @admin_id WHERE TeamLeadID = @user_id;

        DELETE FROM Review  WHERE StudentID = @user_id OR SessionID IN (SELECT SessionID FROM @sessions);
        DELETE FROM Attends WHERE StudentID = @user_id OR SessionID IN (SELECT SessionID FROM @sessions);
        DELETE FROM [Transaction] WHERE TransactionID IN (SELECT TransactionID FROM @tx);
        DELETE FROM [Session] WHERE SessionID IN (SELECT SessionID FROM @sessions);

        DELETE FROM Wallet           WHERE StudentID = @user_id;
        DELETE FROM Enrolls          WHERE StudentID = @user_id;
        DELETE FROM Teaches          WHERE TutorID   = @user_id;
        DELETE FROM AvailabilitySlot WHERE TutorID   = @user_id;
        DELETE FROM TimeOffRequest   WHERE TutorID   = @user_id;
        DELETE FROM dbo.h_AgentTeamLead WHERE AgentID = @user_id;

        DELETE FROM Student      WHERE UserID = @user_id;
        DELETE FROM Tutor        WHERE UserID = @user_id;
        DELETE FROM SupportAgent WHERE UserID = @user_id;
        DELETE FROM TeamLead     WHERE UserID = @user_id;
        DELETE FROM Staff        WHERE UserID = @user_id;
        DELETE FROM UserPhone    WHERE UserID = @user_id;
        DELETE FROM dbo.h_ProfilePicture WHERE UserID = @user_id;
        DELETE FROM [User]       WHERE UserID = @user_id;

    COMMIT TRANSACTION;
END;
GO

PRINT 'Admin helpers are installed.';
GO

USE MintorDB;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF EXISTS (SELECT 1 FROM [User])
BEGIN
    PRINT 'The database already has users, so no test data was added.';
    RETURN;
END;

DECLARE @pw VARCHAR(30) = 'Test123';
DECLARE @lead INT, @agent INT, @omar INT, @nour INT, @sara INT, @youssef INT, @mona INT;
DECLARE @algebra INT, @physics INT, @coding INT, @doc INT;
DECLARE @s_past1 INT, @s_past2 INT, @s_future INT, @s_mona INT;
DECLARE @today DATE = CAST(GETDATE() AS DATE);
DECLARE @tomorrow DATETIME = DATEADD(DAY, 1, CAST(@today AS DATETIME));

INSERT INTO [User] (FirstName, LastName, Email, Address, DateOfBirth, Username, [Password],
                    [Rank], AccountStatus, RegistrationDate, PreferredLanguage)
VALUES ('Laila', 'Mansour', 'laila@mintor.test', 'Cairo', '1988-04-12', 'lead.laila', @pw,
        2, 'Active', @today, 'English');
SET @lead = SCOPE_IDENTITY();
INSERT INTO Staff (UserID) VALUES (@lead);
INSERT INTO TeamLead (UserID) VALUES (@lead);
INSERT INTO UserPhone (UserID, PhoneNumber) VALUES (@lead, '01000000001');

EXEC Create_Staff 'Karim', 'Fathy', 'agent.karim', @pw, 'karim@mintor.test', '01000000002',
     'Giza', '1995-09-30', 'Arabic', 'Support Agent', @lead;
SET @agent = (SELECT UserID FROM [User] WHERE Username = 'agent.karim');
EXEC h_SetAgentTeamLead @agent, @lead;

EXEC Add_Course 'Algebra I', 'Mathematics', 'Equations, functions and graphs.', 'English', @lead;
EXEC Add_Course 'Physics Basics', 'Science', 'Motion, forces and energy.', 'English', @lead;
EXEC Add_Course 'Intro to Programming', 'Computer Science', 'Variables, loops and functions in Python.', 'English', @lead;
SET @algebra = (SELECT CourseID FROM Course WHERE CourseName = 'Algebra I');
SET @physics = (SELECT CourseID FROM Course WHERE CourseName = 'Physics Basics');
SET @coding  = (SELECT CourseID FROM Course WHERE CourseName = 'Intro to Programming');

EXEC Tutor_Register 'Omar', 'Ali', 'tutor.omar', @pw, 'omar@mintor.test', '01100000001',
     'Alexandria', '1990-01-20', 'English', 6, 200.00;
EXEC Tutor_Register 'Nour', 'Adel', 'tutor.nour', @pw, 'nour@mintor.test', '01100000002',
     'Cairo', '1998-07-05', 'Arabic', 1, 120.00;
SET @omar = (SELECT UserID FROM [User] WHERE Username = 'tutor.omar');
SET @nour = (SELECT UserID FROM [User] WHERE Username = 'tutor.nour');

EXEC Upload_Document @omar, 'Tutor Certification', 'Teaching certificate', 'omar_cert.pdf',
     'uploads/omar_cert.pdf', 120000;
SET @doc = (SELECT MAX(DocumentID) FROM Document WHERE UploadedByUserID = @omar);
EXEC Verify_Document @doc, @agent, 'Verified';

EXEC Submit_Assessment @omar, @algebra, 90;
EXEC Request_To_Teach  @omar, @algebra, 200.00;
EXEC Review_Teaching_Request @omar, @algebra, @agent, 'Approved';
EXEC Submit_Assessment @omar, @physics, 75;
EXEC Request_To_Teach  @omar, @physics, 180.00;
EXEC Review_Teaching_Request @omar, @physics, @agent, 'Approved';
EXEC Upload_Document @nour, 'Government ID', 'National ID', 'nour_id.jpg', 'uploads/nour_id.jpg', 80000;

EXEC Add_Availability_Slot @omar, 'Monday',    '08:00', '22:00';
EXEC Add_Availability_Slot @omar, 'Tuesday',   '08:00', '22:00';
EXEC Add_Availability_Slot @omar, 'Wednesday', '08:00', '22:00';
EXEC Add_Availability_Slot @omar, 'Thursday',  '08:00', '22:00';
EXEC Add_Availability_Slot @omar, 'Friday',    '08:00', '22:00';
EXEC Add_Availability_Slot @omar, 'Saturday',  '08:00', '22:00';
EXEC Add_Availability_Slot @omar, 'Sunday',    '08:00', '22:00';

EXEC Student_Register 'Sara', 'Hassan', 'student.sara', @pw, 'sara@mintor.test', '01200000001',
     'Cairo', '2007-03-14', 'English', 'Grade 12', 'Mathematics';
EXEC Student_Register 'Youssef', 'Samir', 'student.youssef', @pw, 'youssef@mintor.test', '01200000002',
     'Giza', '2008-11-02', 'Arabic', 'Grade 11', 'Physics';
EXEC Student_Register 'Mona', 'Tarek', 'student.mona', @pw, 'mona@mintor.test', '01200000003',
     'Cairo', '2004-06-21', 'English', 'University year 2', 'Mathematics';
SET @sara    = (SELECT UserID FROM [User] WHERE Username = 'student.sara');
SET @youssef = (SELECT UserID FROM [User] WHERE Username = 'student.youssef');
SET @mona    = (SELECT UserID FROM [User] WHERE Username = 'student.mona');

EXEC Top_Up_Wallet @sara, 500.00;
EXEC Top_Up_Wallet @sara, 250.00;
EXEC Top_Up_Wallet @youssef, 300.00;
EXEC Top_Up_Wallet @mona, 400.00;

EXEC Enroll_In_Course @sara, @algebra;
EXEC Enroll_In_Course @sara, @physics;
EXEC Enroll_In_Course @youssef, @physics;
EXEC Enroll_In_Course @mona, @algebra;

-- EXEC can't take expressions, so the start times go into variables first.
DECLARE @t1 DATETIME = DATEADD(HOUR, 10, @tomorrow),
        @t2 DATETIME = DATEADD(HOUR, 12, @tomorrow),
        @t3 DATETIME = DATEADD(HOUR, 16, @tomorrow);

EXEC Create_Session @omar, @algebra, @t1, 60, 'One-on-One', 1;
SET @s_past1 = (SELECT MAX(SessionID) FROM [Session]);
EXEC Book_Session @sara, @s_past1;

EXEC Create_Session @omar, @physics, @t2, 90, 'Group', 5;
SET @s_past2 = (SELECT MAX(SessionID) FROM [Session]);
EXEC Book_Session @sara, @s_past2;
EXEC Book_Session @youssef, @s_past2;

EXEC Create_Session @omar, @algebra, @t3, 60, 'One-on-One', 1;
SET @s_mona = (SELECT MAX(SessionID) FROM [Session]);
EXEC Book_Session @mona, @s_mona;

-- Move the three sessions into the past (the only shortcut in this file).
UPDATE [Session] SET ScheduledStartTime = DATEADD(DAY, -11, ScheduledStartTime) WHERE SessionID = @s_past1;
UPDATE [Session] SET ScheduledStartTime = DATEADD(DAY, -6,  ScheduledStartTime) WHERE SessionID = @s_past2;
UPDATE [Session] SET ScheduledStartTime = DATEADD(DAY, -4,  ScheduledStartTime) WHERE SessionID = @s_mona;
UPDATE [Transaction] SET TransactionDate = DATEADD(DAY, -2, se.ScheduledStartTime)
FROM [Transaction] JOIN [Session] AS se ON se.SessionID = [Transaction].SessionID;
UPDATE [Transaction] SET TransactionDate = DATEADD(DAY, -20, TransactionDate) WHERE TransactionType = 'Top-Up';

EXEC Mark_Attendance @s_past1, @omar, @sara, 'Attended';
EXEC Complete_Session @s_past1, @omar;
EXEC Submit_Review @sara, @s_past1, 5, 'Very clear explanations.';

EXEC Mark_Attendance @s_past2, @omar, @sara, 'Attended';
EXEC Mark_Attendance @s_past2, @omar, @youssef, 'Attended';
EXEC Complete_Session @s_past2, @omar;
EXEC Submit_Review @sara, @s_past2, 4, 'Good, a bit fast.';
EXEC Submit_Review @youssef, @s_past2, 5, 'Loved the examples.';

EXEC Mark_Attendance @s_mona, @omar, @mona, 'Attended';
EXEC Complete_Session @s_mona, @omar;
EXEC Submit_Review @mona, @s_mona, 3, NULL;
EXEC Update_Enrollment_Progress @omar, @mona, @algebra, 100;

EXEC Apply_As_Peer_Tutor @mona, @algebra, 90.00;
EXEC Submit_Assessment @mona, @algebra, 85;
EXEC Review_Teaching_Request @mona, @algebra, @agent, 'Approved';

DECLARE @future DATETIME = DATEADD(HOUR, 16, DATEADD(DAY, 3, CAST(@today AS DATETIME)));
EXEC Create_Session @omar, @algebra, @future, 60, 'Group', 6;
SET @s_future = (SELECT MAX(SessionID) FROM [Session]);
EXEC Book_Session @sara, @s_future;


EXEC Add_Availability_Slot @mona, 'Monday',    '08:00', '22:00';
EXEC Add_Availability_Slot @mona, 'Tuesday',   '08:00', '22:00';
EXEC Add_Availability_Slot @mona, 'Wednesday', '08:00', '22:00';
EXEC Add_Availability_Slot @mona, 'Thursday',  '08:00', '22:00';
EXEC Add_Availability_Slot @mona, 'Friday',    '08:00', '22:00';
EXEC Add_Availability_Slot @mona, 'Saturday',  '08:00', '22:00';
EXEC Add_Availability_Slot @mona, 'Sunday',    '08:00', '22:00';

EXEC Submit_Assessment @nour, @coding, 70;
EXEC Request_To_Teach  @nour, @coding, 120.00;
EXEC Upload_Document @nour, 'Tutor Certification', 'Teaching diploma', 'nour_certificate.pdf', 'seed/nour_certificate.pdf', 1200;
UPDATE Document SET StorageLocation = 'seed/nour_id.pdf', [FileName] = 'nour_id.pdf' WHERE StorageLocation = 'uploads/nour_id.jpg';
UPDATE Document SET StorageLocation = 'seed/omar_cert.pdf' WHERE StorageLocation = 'uploads/omar_cert.pdf';

DECLARE @pay INT = (SELECT TOP 1 t.TransactionID FROM [Transaction] AS t JOIN Wallet AS w ON w.WalletID = t.WalletID
                    WHERE w.StudentID = @sara AND t.SessionID = @s_past1 AND t.TransactionType = 'Session Payment');
EXEC Raise_Dispute @sara, 'Quality', 'The tutor joined 20 minutes late and the session was cut short.', @s_past1, @pay;

DECLARE @off DATE = CAST(@future AS DATE);
EXEC Submit_Time_Off_Request @omar, @off, @off, 'Family event';

PRINT 'Seed data loaded. Log in with any username above and the password Test123.';
GO

GO

USE MintorDB;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;

-- Creates the one admin account if there is none yet. Log in as Staff with admin / Admin123.
IF NOT EXISTS (SELECT 1 FROM dbo.h_Admin)
BEGIN
    IF EXISTS (SELECT 1 FROM [User] WHERE Username = 'admin'
               AND UserID NOT IN (SELECT UserID FROM Staff))
    BEGIN
        PRINT 'The username admin belongs to a student or tutor, so no admin account was created.';
        RETURN;
    END;

    BEGIN TRANSACTION;
        IF NOT EXISTS (SELECT 1 FROM [User] WHERE Username = 'admin')
            INSERT INTO [User] (FirstName, LastName, Email, Username, [Password], [Rank], AccountStatus, RegistrationDate, PreferredLanguage)
            VALUES ('Site', 'Admin', 'admin@mintor.test', 'admin', 'Admin123', 1, 'Active', CAST(GETDATE() AS DATE), 'English');

        DECLARE @admin INT = (SELECT UserID FROM [User] WHERE Username = 'admin');

        IF NOT EXISTS (SELECT 1 FROM Staff WHERE UserID = @admin)        INSERT INTO Staff (UserID) VALUES (@admin);
        IF NOT EXISTS (SELECT 1 FROM TeamLead WHERE UserID = @admin)     INSERT INTO TeamLead (UserID) VALUES (@admin);
        IF NOT EXISTS (SELECT 1 FROM SupportAgent WHERE UserID = @admin) INSERT INTO SupportAgent (UserID) VALUES (@admin);
        INSERT INTO dbo.h_Admin (UserID) VALUES (@admin);
    COMMIT TRANSACTION;

    PRINT 'Admin account created: log in as Staff with admin / Admin123.';
END;
GO
