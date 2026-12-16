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
