-- Deletes the whole database and all its data. Run it only when you really want to start from zero.
USE master;
GO
IF DB_ID('MintorDB') IS NOT NULL
BEGIN
    ALTER DATABASE MintorDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE MintorDB;
    PRINT 'The old database was deleted.';
END;
GO
