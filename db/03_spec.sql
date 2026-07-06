USE NekretninaDB;
GO

CREATE MASTER KEY ENCRYPTION BY PASSWORD = 'SifraZaMasterKey123!';
GO

CREATE CERTIFICATE CertVlasnikJMBG
WITH SUBJECT = 'Sertifikat za zastitu JMBG vlasnika';
GO

CREATE SYMMETRIC KEY SymKeyVlasnikJMBG
WITH ALGORITHM = AES_256
ENCRYPTION BY CERTIFICATE CertVlasnikJMBG;
GO

CREATE PROCEDURE spec.upr_UnesiVlasnika
    @Ime NVARCHAR(100),
    @Prezime NVARCHAR(100),
    @JMBG_Clean NVARCHAR(13),
    @Telefon NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        OPEN SYMMETRIC KEY SymKeyVlasnikJMBG
        DECRYPTION BY CERTIFICATE CertVlasnikJMBG;

        INSERT INTO impl.tblVlasnik (Ime, Prezime, JMBG_Enc, Telefon)
        VALUES (
            @Ime, 
            @Prezime, 
            -- ISPRAVLJENO: Koristi se KEY_GUID umesto GUID_BY_NAME
            ENCRYPTBYKEY(KEY_GUID('SymKeyVlasnikJMBG'), @JMBG_Clean),
            @Telefon
        );

        CLOSE SYMMETRIC KEY SymKeyVlasnikJMBG;
    END TRY
    BEGIN CATCH
        -- ISPRAVLJENO: Provera otvorenog ključa preko KEY_GUID() i sys.openkeys
        IF EXISTS (SELECT 1 FROM sys.openkeys WHERE key_guid = KEY_GUID('SymKeyVlasnikJMBG'))
        BEGIN
            CLOSE SYMMETRIC KEY SymKeyVlasnikJMBG;
        END;

        THROW;
    END CATCH
END;
GO

CREATE PROCEDURE spec.upr_PostaviOglas
    @Cena DECIMAL(12,2),
    @DatumObjave DATE,
    @Aktivan BIT,
    @IdNekretnine INT
WITH ENCRYPTION
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        INSERT INTO impl.tblOglas (Cena, DatumObjave, Aktivan, IdNekretnine)
        VALUES (@Cena, @DatumObjave, @Aktivan, @IdNekretnine);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE PROCEDURE spec.upr_DeaktivirajOglas
    @IdOglasa INT
WITH ENCRYPTION
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM impl.tblOglas WHERE Id = @IdOglasa)
        BEGIN
            RAISERROR(N'Оглас са наведеним идентификатором не постоји.', 16, 1);
        END

        UPDATE impl.tblOglas
        SET Aktivan = 0
        WHERE Id = @IdOglasa;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE FUNCTION spec.fns_BrojAktivnihOglasa (@idNekretnine INT)
RETURNS INT
WITH ENCRYPTION
AS
BEGIN
    DECLARE @Broj INT;

    SELECT @Broj = COUNT(Id)
    FROM impl.tblOglas
    WHERE IdNekretnine = @idNekretnine AND Aktivan = 1;

    RETURN @Broj;
END;
GO

CREATE FUNCTION spec.fnt_AktivniOglasiGrad (@grad NVARCHAR(100))
RETURNS TABLE
WITH ENCRYPTION
AS
RETURN
(
    SELECT 
        o.Id AS OglasId,
        o.Cena,
        o.DatumObjave,
        n.Id AS NekretninaId,
        n.Adresa,
        n.Povrsina,
        n.TipNekretnine
    FROM impl.tblOglas o
    INNER JOIN impl.tblNekretnina n ON o.IdNekretnine = n.Id
    WHERE o.Aktivan = 1 AND n.Adresa LIKE '%' + @grad + '%'
);
GO

CREATE VIEW spec.vw_OGLAS
AS
SELECT 
    n.Adresa,
    o.Cena,
    n.TipNekretnine AS Tip,
    (v.Ime + N' ' + v.Prezime) AS [Ime vlasnika],
    o.Aktivan
FROM impl.tblOglas o
INNER JOIN impl.tblNekretnina n ON o.IdNekretnine = n.Id
INNER JOIN impl.tblVlasnik v ON n.IdVlasnika = v.Id;
GO


CREATE VIEW spec.vw_NEKRETNINA
AS
SELECT 
    n.Id AS NekretninaId,
    n.Adresa,
    n.Povrsina,
    n.TipNekretnine,
    v.Ime AS [Ime vlasnika],
    v.Prezime AS [Prezime vlasnika],
    CAST(DECRYPTBYKEY(v.JMBG_Enc) AS NVARCHAR(13)) AS JMBG,
    v.Telefon
FROM impl.tblNekretnina n
INNER JOIN impl.tblVlasnik v ON n.IdVlasnika = v.Id;
GO

