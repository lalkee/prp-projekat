USE NekretninaDB;
GO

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
