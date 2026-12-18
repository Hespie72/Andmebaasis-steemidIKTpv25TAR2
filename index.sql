-- SQL Serveri indeksid: AdventureWorksDW2019
-- Kasuta taastatud õppebaasi. Vali SSMS-is üks harjutus korraga.
-- Tegelik plaan: Ctrl+M enne käivitamist. Osa vigu on harjutuse eesmärk.
USE AdventureWorksDW2019;
GO

-- Harjutus 01 - Tabelid ja ridade arv
SELECT COUNT(*) AS Ridu FROM dbo.DimEmployee;
SELECT COUNT(*) AS Ridu FROM dbo.ProspectiveBuyer;
SELECT TOP (10) EmployeeKey, FirstName, LastName, Gender, BaseRate, DepartmentName
FROM dbo.DimEmployee;
GO

-- Harjutus 02 - Päring ilma BaseRate indeksita
SELECT EmployeeKey, FirstName, LastName, BaseRate
FROM dbo.DimEmployee
WHERE BaseRate > 20 AND BaseRate < 40;
GO

-- Harjutus 03a - BaseRate indeks
CREATE INDEX IX_DimEmployee_BaseRate ON dbo.DimEmployee (BaseRate ASC);
GO

-- Harjutus 03b - Sama päring uuesti
SELECT EmployeeKey, FirstName, LastName, BaseRate
FROM dbo.DimEmployee
WHERE BaseRate > 20 AND BaseRate < 40;
GO

-- Harjutus 04 - Indeks Object Exploreris
-- SSMS: DimEmployee > Indexes > New Index > Non-Clustered Index.
-- Veerg: DepartmentName. Nimi: IX_DimEmployee_DepartmentName_GUI.
-- Unique jääb tühjaks. Kui tegid indeksi aknas, jäta järgmine käsk vahele.
CREATE NONCLUSTERED INDEX IX_DimEmployee_DepartmentName_GUI
ON dbo.DimEmployee (DepartmentName);
GO

-- Harjutus 05 - Tabeli indeksid
EXECUTE sp_helpindex 'dbo.DimEmployee';
GO

-- Harjutus 06 - Indeksi kustutamine
DROP INDEX IX_DimEmployee_DepartmentName_GUI ON dbo.DimEmployee;
EXECUTE sp_helpindex 'dbo.DimEmployee';
GO

-- Harjutus 07a - Plaan enne indeksit
SELECT SalesOrderNumber, SalesAmount
FROM dbo.FactInternetSales
WHERE SalesAmount BETWEEN 1000 AND 1001;
GO

-- Harjutus 07b - SalesAmount indeks
CREATE INDEX IX_FactInternetSales_SalesAmount ON dbo.FactInternetSales (SalesAmount);
GO

-- Harjutus 07c - Plaan pärast indeksit
SELECT SalesOrderNumber, SalesAmount
FROM dbo.FactInternetSales
WHERE SalesAmount BETWEEN 1000 AND 1001;
GO

-- Harjutus 08 - Töötaja primaarvõti
EXECUTE sp_helpindex 'dbo.DimEmployee';
SELECT TOP (20) EmployeeKey, FirstName, LastName FROM dbo.DimEmployee;
GO

-- Harjutus 09 - Teine klastreeritud indeks: oodatud viga
CREATE CLUSTERED INDEX IX_DimEmployee_LastName ON dbo.DimEmployee (LastName);
GO

-- Harjutus 10 - Primaarvõtme indeks: oodatud viga
DROP INDEX PK_DimEmployee_EmployeeKey ON dbo.DimEmployee;
GO

-- Harjutus 11 - Ostjate ühendindeks
BEGIN TRANSACTION;
EXECUTE sp_helpindex 'dbo.ProspectiveBuyer';
ALTER TABLE dbo.ProspectiveBuyer DROP CONSTRAINT PK_ProspectiveBuyer_ProspectiveBuyerKey;
CREATE CLUSTERED INDEX IX_ProspectiveBuyer_Gender_YearlyIncome
ON dbo.ProspectiveBuyer (Gender DESC, YearlyIncome ASC);

SELECT TOP (20) ProspectiveBuyerKey, FirstName, Gender, YearlyIncome
FROM dbo.ProspectiveBuyer ORDER BY Gender DESC, YearlyIncome ASC;
ROLLBACK TRANSACTION; -- Taastab algse primaarvõtme ja eemaldab katseindeksi.
GO

-- Harjutus 12 - FirstName indeks
CREATE NONCLUSTERED INDEX IX_DimEmployee_FirstName ON dbo.DimEmployee (FirstName);
EXECUTE sp_helpindex 'dbo.DimEmployee';
GO

-- Harjutus 13 - Ostja primaarvõti
EXECUTE sp_helpindex 'dbo.ProspectiveBuyer';
GO

-- Harjutus 14 - Korduv primaarvõti: oodatud viga
BEGIN TRANSACTION;
SET IDENTITY_INSERT dbo.ProspectiveBuyer ON;
INSERT INTO dbo.ProspectiveBuyer (ProspectiveBuyerKey, FirstName, LastName)
VALUES (1, 'Mike', 'Sandoz');
SET IDENTITY_INSERT dbo.ProspectiveBuyer OFF;
ROLLBACK TRANSACTION;
GO

-- Harjutus 15 - Kaks sama võtmega rida
BEGIN TRANSACTION;
ALTER TABLE dbo.ProspectiveBuyer DROP CONSTRAINT PK_ProspectiveBuyer_ProspectiveBuyerKey;
SET IDENTITY_INSERT dbo.ProspectiveBuyer ON;
INSERT INTO dbo.ProspectiveBuyer (ProspectiveBuyerKey, FirstName, LastName)
VALUES (1, 'Mike', 'Sandoz');
SELECT ProspectiveBuyerKey, FirstName, LastName FROM dbo.ProspectiveBuyer
WHERE ProspectiveBuyerKey = 1;
SET IDENTITY_INSERT dbo.ProspectiveBuyer OFF;
ROLLBACK TRANSACTION; -- Tühistab INSERT-i ja taastab ka primaarvõtme.
GO

-- Harjutus 16a - Korduvad e-posti aadressid
SELECT EmailAddress, COUNT(*) AS Kordi FROM dbo.DimEmployee
GROUP BY EmailAddress HAVING COUNT(*) > 1;
GO

-- Harjutus 16b - Unikaalse indeksi katse
CREATE UNIQUE NONCLUSTERED INDEX UIX_DimEmployee_EmailAddress
ON dbo.DimEmployee (EmailAddress);
GO

-- Harjutus 17a - Korduvad ostjate tunnused
SELECT ProspectAlternateKey, COUNT(*) AS Kordi FROM dbo.ProspectiveBuyer
GROUP BY ProspectAlternateKey HAVING COUNT(*) > 1;
GO

-- Harjutus 17b - UNIQUE piirangu katse
ALTER TABLE dbo.ProspectiveBuyer ADD CONSTRAINT UQ_ProspectiveBuyer_ProspectAlternateKey
UNIQUE NONCLUSTERED (ProspectAlternateKey);
GO

-- Harjutus 17c - Piirangu ja indeksite kontroll
EXECUTE sp_helpconstraint 'dbo.ProspectiveBuyer';
EXECUTE sp_helpindex 'dbo.ProspectiveBuyer';
GO

-- Harjutus 18 - IGNORE_DUP_KEY
BEGIN TRANSACTION;
IF OBJECT_ID('dbo.UQ_ProspectiveBuyer_ProspectAlternateKey', 'UQ') IS NOT NULL
    ALTER TABLE dbo.ProspectiveBuyer DROP CONSTRAINT UQ_ProspectiveBuyer_ProspectAlternateKey;
-- Harjutuses 17 oli neli korduvat võtit. Muudan ainult katse ajaks iga lisakoopia võtit.
;WITH kordused AS (
    SELECT ProspectiveBuyerKey, ProspectAlternateKey,
           ROW_NUMBER() OVER (PARTITION BY ProspectAlternateKey ORDER BY ProspectiveBuyerKey) AS nr
    FROM dbo.ProspectiveBuyer
)
UPDATE kordused SET ProspectAlternateKey = CONCAT('WP-', ProspectiveBuyerKey) WHERE nr > 1;

CREATE UNIQUE INDEX IX_ProspectiveBuyer_ProspectAlternateKey
ON dbo.ProspectiveBuyer (ProspectAlternateKey) WITH (IGNORE_DUP_KEY = ON);

-- Negatiivsed testvõtmed ei suurenda järgmist IDENTITY väärtust.
SET IDENTITY_INSERT dbo.ProspectiveBuyer ON;
INSERT INTO dbo.ProspectiveBuyer (ProspectiveBuyerKey, ProspectAlternateKey, FirstName, LastName)
VALUES (-1, 'EE-001', 'Ann', 'Kask'),
       (-2, (SELECT ProspectAlternateKey FROM dbo.ProspectiveBuyer WHERE ProspectiveBuyerKey = 1), 'Mart', 'Tamm'),
       (-3, 'EE-003', 'Liis', 'Saar');
SELECT ProspectAlternateKey, FirstName, LastName FROM dbo.ProspectiveBuyer
WHERE ProspectiveBuyerKey IN (-1, -2, -3) ORDER BY ProspectAlternateKey;
SET IDENTITY_INSERT dbo.ProspectiveBuyer OFF;
ROLLBACK TRANSACTION;
GO

-- Harjutus 19 - BaseRate indeksi kontroll
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.DimEmployee')
    AND name = 'IX_DimEmployee_BaseRate'
)
    CREATE NONCLUSTERED INDEX IX_DimEmployee_BaseRate ON dbo.DimEmployee (BaseRate ASC);
EXECUTE sp_helpindex 'dbo.DimEmployee';
GO

-- Harjutus 20 - Vahemikupäring
SELECT EmployeeKey, BaseRate FROM dbo.DimEmployee
WHERE BaseRate > 40 AND BaseRate < 80;
GO

-- Harjutus 21 - UPDATE ja DELETE
BEGIN TRANSACTION;
UPDATE dbo.DimEmployee SET BaseRate = BaseRate * 1.1 WHERE BaseRate > 100;
DELETE FROM dbo.ProspectiveBuyer WHERE ProspectiveBuyerKey = 1;
ROLLBACK TRANSACTION;
GO

-- Harjutus 22a - Kasvav järjekord
SELECT EmployeeKey, BaseRate FROM dbo.DimEmployee ORDER BY BaseRate ASC;
GO

-- Harjutus 22b - Kahanev järjekord
SELECT EmployeeKey, BaseRate FROM dbo.DimEmployee ORDER BY BaseRate DESC;
GO

-- Harjutus 23 - Tunnitasu rühmad
SELECT BaseRate, COUNT(BaseRate) AS Total FROM dbo.DimEmployee
GROUP BY BaseRate;
GO

-- Harjutus 24a - Kaetud päring
SELECT BaseRate FROM dbo.DimEmployee WHERE BaseRate > 40;
GO

-- Harjutus 24b - Katmata päring
SELECT BaseRate, FirstName FROM dbo.DimEmployee WHERE BaseRate > 40;
GO

-- Koristamine
DROP INDEX IF EXISTS IX_DimEmployee_BaseRate ON dbo.DimEmployee;
DROP INDEX IF EXISTS IX_DimEmployee_FirstName ON dbo.DimEmployee;
DROP INDEX IF EXISTS UIX_DimEmployee_EmailAddress ON dbo.DimEmployee;
DROP INDEX IF EXISTS IX_FactInternetSales_SalesAmount ON dbo.FactInternetSales;
GO

-- Kui harjutus 17 õnnestus teise andmekoguga, eemalda ka selle harjutuse piirang.
IF OBJECT_ID('dbo.UQ_ProspectiveBuyer_ProspectAlternateKey', 'UQ') IS NOT NULL
    ALTER TABLE dbo.ProspectiveBuyer DROP CONSTRAINT UQ_ProspectiveBuyer_ProspectAlternateKey;
GO

SELECT OBJECT_NAME(object_id) AS Tabel, name AS Indeks
FROM sys.indexes
WHERE object_id IN (OBJECT_ID('dbo.DimEmployee'), OBJECT_ID('dbo.ProspectiveBuyer'), OBJECT_ID('dbo.FactInternetSales'))
  AND name IS NOT NULL
ORDER BY Tabel, index_id;
