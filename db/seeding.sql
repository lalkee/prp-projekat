USE NekretninaDB;
GO

OPEN SYMMETRIC KEY SymKeyVlasnikJMBG
DECRYPTION BY CERTIFICATE CertVlasnikJMBG;
GO

INSERT INTO impl.tblVlasnik (Ime, Prezime, JMBG_Enc, Telefon) VALUES
(N'Марко', N'Петровић', ENCRYPTBYKEY(KEY_GUID('SymKeyVlasnikJMBG'), N'0605985710023'), N'063111222'),
(N'Ана', N'Николић', ENCRYPTBYKEY(KEY_GUID('SymKeyVlasnikJMBG'), N'2203992710011'), N'064333444'),
(N'Стефан', N'Јовановић', ENCRYPTBYKEY(KEY_GUID('SymKeyVlasnikJMBG'), N'1011975710055'), N'065555666');
GO

CLOSE SYMMETRIC KEY SymKeyVlasnikJMBG;
GO

INSERT INTO impl.tblNekretnina (IdVlasnika, Adresa, Povrsina, TipNekretnine) VALUES
(1, N'Кнез Михајлова 10, Београд', 75.00, N'Стан'),
(1, N'Булевар Краља Александра 50, Београд', 120.00, N'Стан'),
(2, N'Трг Слободе 5, Нови Сад', 200.00, N'Пословни простор'),
(3, N'Стари Град бб, Смедерево', 350.00, N'Кућа');
GO

INSERT INTO impl.tblOglas (IdNekretnine, Cena, DatumObjave, Aktivan) VALUES
(1, 185000.00, '2025-01-15', 1),
(2, 220000.00, '2025-02-01', 1),
(3, 150000.00, '2025-03-10', 1),
(4, 95000.00, '2024-11-01', 0);
GO