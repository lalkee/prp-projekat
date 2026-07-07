USE NekretninaDB;
GO

CREATE TABLE impl.tblVlasnik (
    Id INT IDENTITY(1,1) NOT NULL,
    Ime NVARCHAR(100) NOT NULL,
    Prezime NVARCHAR(100) NOT NULL,
    JMBG_Enc VARBINARY(256) NOT NULL,
    Telefon NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_tblVlasnik PRIMARY KEY (Id),

    CONSTRAINT VlasnikIme CHECK (Ime LIKE N'[А-Ш]%'),
    CONSTRAINT VlasnikPrezime CHECK (Prezime LIKE N'[А-Ш]%'),
    CONSTRAINT VlasnikTelefon CHECK (Telefon LIKE '[0-9]%'),
    CONSTRAINT VlasnikId CHECK (Id > 0)
);
GO

CREATE TABLE impl.tblNekretnina (
    Id INT IDENTITY(1,1) NOT NULL,
    Adresa NVARCHAR(300) NOT NULL,
    Povrsina DECIMAL(8,2) NOT NULL,
    TipNekretnine NVARCHAR(30) NOT NULL,
    IdVlasnika INT NOT NULL,

    CONSTRAINT PK_tblNekretnina PRIMARY KEY (Id),

    CONSTRAINT FK_tblNekretnina_tblVlasnik
        FOREIGN KEY (IdVlasnika)
        REFERENCES impl.tblVlasnik(Id),

    CONSTRAINT NekretninaAdresa CHECK (LEN(TRIM(Adresa)) > 0),
    CONSTRAINT NekretninaPovrsina CHECK (Povrsina > 0),
    CONSTRAINT NekretninaTip CHECK (TipNekretnine IN (N'Стан', N'Кућа', N'Пословни простор', N'Плац')),
    CONSTRAINT NekretninaId CHECK (Id > 0)
);
GO

CREATE TABLE impl.tblOglas (
    Id INT IDENTITY(1,1) NOT NULL,
    Cena DECIMAL(12,2) NOT NULL,
    DatumObjave DATE NOT NULL,
    Aktivan BIT NOT NULL CONSTRAINT DF_tblOglas_Aktivan DEFAULT 0,
    IdNekretnine INT NOT NULL,

    CONSTRAINT PK_tblOglas PRIMARY KEY (Id),

    CONSTRAINT FK_tblOglas_tblNekretnina
        FOREIGN KEY (IdNekretnine)
        REFERENCES impl.tblNekretnina(Id),

    CONSTRAINT OglasCena CHECK (Cena > 0),
    CONSTRAINT OglasDatumObjave CHECK (DatumObjave <= GETDATE()),
    CONSTRAINT OglasAktivan CHECK (Aktivan IN (0,1)),
    CONSTRAINT OglasId CHECK (Id > 0)
);
GO

CREATE TRIGGER impl.trgOgranicenjeUnosaNekretnine
ON impl.tblNekretnina
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        LEFT JOIN impl.tblVlasnik v ON i.IdVlasnika = v.Id
        WHERE v.Id IS NULL
    )
    BEGIN
        THROW 50001,
        N'Не постоји наведени власник. Није могуће убацити НЕКРЕТНИНУ.',
        1;
    END;

    INSERT INTO impl.tblNekretnina (Adresa, Povrsina, TipNekretnine, IdVlasnika)
    SELECT Adresa, Povrsina, TipNekretnine, IdVlasnika
    FROM inserted;
END;
GO

CREATE TRIGGER impl.trgJedanAktivniOglas
ON impl.tblOglas
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM impl.tblOglas o
        INNER JOIN inserted i ON o.IdNekretnine = i.IdNekretnine
        WHERE o.Aktivan = 1
        GROUP BY o.IdNekretnine
        HAVING COUNT(*) > 1
    )
    BEGIN
        THROW 50002,
        N'Некретнина већ има активан оглас. Операција је одбијена.',
        1;
    END;
END;
GO

CREATE TRIGGER impl.trgOgranicenjeBrisanjaVlasnika
ON impl.tblVlasnik
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM impl.tblNekretnina n
        JOIN deleted d ON n.IdVlasnika = d.Id
    )
    BEGIN
        THROW 50003,
        N'Власник поседује некретнине. Брисање није могуће.',
        1;
    END;

    DELETE v
    FROM impl.tblVlasnik v
    JOIN deleted d ON v.Id = d.Id;
END;
GO

CREATE TRIGGER impl.trgOgranicenjeUnosaOglasa
ON impl.tblOglas
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        LEFT JOIN impl.tblNekretnina n ON i.IdNekretnine = n.Id
        WHERE n.Id IS NULL
    )
    BEGIN
        THROW 50004,
        N'Не постоји наведена некретнина. Оглас не може бити унет.',
        1;
    END;

    INSERT INTO impl.tblOglas (Cena, DatumObjave, Aktivan, IdNekretnine)
    SELECT Cena, DatumObjave, Aktivan, IdNekretnine
    FROM inserted;
END;
GO
