USE NekretninaDB;
GO

-----------------------------------------------------------------------------------------
--                                       AGENT                                         --
-----------------------------------------------------------------------------------------


-- Pogled za oglase ostaje pogled jer ne zahteva enkripciju/dekripciju
CREATE VIEW api_agent.VwOglas
AS
SELECT [Adresa], [Cena], [Tip], [Ime vlasnika], [Aktivan]
FROM spec.vw_OGLAS;
GO

-- ZAMENJENO: Umesto pogleda, kreira se procedura koja bezbedno otvara i zatvara ključ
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
        -- ISPRAVLJENO: Provera preko key_guid i funkcije KEY_GUID()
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
    @idNekretnine BIGINT  -- Izmenjeno u BIGINT prema rečniku podataka
AS
BEGIN
    SET NOCOUNT ON;
    EXEC spec.upr_PostaviOglas @Cena = @cena, @DatumObjave = @datumObjave, @Aktivan = @aktivan, @IdNekretnine = @idNekretnine;
END;
GO

CREATE PROCEDURE api_agent.DeaktivirajOglas
    @idOglasa BIGINT  -- Izmenjeno u BIGINT prema rečniku podataka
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

-- Klijent ne vidi JMBG, pa ovde nema dekripcije i entitet može ostati čist VIEW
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

-----------------------------------------------------------------------------------------
--                                 ULOGE I PRIVILEGIJE                                 --
-----------------------------------------------------------------------------------------

-- Kreiranje aplikativnih uloga (ukoliko već ne postoje)
CREATE APPLICATION ROLE DataProviderAGENT WITH PASSWORD = 'AgentSifra123!';
CREATE APPLICATION ROLE DataProviderKLIJENT WITH PASSWORD = 'KlijentSifra123!';
GO

-- 1. Prava za Agenta na šemu i procedure
GRANT SELECT, EXECUTE ON SCHEMA::api_agent TO DataProviderAGENT;

-- 2. Prava na kriptografske objekte (Rešenje za aplikativnu ulogu)
-- Dodeljivanjem CONTROL prava nad sertifikatom aplikativnoj ulozi, omogućavate joj 
-- da ga koristi za dekripciju unutar izvršnog konteksta uloge.
GRANT CONTROL ON CERTIFICATE::CertVlasnikJMBG TO DataProviderAGENT;
GRANT VIEW DEFINITION ON SYMMETRIC KEY::SymKeyVlasnikJMBG TO DataProviderAGENT;
GO

-- 3. Prava za Klijenta
GRANT SELECT ON SCHEMA::api_klijent TO DataProviderKLIJENT;
GO