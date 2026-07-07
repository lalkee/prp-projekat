USE NekretninaDB;
GO

SELECT 
    v.Ime + ' ' + v.Prezime AS NazivVlasnika,
    n.Adresa,
    o.Cena
FROM impl.tblVlasnik v
JOIN impl.tblNekretnina n ON v.Id = n.IdVlasnika
JOIN impl.tblOglas o ON n.Id = o.IdNekretnine
FOR XML RAW('NekretninaOglas'), ROOT('Podaci');
GO

SELECT 
    v.Ime + ' ' + v.Prezime AS NazivVlasnika,
    n.Adresa,
    o.Cena
FROM impl.tblVlasnik v
JOIN impl.tblNekretnina n ON v.Id = n.IdVlasnika
JOIN impl.tblOglas o ON n.Id = o.IdNekretnine
FOR XML AUTO, ROOT('Podaci');
GO

SELECT 
    v.Ime + ' ' + v.Prezime AS NazivVlasnika,
    n.Adresa,
    o.Cena
FROM impl.tblVlasnik v
JOIN impl.tblNekretnina n ON v.Id = n.IdVlasnika
JOIN impl.tblOglas o ON n.Id = o.IdNekretnine
FOR XML PATH('NekretninaOglas'), ROOT('Podaci');
GO
