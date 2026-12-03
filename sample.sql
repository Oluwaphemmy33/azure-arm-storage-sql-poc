IF OBJECT_ID('dbo.LabItems','U') IS NULL CREATE TABLE dbo.LabItems (Id int PRIMARY KEY, Name nvarchar(100));
IF NOT EXISTS (SELECT 1 FROM dbo.LabItems WHERE Id=1) INSERT INTO dbo.LabItems VALUES (1,'ARM lab');
SELECT * FROM dbo.LabItems;
