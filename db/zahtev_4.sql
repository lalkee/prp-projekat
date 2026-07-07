USE NekretninaDB;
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
