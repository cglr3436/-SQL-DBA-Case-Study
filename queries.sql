


CREATE TABLE HastaKayit (
HastaId INT PRIMARY KEY,
AdSoyad VARCHAR(100),
KayitTarihi DATETIME
);


CREATE TABLE HastaIslemLog
(
Id INT IDENTITY(1,1) PRIMARY KEY,
HastaId INT NOT NULL,
IslemTarihi DATETIME2(3) NOT NULL,
IslemKodu VARCHAR(20) NOT NULL,    ---- NVARCHAR dan VARCHAR dönüş alandan kazanç ve performans artırışı
Aciklama VARCHAR(500) NULL,        ---- NVARCHAR dan VARCHAR dönüş alandan kazanç ve performans artırışı
CONSTRAINT FK_HastaIslemLog_Hasta
FOREIGN KEY(HastaId) REFERENCES HastaKayit(HastaId) -- FOREIGN key ile HastaKayit tablosuyla ilişkilendirme
);

-- HastaId,IslemTarihi indexleme sorgu süresi kısaltma optimize sorgu
CREATE NONCLUSTERED INDEX IX_HastoIslemLog_HastaId_IslemTarihi  
ON HastaIslemLog(HastaId, IslemTarihi);

----------Question 2 ---------------------------------------------------------------------

INSERT INTO HastaKayit(HastaId,AdSoyad,KayitTarihi) VALUES(1, 'AHMET Koç','2024-01-10');
INSERT INTO HastaKayit(HastaId,AdSoyad,KayitTarihi) VALUES(2, 'kemal ahmet','2024-12-10');
INSERT INTO HastaKayit(HastaId,AdSoyad,KayitTarihi) VALUES(3, 'Ahmet Kara','2026-01-10');

SET ANSI_NULLS, QUOTED_IDENTIFIER ON;
ALTER TABLE HastaKayit ADD AdSoyad_LC AS LOWER(AdSoyad) PERSISTED;
CREATE INDEX IX_HastaKayit_AdSoyad_LC  ON HastaKayit(AdSoyad_LC);

---- ilk isim olarak arama yapılabilir 'ahmet%' olarak bence 
SELECT *
FROM HastaKayit
WHERE AdSoyad_LC LIKE '%ahmet%'
  AND KayitTarihi >= '2024-01-01'
  AND KayitTarihi <  '2025-01-01';
  
--------Question 3 -------------------------------------------------------------------

CREATE TABLE Urun (
UrunID INT PRIMARY KEY,
UrunAdi NVARCHAR(100),
Fiyat DECIMAL(10,2)
);

CREATE TABLE Satis (
SatisID INT PRIMARY KEY,
UrunID INT FOREIGN KEY REFERENCES Urun(UrunID),
Adet INT,
SatisTarihi DATETIME
);


INSERT INTO Urun(UrunID,UrunAdi,Fiyat) VALUES(1, 'Laptop', 15000.00);
INSERT INTO Urun(UrunID,UrunAdi,Fiyat) VALUES (2, 'Mouse', 250.00);
INSERT INTO Urun(UrunID,UrunAdi,Fiyat) VALUES (3, 'Klavye', 450.00);
INSERT INTO Urun(UrunID,UrunAdi,Fiyat) VALUES (4, 'Camera', 450.00);

-- Satis
INSERT INTO Satis(SatisID,UrunID,Adet,SatisTarihi) VALUES(1, 1, 2, '2024-01-10');
INSERT INTO Satis(SatisID,UrunID,Adet,SatisTarihi) VALUES(2, 2, 5, '2024-01-15');
INSERT INTO Satis(SatisID,UrunID,Adet,SatisTarihi) VALUES(3, 1, 1, '2024-02-20');
INSERT INTO Satis(SatisID,UrunID,Adet,SatisTarihi) VALUES(4, 3, 3, '2024-03-05');
INSERT INTO Satis(SatisID,UrunID,Adet,SatisTarihi) VALUES(5, 2, 7, '2024-03-25');
INSERT INTO Satis(SatisID,UrunID,Adet,SatisTarihi) VALUES(6, 3, 2, '2024-04-12');

----- Question 3 TASK 1 --------------
SELECT 
  YEAR(SatisTarihi) as Sold_Year,
  P.UrunAdi AS Product, 
  SUM(P.Fiyat*SD.Adet) AS Sales_Amount,
  SUM(SD.Adet) AS Amount_Sold
FROM Satis AS SD
JOIN Urun AS P
ON SD.UrunID = P.UrunID
GROUP BY SD.UrunID, P.UrunAdi ,YEAR(SatisTarihi)

----- Question 3 TASK 2 --------------

SELECT * FROM (
SELECT 
  YEAR(SatisTarihi) as Sold_Year,
  P.UrunAdi as UrunAdi , 
  SUM(SD.Adet) AS Amount_Sold
FROM Satis AS SD
JOIN Urun AS P
ON SD.UrunID = P.UrunID
GROUP BY SD.UrunID,P.UrunAdi, YEAR(SatisTarihi)  ) AS A 
where A.Amount_Sold in(
SELECT MAX(B.Amount_Sold) FROM 
(SELECT SUM(Adet) AS Amount_Sold,UrunID FROM Satis GROUP BY YEAR(SatisTarihi),UrunID ) AS B 
);

----- Question 3 TASK 3 --------------

SELECT UrunAdi FROM Urun WHERE UrunID NOT IN(
(SELECT UrunID FROM Satis GROUP BY UrunID) );








GO