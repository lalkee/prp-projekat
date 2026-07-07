USE NekretninaDB;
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
            ENCRYPTBYKEY(KEY_GUID('SymKeyVlasnikJMBG'), @JMBG_Clean),
            @Telefon
        );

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
