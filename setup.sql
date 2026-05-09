USE master;
GO

DROP DATABASE IF EXISTS KaliteDB;
GO

CREATE DATABASE KaliteDB;
GO

USE KaliteDB;
GO

CREATE TABLE Tedarikciler (
    TedarikciID INT PRIMARY KEY,
    TedarikciAdi NVARCHAR(100) NOT NULL,
    IletisimBilgisi NVARCHAR(255),
    TedarikciSehir NVARCHAR(50),
    Durum NVARCHAR(20) NOT NULL DEFAULT N'Aktif'
);

CREATE TABLE Parcalar (
    ParcaNo NVARCHAR(50) PRIMARY KEY,
    ParcaAdi NVARCHAR(100) NOT NULL,
    TeknikResimNo NVARCHAR(50),
    BirimFiyat DECIMAL(10, 2),
    TedarikciID INT,
    CONSTRAINT FK_Parca_Tedarikci FOREIGN KEY (TedarikciID) REFERENCES Tedarikciler(TedarikciID)
);

CREATE TABLE Parca_Tedarikci (
    ParcaNo       NVARCHAR(50) NOT NULL,
    TedarikciID   INT NOT NULL,
    AnaTedarikci  BIT DEFAULT 0,
    IsDeleted     BIT DEFAULT 0,
    PRIMARY KEY (ParcaNo, TedarikciID),
    CONSTRAINT FK_PT_Parca FOREIGN KEY (ParcaNo) REFERENCES Parcalar(ParcaNo),
    CONSTRAINT FK_PT_Tedarikci FOREIGN KEY (TedarikciID) REFERENCES Tedarikciler(TedarikciID)
);

CREATE TABLE Giris_Kalite_Kontrol (
    KontrolID INT PRIMARY KEY IDENTITY(1,1),
    TedarikciID INT NOT NULL,
    ParcaNo NVARCHAR(50) NOT NULL,
    KontrolTarihi DATE NOT NULL,
    OlculenDeger DECIMAL(10, 4) NOT NULL,
    ToleransAlt DECIMAL(10, 4) NOT NULL,
    ToleransUst DECIMAL(10, 4) NOT NULL,
    Sonuc NVARCHAR(20) NOT NULL CHECK (Sonuc IN (N'UYGUN', N'UYGUNSUZ')),
    CONSTRAINT FK_GKK_Tedarikciler FOREIGN KEY (TedarikciID) REFERENCES Tedarikciler(TedarikciID),
    CONSTRAINT FK_GKK_Parcalar FOREIGN KEY (ParcaNo) REFERENCES Parcalar(ParcaNo)
);

CREATE TABLE Uygunsuzluklar (
    UygunsuzlukID INT PRIMARY KEY IDENTITY(9000,1),
    KaynakID INT NOT NULL,
    HataKategori NVARCHAR(50) NOT NULL,
    HataTuru NVARCHAR(100) NOT NULL,
    HataAciklamasi NVARCHAR(MAX),
    SorumluDepartman NVARCHAR(100),
    AcilisTarihi DATE NOT NULL,
    Durum NVARCHAR(20) NOT NULL CHECK (Durum IN (N'ACIK', N'KAPALI')),
    KaliteKayitID INT,
    CONSTRAINT FK_Uygunsuzluklar_GKK FOREIGN KEY (KaynakID) REFERENCES Giris_Kalite_Kontrol(KontrolID)
);

CREATE TABLE DOF_Faaliyetleri (
    FaaliyetID INT PRIMARY KEY IDENTITY(7000,1),
    UygunsuzlukID INT NOT NULL,
    SorumluBirim NVARCHAR(100) NOT NULL,
    FaaliyetPlani NVARCHAR(MAX),
    HedefTamamlamaTarihi DATE,
    FaaliyetTuru NVARCHAR(20) NOT NULL CHECK (FaaliyetTuru IN (N'Düzeltici', N'Önleyici')),
    EtkinlikSonucu NVARCHAR(50) NOT NULL CHECK (EtkinlikSonucu IN (N'ETKIN', N'REVIZE GEREKLI', N'BEKLEMEDE')),
    EtkinlikDogrulamaDurumu NVARCHAR(20) NOT NULL CHECK (EtkinlikDogrulamaDurumu IN (N'Bekliyor', N'Doğrulandı', N'Reddedildi')),
    Durum NVARCHAR(20) NOT NULL CHECK (Durum IN (N'AÇIK', N'DEVAM', N'KAPALI')),
    CONSTRAINT FK_DOF_Uygunsuzluklar FOREIGN KEY (UygunsuzlukID) REFERENCES Uygunsuzluklar(UygunsuzlukID)
);

CREATE TABLE Sikayet_Kayitlari (
    SikayetID      INT PRIMARY KEY IDENTITY(1,1),
    BayiAdi        NVARCHAR(255) NOT NULL,
    ParcaNo        NVARCHAR(50),
    SikayetTarihi  DATE NOT NULL,
    Detay          NVARCHAR(MAX),
    Oncelik        NVARCHAR(20) DEFAULT N'Normal',
    Durum          NVARCHAR(50) DEFAULT N'Açık',
    UygunsuzlukID  INT,
    IsDeleted      BIT DEFAULT 0,
    CreatedAt      DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_SK_Parca FOREIGN KEY (ParcaNo) REFERENCES Parcalar(ParcaNo),
    CONSTRAINT FK_SK_Uygunsuzluk FOREIGN KEY (UygunsuzlukID) REFERENCES Uygunsuzluklar(UygunsuzlukID)
);
GO

INSERT INTO Tedarikciler (TedarikciID, TedarikciAdi, IletisimBilgisi, TedarikciSehir)
VALUES
(101, N'Anadolu Dokum', N'info@anadolu.com', N'Ankara'),
(102, N'Ozkan Hidrolik', N'satis@ozkan.com', N'Istanbul');

INSERT INTO Parcalar (ParcaNo, ParcaAdi, TeknikResimNo, BirimFiyat, TedarikciID)
VALUES
(N'P-TRK-01', N'Silindir Kapagi', N'TR-10045', 4500.00, 101),
(N'P-TRK-02', N'Hidrolik Valf', N'TR-22090', 1250.00, 102);
GO