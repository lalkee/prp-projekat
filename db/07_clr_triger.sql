USE NekretninaDB;
GO

-----------------------------------------------------------------------------------------
-- SKRIPTA ZA IMPLEMENTACIJU CLR TRIGERA
-----------------------------------------------------------------------------------------

-- 1. Kreiranje tabele za istoriju cena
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

-- 2. Omogućavanje CLR na serveru (zahteva sysadmin privilegije)
EXEC sp_configure 'clr enabled', 1;
RECONFIGURE;
GO

-- 3. Postavljanje baze u TRUSTWORTHY mode
-- Neophodno za uvoz nesigniranih CLR assemblija
ALTER DATABASE NekretninaDB SET TRUSTWORTHY ON;
GO

-- 4. Kreiranje Assembly-a
-- !!! VAŽNO: ZAMENITE PUTANJU DO VAŠEG .dll FAJLA ISPOD !!!
-- Primer: 'C:\Projekti\ClrTriggers\bin\Debug\net48\ClrTriggers.dll'
CREATE ASSEMBLY [ClrTriggers]
FROM '/opt/triggers/ClrTriggers.dll'
WITH PERMISSION_SET = SAFE;
GO

-- 5. Registracija trigera
-- Povezuje SQL triger sa metodom u C# klasi
CREATE TRIGGER trg_UpdateCena_CLR
ON impl.tblOglas
FOR UPDATE
AS EXTERNAL NAME [ClrTriggers].[Trigeri].[UpdateCenaTrigger];
GO

-- 1. Proveri stanje pre
SELECT * FROM impl.tblOglas;

-- 2. Izvrši promenu cene
UPDATE impl.tblOglas SET Cena = Cena + 100 WHERE Id = 1;

-- 3. Proveri da li se podatak pojavio u istoriji
SELECT * FROM impl.tblHistorijaCena;
