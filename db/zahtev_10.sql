USE NekretninaDB;
GO

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'tblHistorijaCena' AND schema_id = SCHEMA_ID('impl'))
BEGIN
    CREATE TABLE impl.tblHistorijaCena (
        Id INT IDENTITY(1,1) PRIMARY KEY,
        IdOglasa INT NOT NULL,
        StaraCena DECIMAL(12,2),
        NovaCena DECIMAL(12,2),
        VremeIzmene DATETIME DEFAULT GETDATE()
    );
END
GO

EXEC sp_configure 'clr enabled', 1;
RECONFIGURE;
GO

ALTER DATABASE NekretninaDB SET TRUSTWORTHY ON;
GO

-- !!! VAŽNO: ZAMENITE PUTANJU DO VAŠEG .dll FAJLA ISPOD !!!
CREATE ASSEMBLY [ClrTriggers]
FROM '/opt/triggers/ClrTriggers.dll'
WITH PERMISSION_SET = SAFE;
GO

CREATE TRIGGER trg_UpdateCena_CLR
ON impl.tblOglas
FOR UPDATE
AS EXTERNAL NAME [ClrTriggers].[Trigeri].[UpdateCenaTrigger];
GO
