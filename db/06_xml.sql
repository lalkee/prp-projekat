USE NekretninaDB;
GO

-----------------------------------------------------------------------------------------
-- 1. FOR XML RAW, AUTO, PATH
-----------------------------------------------------------------------------------------

-- A) FOR XML RAW
-- Rezultat: Svaki red iz rezultata upita se mapira u element <row>. 
-- Kolone postaju atributi elementa <row>. Struktura je "ravna" (nema ugnježdavanja).
SELECT 
    v.Ime + ' ' + v.Prezime AS NazivVlasnika,
    n.Adresa,
    o.Cena
FROM impl.tblVlasnik v
JOIN impl.tblNekretnina n ON v.Id = n.IdVlasnika
JOIN impl.tblOglas o ON n.Id = o.IdNekretnine
FOR XML RAW('NekretninaOglas'), ROOT('Podaci');
GO

-- B) FOR XML AUTO
-- Rezultat: XML struktura se formira automatski na osnovu redosleda tabela u JOIN-u.
-- Ugnježdavanje se dešava hijerarhijski prema tabelama.
-- Redosled u SELECT-u i JOIN-u utiče na ugnježdavanje (vlasnik -> nekretnina -> oglas).
SELECT 
    v.Ime + ' ' + v.Prezime AS NazivVlasnika,
    n.Adresa,
    o.Cena
FROM impl.tblVlasnik v
JOIN impl.tblNekretnina n ON v.Id = n.IdVlasnika
JOIN impl.tblOglas o ON n.Id = o.IdNekretnine
FOR XML AUTO, ROOT('Podaci');
GO

-- C) FOR XML PATH
-- Rezultat: Svaki red se mapira u element <row> (podrazumevano). 
-- Kolone se mapiraju u pod-elemente (podrazumevano). 
-- Omogućava fleksibilno definisanje strukture XML-a kroz XPath notaciju u aliasima kolona.
SELECT 
    v.Ime + ' ' + v.Prezime AS NazivVlasnika,
    n.Adresa,
    o.Cena
FROM impl.tblVlasnik v
JOIN impl.tblNekretnina n ON v.Id = n.IdVlasnika
JOIN impl.tblOglas o ON n.Id = o.IdNekretnine
FOR XML PATH('NekretninaOglas'), ROOT('Podaci');
GO

-----------------------------------------------------------------------------------------
-- DOKUMENTACIJA RAZLIKA:
-- FOR XML RAW: Najjednostavnija forma. Sve kolone su atributi <row> elementa. 
--              Nema hijerarhijskog ugnježdavanja.
-- FOR XML AUTO: Automatski ugnježđuje elemente na osnovu redosleda tabela u JOIN-u.
--               Rezultujuća struktura je čvrsto povezana sa strukturom upita.
-- FOR XML PATH: Najfleksibilnija forma. Omogućava da kolone postanu elementi umesto 
--               atributa i dozvoljava definisanje složene strukture koristeći XPath 
--               u aliasima kolona.
-----------------------------------------------------------------------------------------

-----------------------------------------------------------------------------------------
-- 2. FOR XML EXPLICIT
-----------------------------------------------------------------------------------------
-- Zahtev: NazivVlasnika kao atribut, Adresa kao pod-element, Cena kao atribut sa sufiksom "EUR".

SELECT 
    1 AS Tag,
    NULL AS Parent,
    (v.Ime + ' ' + v.Prezime) AS [NekretninaOglas!1!NazivVlasnika],
    n.Adresa AS [NekretninaOglas!1!Adresa!element],
    CAST(o.Cena AS NVARCHAR(50)) + ' EUR' AS [NekretninaOglas!1!Cena]
FROM impl.tblVlasnik v
JOIN impl.tblNekretnina n ON v.Id = n.IdVlasnika
JOIN impl.tblOglas o ON n.Id = o.IdNekretnine
FOR XML EXPLICIT;
GO

-----------------------------------------------------------------------------------------
-- 3. OPENXML ZA UVOZ OGLASA
-----------------------------------------------------------------------------------------
-- Dokumentacija: 
-- 1. sp_xml_preparedocument: Konvertuje XML dokument u interno stablo u memoriji.
-- 2. OPENXML: Omogućava upit nad tim stablom kao nad relacionom tabelom.
-- 3. sp_xml_removedocument: Oslobadja memoriju koju je zauzelo interno stablo.
-- Neophodno je uvek pozvati removedocument kako bi se izbeglo curenje memorije.

CREATE PROCEDURE spec.upr_UvozOglasaXML
    @xmlData XML
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @idoc INT;
    
    BEGIN TRY
        -- Priprema XML dokumenta u memoriji
        EXEC sp_xml_preparedocument @idoc OUTPUT, @xmlData;

        -- Insert podataka iz XML-a u tabelu
        INSERT INTO impl.tblOglas (Cena, DatumObjave, Aktivan, IdNekretnine)
        SELECT Cena, Datum, 1, IdNekretnine
        FROM OPENXML (@idoc, '/Oglasi/Oglas', 1)
        WITH (
            Cena DECIMAL(12,2) '@Cena',
            Datum DATE '@Datum',
            IdNekretnine INT '@IdNekretnine'
        );

        -- Uklanjanje dokumenta iz memorije
        EXEC sp_xml_removedocument @idoc;
    END TRY
    BEGIN CATCH
        -- Uklanjanje dokumenta iz memorije ako dodje do greske
        IF @idoc IS NOT NULL
            EXEC sp_xml_removedocument @idoc;
        THROW;
    END CATCH
END;
GO


SELECT * FROM impl.tblOglas;

BEGIN
    DECLARE @xmlData XML = N'
    <Oglasi>
        <Oglas Cena="125000.00" Datum="2026-07-03" IdNekretnine="1" />
        <Oglas Cena="95000.00" Datum="2026-07-03" IdNekretnine="3" />
    </Oglasi>';

    EXEC spec.upr_UvozOglasaXML @xmlData = @xmlData;
END;

SELECT * FROM impl.tblOglas;
GO
