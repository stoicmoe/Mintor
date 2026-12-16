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
