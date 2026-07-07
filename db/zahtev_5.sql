USE NekretninaDB;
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

-----------------------------------------------------------------------------------------
--                                       AGENT                                         --
-----------------------------------------------------------------------------------------

CREATE VIEW api_agent.VwOglas
AS
SELECT [Adresa], [Cena], [Tip], [Ime vlasnika], [Aktivan]
FROM spec.vw_OGLAS;
GO

CREATE PROCEDURE api_agent.UprNekretnineZaAgenta
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        OPEN SYMMETRIC KEY SymKeyVlasnikJMBG 
        DECRYPTION BY CERTIFICATE CertVlasnikJMBG;

        SELECT [NekretninaId], [Adresa], [Povrsina], [TipNekretnine], [Ime vlasnika], [Prezime vlasnika], [JMBG], [Telefon]
        FROM spec.vw_NEKRETNINA;

        CLOSE SYMMETRIC KEY SymKeyVlasnikJMBG;
    END TRY
    BEGIN CATCH
        IF EXISTS (SELECT 1 FROM sys.openkeys WHERE key_guid = KEY_GUID('SymKeyVlasnikJMBG'))
        BEGIN
            CLOSE SYMMETRIC KEY SymKeyVlasnikJMBG;
        END;
        THROW;
    END CATCH
END;
GO

CREATE PROCEDURE api_agent.UnesiVlasnika
    @ime NVARCHAR(100),
    @prezime NVARCHAR(100),
    @jmbgClean NVARCHAR(13),
    @telefon NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    EXEC spec.upr_UnesiVlasnika @Ime = @ime, @Prezime = @prezime, @JMBG_Clean = @jmbgClean, @Telefon = @telefon;
END;
GO

CREATE PROCEDURE api_agent.PostaviOglas
    @cena DECIMAL(12,2),
    @datumObjave DATE,
    @aktivan BIT,
    @idNekretnine BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    EXEC spec.upr_PostaviOglas @Cena = @cena, @DatumObjave = @datumObjave, @Aktivan = @aktivan, @IdNekretnine = @idNekretnine;
END;
GO

CREATE PROCEDURE api_agent.DeaktivirajOglas
    @idOglasa BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    EXEC spec.upr_DeaktivirajOglas @IdOglasa = @idOglasa;
END;
GO

CREATE FUNCTION api_agent.FntAktivniOglasiGrad (@grad NVARCHAR(100))
RETURNS TABLE
AS
RETURN 
(
    SELECT * FROM spec.fnt_AktivniOglasiGrad(@grad)
);
GO

-----------------------------------------------------------------------------------------
--                                      KLIJENT                                        --
-----------------------------------------------------------------------------------------

CREATE VIEW api_klijent.VwOglas
AS
SELECT [Adresa], [Cena], [Tip], [Ime vlasnika], [Aktivan]
FROM spec.vw_OGLAS;
GO

CREATE VIEW api_klijent.VwNekretnina
AS
SELECT 
    [NekretninaId], 
    [Adresa], 
    [Povrsina], 
    [TipNekretnine], 
    [Ime vlasnika], 
    [Prezime vlasnika], 
    [Telefon]
FROM spec.vw_NEKRETNINA;
GO
