create table tblProduct (
ProductId int Primary key identity(1,1),
Name varchar (50),
UnitPrice int,
QtyAvailable int);

Insert into tblProduct(Name, UnitPrice, QtyAvailable)
Values ('Laptos', 2340, 100), ('Desktops', 3467, 20);

Select * from tblProduct

drop table tblPhysicalAddress

CREATE TABLE tblMailingAddress(
AddressId int Primary key identity(1,1),
EmployeeNumber int,
HouseNumber varchar(50),
StreetAddress varchar(50),
City varchar(50),
PostalCode varchar(50));

CREATE TABLE tblPhysicalAddress(
AddressId int Primary key identity(1,1),
EmployeeNumber int,
HouseNumber varchar(50),
StreetAddress varchar(50),
City varchar(50),
PostalCode varchar(50));

Insert into tblPhysicalAddress(EmployeeNumber, HouseNumber, StreetAddress, City, PostalCode)
Values (12, 'N13', 'Punane 15', 'Tallinn', 13515)
Insert into tblMailingAddress(EmployeeNumber, HouseNumber, StreetAddress, City, PostalCode)
Values (12, 'N13', 'Punane 15', 'Tallinn', 13515)
Select * from tblMailingAddress
Select * from tblPhysicalAddress

Create Procedure spUpdateAddress
as
Begin
    Begin Try
        Begin Transaction
            Update tblMailingAddress set City = 'LONDON'
            where AddressId = 1 and EmployeeNumber = 12

            Update tblPhysicalAddress set City = 'LONDON LONDON'
            where AddressId = 1 and EmployeeNumber = 12
        Commit Transaction
    End Try
    Begin Catch
        Rollback Transaction
    End Catch
End


EXEC spUpdateAddress;
Select * from tblMailingAddress
Select * from tblPhysicalAddress

CREATE TABLE tblArveldusarve (
    KontoId int PRIMARY KEY NOT NULL,
    KliendiNr int,
    Omanik nvarchar(30),
    Saldo decimal(10,2) CHECK (Saldo >= 0)
);

CREATE TABLE tblHoiusarve (
    KontoId int PRIMARY KEY NOT NULL,
    KliendiNr int,
    Omanik nvarchar(30),
    Saldo decimal(10,2) CHECK (Saldo >= 0)
);

INSERT INTO tblArveldusarve (KontoId, KliendiNr, Omanik, Saldo)
VALUES (1, 201, N'Mari Maasikas', 500.00);

INSERT INTO tblHoiusarve (KontoId, KliendiNr, Omanik, Saldo)
VALUES (1, 201, N'Mari Maasikas', 1000.00);

select * from tblArveldusarve
select * from tblHoiusarve


Create Procedure LisaÜlesanne
@Summa decimal(10,2)
as
Begin
    Begin Try
        Begin Transaction
            Update tblArveldusarve Set Saldo = @Summa
            where KontoId = 1 and KliendiNr = 201
        Commit Transaction
    End Try
    Begin Catch
        Rollback Transaction
    End Catch
End

Drop procedure spTransferMoney



Exec LisaÜlesanne @Summa = 67.0
select * from tblArveldusarve
select * from tblHoiusarve

Create table tblLadu (
    ToodeId int PRIMARY KEY,
    Nimetus nvarchar(40),
    KogusLaos int NOT NULL,
    Hind decimal(10,2)
);
 
Create table tblTellimus (
    TellimusId int PRIMARY KEY,
    ToodeId int,
    Kogus int,
    Staatus nvarchar(10)
);
 
Insert into tblLadu (ToodeId, Nimetus, KogusLaos, Hind)
Values (1, 'Hiir', 20, 25.00), (2, 'Klaviatuur', 15, 60.00), (3, 'Monitor', 10, 220.00);
 
Insert into tblTellimus (TellimusId, ToodeId, Kogus, Staatus)
Values (101, 1, 2, 'Tasutud'), (102, 2, 1, 'Ootel'), (103, 3, 1, 'Tasutud');

drop table tblLadu
drop table tblTellimus

CREATE PROCEDURE spKinnitaTellimus
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION
            UPDATE tblTellimus
            SET Staatus = 'Tasutud'
            WHERE TellimusId = 102
            UPDATE tblLadu
            SET KogusLaos = KogusLaos - 1
            WHERE ToodeId = 2
        COMMIT TRANSACTION
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION
        SELECT ERROR_MESSAGE()
    END CATCH
END

EXEC spKinnitaTellimus
select * from tblLadu
select * from tblTellimus

ALTER PROCEDURE spKinnitaTellimus
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION
            UPDATE tblTellimus
            SET Staatus = 'Ootel'
            WHERE TellimusId = 102

            UPDATE tblLadu
            SET KogusLaos = NULL
            WHERE ToodeId = 2
        COMMIT TRANSACTION
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION
        SELECT ERROR_MESSAGE()
    END CATCH
END

EXEC spKinnitaTellimus

SELECT * FROM tblLadu
SELECT * FROM tblTellimus
