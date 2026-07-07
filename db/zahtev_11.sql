USE NekretninaDB;
GO

CREATE PROCEDURE spec.upr_UvozOglasaXML
    @xmlData XML
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @idoc INT;
    
    BEGIN TRY
        EXEC sp_xml_preparedocument @idoc OUTPUT, @xmlData;

        INSERT INTO impl.tblOglas (Cena, DatumObjave, Aktivan, IdNekretnine)
        SELECT Cena, Datum, 1, IdNekretnine
        FROM OPENXML (@idoc, '/Oglasi/Oglas', 1)
        WITH (
            Cena DECIMAL(12,2) '@Cena',
            Datum DATE '@Datum',
            IdNekretnine INT '@IdNekretnine'
        );

        EXEC sp_xml_removedocument @idoc;
    END TRY
    BEGIN CATCH
        IF @idoc IS NOT NULL
            EXEC sp_xml_removedocument @idoc;
        THROW;
    END CATCH
END;
GO
