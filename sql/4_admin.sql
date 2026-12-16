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
