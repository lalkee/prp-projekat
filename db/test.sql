USE NekretninaDB;
GO

-- ЗАХТЕВ 2

INSERT INTO impl.tblNekretnina (Adresa, Povrsina, TipNekretnine, IdVlasnika) 
VALUES (N'Тест Адреса', 50.00, N'Стан', 1);

INSERT INTO impl.tblOglas (Cena, DatumObjave, Aktivan, IdNekretnine) 
VALUES (10000, GETDATE(), 1, (SELECT MAX(Id) FROM impl.tblNekretnina));

BEGIN TRY
    INSERT INTO impl.tblOglas (Cena, DatumObjave, Aktivan, IdNekretnine) 
    VALUES (20000, GETDATE(), 1, (SELECT MAX(Id) FROM impl.tblNekretnina));
END TRY
BEGIN CATCH
    PRINT ERROR_MESSAGE();
END CATCH;
GO

-- ЗАХТЕВ 3

EXEC spec.upr_PostaviOglas 50000.00, '2026-07-06', 0, 1;

EXEC spec.upr_DeaktivirajOglas 1;
PRINT 'Деактивиран оглас.';

BEGIN TRY
    EXEC spec.upr_DeaktivirajOglas 999999;
END TRY
BEGIN CATCH
    PRINT 'Процедура ухватила грешку.';
END CATCH;
GO

-- ЗАХТЕВ 4

SELECT * FROM spec.fnt_AktivniOglasiGrad(N'Београд');
SELECT 'Broj aktivnih za nekretninu 1: ' AS Test, spec.fns_BrojAktivnihOglasa(1) AS Broj;
GO

-- ЗАХТЕВ 5

SELECT * FROM spec.vw_OGLAS;
EXEC api_agent.UprNekretnineZaAgenta;
GO

-- ЗАХТЕВ 6

SELECT * FROM api_klijent.VwNekretnina;
GO


-- ЗАХТЕВ 10

SELECT * FROM impl.tblHistorijaCena;
UPDATE impl.tblOglas SET Cena = Cena + 100 WHERE Id = 1;
SELECT * FROM impl.tblHistorijaCena;
GO

-- ЗАХТЕВ 11

EXEC spec.upr_UvozOglasaXML @xmlData = N'
<Oglasi>
    <Oglas Cena="125000.00" Datum="2026-07-06" IdNekretnine="7" />
</Oglasi>';
SELECT * FROM impl.tblOglas WHERE Cena = 125000.00;
GO
