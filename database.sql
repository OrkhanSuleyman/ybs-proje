-- ============================================================
-- KaliteDB — TAM MODÜLLER (Rapor Uyumlu, Idempotent)
-- Türk Traktör ve Ziraat Makineleri A.Ş.
-- Kalite Yönetimi Bilgi Sistemi
-- ============================================================

USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = N'KaliteDB')
BEGIN
    ALTER DATABASE KaliteDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE KaliteDB;
END
GO

CREATE DATABASE KaliteDB;
PRINT 'KaliteDB olusturuldu.';
GO

USE KaliteDB;
GO

-- ============================================================
-- MODÜL 1: KULLANICI VE DEPARTMAN
-- ============================================================

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = N'Departmanlar')
BEGIN
    CREATE TABLE Departmanlar (
        DepartmanID   INT PRIMARY KEY IDENTITY(1,1),
        DepartmanAdi  NVARCHAR(100) NOT NULL,
        Aciklama      NVARCHAR(255)
    );
    PRINT 'Departmanlar tablosu olusturuldu.';
END
GO

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = N'Kullanicilar')
BEGIN
    CREATE TABLE Kullanicilar (
        KullaniciID   INT PRIMARY KEY IDENTITY(1,1),
        AdSoyad       NVARCHAR(100) NOT NULL,
        Rol           NVARCHAR(50)  NOT NULL CHECK (Rol IN (
                          N'Kalite Kontrol', N'Üretim', N'Kalite Güvence',
                          N'Yönetim', N'Bayi', N'Servis', N'Müşteri Hizmetleri')),
        DepartmanID   INT,
        Eposta        NVARCHAR(100),
        Durum         NVARCHAR(20) NOT NULL DEFAULT N'Aktif',
        CONSTRAINT FK_Kullanici_Departman FOREIGN KEY (DepartmanID)
            REFERENCES Departmanlar(DepartmanID)
    );
    PRINT 'Kullanicilar tablosu olusturuldu.';
END
GO

-- ============================================================
-- MODÜL 2: TEDARİKÇİ VE PARÇA
-- ============================================================

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = N'Tedarikciler')
BEGIN
    CREATE TABLE Tedarikciler (
        TedarikciID      INT PRIMARY KEY,
        TedarikciAdi     NVARCHAR(100) NOT NULL,
        IletisimBilgisi  NVARCHAR(255),
        TedarikciSehir   NVARCHAR(50),
        Durum            NVARCHAR(20) NOT NULL DEFAULT N'Aktif'
    );
    PRINT 'Tedarikciler tablosu olusturuldu.';
END
GO

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = N'Parcalar')
BEGIN
    CREATE TABLE Parcalar (
        ParcaNo       NVARCHAR(50) PRIMARY KEY,
        ParcaAdi      NVARCHAR(100) NOT NULL,
        TeknikResimNo NVARCHAR(50),
        BirimFiyat    DECIMAL(10, 2),
        TedarikciID   INT,
        CONSTRAINT FK_Parca_Tedarikci FOREIGN KEY (TedarikciID) REFERENCES Tedarikciler(TedarikciID)
    );
    PRINT 'Parcalar tablosu olusturuldu.';
END
GO

-- ============================================================
-- MODÜL 3: GİRİŞ KALİTE KONTROL
-- ============================================================

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = N'Giris_Kalite_Kontrol')
BEGIN
    CREATE TABLE Giris_Kalite_Kontrol (
        KontrolID     INT PRIMARY KEY IDENTITY(1,1),
        TedarikciID   INT NOT NULL,
        ParcaNo       NVARCHAR(50) NOT NULL,
        KontrolTarihi DATE NOT NULL,
        OlculenDeger  DECIMAL(10, 4) NOT NULL,
        ToleransAlt   DECIMAL(10, 4) NOT NULL,
        ToleransUst   DECIMAL(10, 4) NOT NULL,
        Sonuc         NVARCHAR(20) NOT NULL CHECK (Sonuc IN (N'UYGUN', N'UYGUNSUZ')),
        KaydedenID    INT,
        CONSTRAINT FK_GKK_Tedarikciler FOREIGN KEY (TedarikciID)
            REFERENCES Tedarikciler(TedarikciID),
        CONSTRAINT FK_GKK_Parcalar FOREIGN KEY (ParcaNo)
            REFERENCES Parcalar(ParcaNo),
        CONSTRAINT FK_GKK_Kullanici FOREIGN KEY (KaydedenID)
            REFERENCES Kullanicilar(KullaniciID)
    );
    PRINT 'Giris_Kalite_Kontrol tablosu olusturuldu.';
END
GO

-- ============================================================
-- MODÜL 4: PROSES KALİTE KONTROL (YENİ)
-- ============================================================

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = N'Proses_Kalite_Kontrol')
BEGIN
    CREATE TABLE Proses_Kalite_Kontrol (
        ProsesKontrolID   INT PRIMARY KEY IDENTITY(1,1),
        ParcaNo           NVARCHAR(50) NOT NULL,
        OperasyonAdi      NVARCHAR(100) NOT NULL,
        KontrolTarihi     DATETIME NOT NULL DEFAULT GETDATE(),
        OlculenDeger      DECIMAL(10, 4) NOT NULL,
        ToleransAlt       DECIMAL(10, 4) NOT NULL,
        ToleransUst       DECIMAL(10, 4) NOT NULL,
        Sonuc             NVARCHAR(20) NOT NULL CHECK (Sonuc IN (N'UYGUN', N'UYGUNSUZ')),
        SorumluOperator   INT,
        DepartmanID       INT,
        Aciklama          NVARCHAR(MAX),
        CONSTRAINT FK_PKK_Parca FOREIGN KEY (ParcaNo)
            REFERENCES Parcalar(ParcaNo),
        CONSTRAINT FK_PKK_Operator FOREIGN KEY (SorumluOperator)
            REFERENCES Kullanicilar(KullaniciID),
        CONSTRAINT FK_PKK_Departman FOREIGN KEY (DepartmanID)
            REFERENCES Departmanlar(DepartmanID)
    );
    PRINT 'Proses_Kalite_Kontrol tablosu olusturuldu.';
END
GO

-- ============================================================
-- MODÜL 5: SON MUAYENE (YENİ)
-- ============================================================

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = N'Son_Muayene')
BEGIN
    CREATE TABLE Son_Muayene (
        MuayeneID         INT PRIMARY KEY IDENTITY(1,1),
        ParcaNo           NVARCHAR(50) NOT NULL,
        MuayeneTarihi     DATE NOT NULL,
        TeknikUygunluk    NVARCHAR(20) NOT NULL CHECK (TeknikUygunluk IN (N'UYGUN', N'UYGUNSUZ')),
        FonksiyonTesti    NVARCHAR(20) NOT NULL CHECK (FonksiyonTesti IN (N'GECTI', N'KALDI')),
        GorselKalite      NVARCHAR(20) NOT NULL CHECK (GorselKalite IN (N'UYGUN', N'UYGUNSUZ')),
        GenelSonuc        NVARCHAR(20) NOT NULL CHECK (GenelSonuc IN (N'ONAYLANDI', N'REDDEDILDI', N'BEKLEMEDE')),
        SevkiyatOnayi     BIT NOT NULL DEFAULT 0,
        MuayenePersoneli  INT,
        Aciklama          NVARCHAR(MAX),
        CONSTRAINT FK_SM_Parca FOREIGN KEY (ParcaNo)
            REFERENCES Parcalar(ParcaNo),
        CONSTRAINT FK_SM_Personel FOREIGN KEY (MuayenePersoneli)
            REFERENCES Kullanicilar(KullaniciID)
    );
    PRINT 'Son_Muayene tablosu olusturuldu.';
END
GO

-- ============================================================
-- MODÜL 6: UYGUNSUZLUKLAR
-- ============================================================

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = N'Uygunsuzluklar')
BEGIN
    CREATE TABLE Uygunsuzluklar (
        UygunsuzlukID     INT PRIMARY KEY IDENTITY(9000,1),
        KaynakID          INT NOT NULL,
        KaynakTipi        NVARCHAR(30) NOT NULL CHECK (KaynakTipi IN (
                              N'Giris Kontrol', N'Proses', N'Son Muayene',
                              N'Bayi Bildirimi', N'Musteri Sikayeti')),
        HataKategori      NVARCHAR(50) NOT NULL,
        HataTuru          NVARCHAR(100) NOT NULL,
        HataAciklamasi    NVARCHAR(MAX),
        SorumluDepartman  NVARCHAR(100),
        AcilisTarihi      DATE NOT NULL,
        Durum             NVARCHAR(20) NOT NULL CHECK (Durum IN (N'ACIK', N'KAPALI')),
        KaliteKayitID     INT
    );
    PRINT 'Uygunsuzluklar tablosu olusturuldu.';
END
GO



-- ============================================================
-- MODÜL 7: BAYİ VE SERVİS BİLDİRİMLERİ (YENİ)
-- ============================================================

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = N'Bayi_Servis_Bildirimleri')
BEGIN
    CREATE TABLE Bayi_Servis_Bildirimleri (
        BildirimID        INT PRIMARY KEY IDENTITY(1,1),
        BildirimTipi      NVARCHAR(20) NOT NULL CHECK (BildirimTipi IN (N'Arıza', N'Garanti', N'Saha')),
        UrunModeli        NVARCHAR(100),
        SeriNo            NVARCHAR(50),
        ArızaTuru         NVARCHAR(100),
        BildirimTarihi    DATE NOT NULL,
        Bolge             NVARCHAR(100),
        BildirenID        INT,
        Aciklama          NVARCHAR(MAX),
        Durum             NVARCHAR(20) NOT NULL DEFAULT N'ACIK'
                              CHECK (Durum IN (N'ACIK', N'INCELEMEDE', N'KAPALI')),
        CONSTRAINT FK_BSB_Bildiren FOREIGN KEY (BildirenID)
            REFERENCES Kullanicilar(KullaniciID)
    );
    PRINT 'Bayi_Servis_Bildirimleri tablosu olusturuldu.';
END
GO

-- ============================================================
-- MODÜL 8: MÜŞTERİ ŞİKAYETLERİ (YENİ)
-- ============================================================

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = N'Musteri_Sikayetleri')
BEGIN
    CREATE TABLE Musteri_Sikayetleri (
        SikayetID         INT PRIMARY KEY IDENTITY(1,1),
        MusteriAdi        NVARCHAR(100),
        UrunModeli        NVARCHAR(100),
        SeriNo            NVARCHAR(50),
        SikayetKonusu     NVARCHAR(100) NOT NULL,
        SikayetAciklama   NVARCHAR(MAX),
        SikayetTarihi     DATE NOT NULL,
        KanalTipi         NVARCHAR(30) NOT NULL CHECK (KanalTipi IN (
                              N'Telefon', N'Email', N'Bayi', N'Web')),
        Durum             NVARCHAR(20) NOT NULL DEFAULT N'ACIK'
                              CHECK (Durum IN (N'ACIK', N'INCELEMEDE', N'KAPALI')),
        SorumluID         INT,
        CONSTRAINT FK_MS_Sorumlu FOREIGN KEY (SorumluID)
            REFERENCES Kullanicilar(KullaniciID)
    );
    PRINT 'Musteri_Sikayetleri tablosu olusturuldu.';
END
GO

-- ============================================================
-- MODÜL 9: DOF FAALİYETLERİ
-- ============================================================

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = N'DOF_Faaliyetleri')
BEGIN
    CREATE TABLE DOF_Faaliyetleri (
        FaaliyetID                  INT PRIMARY KEY IDENTITY(7000,1),
        UygunsuzlukID               INT NOT NULL,
        SorumluBirim                NVARCHAR(100) NOT NULL,
        FaaliyetPlani               NVARCHAR(MAX),
        HedefTamamlamaTarihi        DATE,
        FaaliyetTuru                NVARCHAR(20) NOT NULL
                                        CHECK (FaaliyetTuru IN (N'Düzeltici', N'Önleyici')),
        EtkinlikSonucu              NVARCHAR(50) NOT NULL
                                        CHECK (EtkinlikSonucu IN (N'ETKIN', N'REVIZE GEREKLI', N'BEKLEMEDE')),
        EtkinlikDogrulamaDurumu     NVARCHAR(20) NOT NULL
                                        CHECK (EtkinlikDogrulamaDurumu IN (N'Bekliyor', N'Doğrulandı', N'Reddedildi')),
        Durum                       NVARCHAR(20) NOT NULL
                                        CHECK (Durum IN (N'AÇIK', N'DEVAM', N'KAPALI')),
        CONSTRAINT FK_DOF_Uygunsuzluklar FOREIGN KEY (UygunsuzlukID)
            REFERENCES Uygunsuzluklar(UygunsuzlukID)
    );
    PRINT 'DOF_Faaliyetleri tablosu olusturuldu.';
END
GO

-- ============================================================
-- MODÜL 10: ŞİKAYET KAYITLARI (Bayi & Servis)
-- ============================================================

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = N'Sikayet_Kayitlari')
BEGIN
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
    PRINT 'Sikayet_Kayitlari tablosu olusturuldu.';
END
GO

-- ============================================================
-- ÖRNEK VERİLER
-- ============================================================

-- Departmanlar
MERGE INTO Departmanlar AS h
USING (VALUES
    (1, N'Kalite Kontrol',   N'Giriş ve proses kontrol'),
    (2, N'Kalite Güvence',   N'Uygunsuzluk ve DOF takibi'),
    (3, N'Üretim',           N'Üretim operasyonları'),
    (4, N'Müşteri Hizmetleri', N'Şikayet yönetimi'),
    (5, N'Yönetim',          N'Üst yönetim')
) AS k (DepartmanID, DepartmanAdi, Aciklama)
ON h.DepartmanID = k.DepartmanID
WHEN NOT MATCHED THEN
    INSERT (DepartmanAdi, Aciklama) VALUES (k.DepartmanAdi, k.Aciklama);
GO

-- Kullanicilar
MERGE INTO Kullanicilar AS h
USING (VALUES
    (1, N'Ahmet Yilmaz',  N'Kalite Kontrol',     1, N'ahmet@turktrak.com'),
    (2, N'Fatma Demir',   N'Kalite Güvence',      2, N'fatma@turktrak.com'),
    (3, N'Mehmet Kaya',   N'Üretim',              3, N'mehmet@turktrak.com'),
    (4, N'Ayse Celik',    N'Müşteri Hizmetleri',  4, N'ayse@turktrak.com')
) AS k (KullaniciID, AdSoyad, Rol, DepartmanID, Eposta)
ON h.KullaniciID = k.KullaniciID
WHEN NOT MATCHED THEN
    INSERT (AdSoyad, Rol, DepartmanID, Eposta)
    VALUES (k.AdSoyad, k.Rol, k.DepartmanID, k.Eposta);
GO

-- Tedarikciler
MERGE INTO Tedarikciler AS h
USING (VALUES
    (101, N'Anadolu Dokum',  N'info@anadolu.com', N'Ankara',   N'Aktif'),
    (102, N'Ozkan Hidrolik', N'satis@ozkan.com',  N'Istanbul', N'Aktif')
) AS k (TedarikciID, TedarikciAdi, IletisimBilgisi, TedarikciSehir, Durum)
ON h.TedarikciID = k.TedarikciID
WHEN NOT MATCHED THEN
    INSERT (TedarikciID, TedarikciAdi, IletisimBilgisi, TedarikciSehir, Durum)
    VALUES (k.TedarikciID, k.TedarikciAdi, k.IletisimBilgisi, k.TedarikciSehir, k.Durum);
GO

-- Parcalar
MERGE INTO Parcalar AS h
USING (VALUES
    (N'P-TRK-01', N'Silindir Kapagi', N'TR-10045', 4500.00, 101),
    (N'P-TRK-02', N'Hidrolik Valf',   N'TR-22090', 1250.00, 102)
) AS k (ParcaNo, ParcaAdi, TeknikResimNo, BirimFiyat, TedarikciID)
ON h.ParcaNo = k.ParcaNo
WHEN NOT MATCHED THEN
    INSERT (ParcaNo, ParcaAdi, TeknikResimNo, BirimFiyat, TedarikciID)
    VALUES (k.ParcaNo, k.ParcaAdi, k.TeknikResimNo, k.BirimFiyat, k.TedarikciID);
GO

-- ============================================================
-- STORED PROCEDURES
-- ============================================================

CREATE OR ALTER PROCEDURE TedarikciEkle
    @ID INT, @Ad NVARCHAR(100), @Iletisim NVARCHAR(255),
    @Sehir NVARCHAR(50), @Durum NVARCHAR(20) = N'Aktif'
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Tedarikciler (TedarikciID, TedarikciAdi, IletisimBilgisi, TedarikciSehir, Durum)
    VALUES (@ID, @Ad, @Iletisim, @Sehir, @Durum);
END;
GO

CREATE OR ALTER PROCEDURE KaliteKontrolKaydet
    @TID INT, @PNo NVARCHAR(50), @Tar DATE,
    @Deger DECIMAL(10,4), @Alt DECIMAL(10,4), @Ust DECIMAL(10,4),
    @KaydedenID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Karar NVARCHAR(20) = CASE
        WHEN @Deger BETWEEN @Alt AND @Ust THEN N'UYGUN' ELSE N'UYGUNSUZ'
    END;
    INSERT INTO Giris_Kalite_Kontrol
        (TedarikciID, ParcaNo, KontrolTarihi, OlculenDeger, ToleransAlt, ToleransUst, Sonuc, KaydedenID)
    VALUES (@TID, @PNo, @Tar, @Deger, @Alt, @Ust, @Karar, @KaydedenID);
END;
GO

CREATE OR ALTER PROCEDURE ProsesKontrolKaydet
    @PNo NVARCHAR(50), @Operasyon NVARCHAR(100),
    @Deger DECIMAL(10,4), @Alt DECIMAL(10,4), @Ust DECIMAL(10,4),
    @OperatorID INT = NULL, @DeptID INT = NULL, @Aciklama NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Karar NVARCHAR(20) = CASE
        WHEN @Deger BETWEEN @Alt AND @Ust THEN N'UYGUN' ELSE N'UYGUNSUZ'
    END;
    INSERT INTO Proses_Kalite_Kontrol
        (ParcaNo, OperasyonAdi, KontrolTarihi, OlculenDeger, ToleransAlt, ToleransUst,
         Sonuc, SorumluOperator, DepartmanID, Aciklama)
    VALUES (@PNo, @Operasyon, GETDATE(), @Deger, @Alt, @Ust,
            @Karar, @OperatorID, @DeptID, @Aciklama);
END;
GO

CREATE OR ALTER PROCEDURE SonMuayeneKaydet
    @PNo NVARCHAR(50), @Tarih DATE,
    @TeknikUygunluk NVARCHAR(20), @FonksiyonTesti NVARCHAR(20),
    @GorselKalite NVARCHAR(20), @PersonelID INT = NULL, @Aciklama NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @GenelSonuc NVARCHAR(20) = CASE
        WHEN @TeknikUygunluk = N'UYGUN'
         AND @FonksiyonTesti  = N'GECTI'
         AND @GorselKalite    = N'UYGUN' THEN N'ONAYLANDI'
        ELSE N'REDDEDILDI'
    END;
    DECLARE @SevkOnay BIT = CASE WHEN @GenelSonuc = N'ONAYLANDI' THEN 1 ELSE 0 END;
    INSERT INTO Son_Muayene
        (ParcaNo, MuayeneTarihi, TeknikUygunluk, FonksiyonTesti, GorselKalite,
         GenelSonuc, SevkiyatOnayi, MuayenePersoneli, Aciklama)
    VALUES (@PNo, @Tarih, @TeknikUygunluk, @FonksiyonTesti, @GorselKalite,
            @GenelSonuc, @SevkOnay, @PersonelID, @Aciklama);
END;
GO

CREATE OR ALTER PROCEDURE BayiBildirimiEkle
    @Tip NVARCHAR(20), @Urun NVARCHAR(100), @SeriNo NVARCHAR(50),
    @Ariza NVARCHAR(100), @Tarih DATE, @Bolge NVARCHAR(100),
    @BildirenID INT = NULL, @Aciklama NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Bayi_Servis_Bildirimleri
        (BildirimTipi, UrunModeli, SeriNo, ArızaTuru, BildirimTarihi,
         Bolge, BildirenID, Aciklama)
    VALUES (@Tip, @Urun, @SeriNo, @Ariza, @Tarih, @Bolge, @BildirenID, @Aciklama);
END;
GO

CREATE OR ALTER PROCEDURE MusteriSikayetiEkle
    @MusteriAdi NVARCHAR(100), @Urun NVARCHAR(100), @SeriNo NVARCHAR(50),
    @Konu NVARCHAR(100), @Aciklama NVARCHAR(MAX),
    @Tarih DATE, @Kanal NVARCHAR(30), @SorumluID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Musteri_Sikayetleri
        (MusteriAdi, UrunModeli, SeriNo, SikayetKonusu, SikayetAciklama,
         SikayetTarihi, KanalTipi, SorumluID)
    VALUES (@MusteriAdi, @Urun, @SeriNo, @Konu, @Aciklama,
            @Tarih, @Kanal, @SorumluID);
END;
GO

CREATE OR ALTER PROCEDURE UygunsuzlukEkle
    @KaynakID INT, @KaynakTipi NVARCHAR(30),
    @HataKategori NVARCHAR(50), @HataTuru NVARCHAR(100),
    @HataAciklamasi NVARCHAR(MAX), @SorumluDepartman NVARCHAR(100),
    @AcilisTarihi DATE, @Durum NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Uygunsuzluklar
        (KaynakID, KaynakTipi, HataKategori, HataTuru,
         HataAciklamasi, SorumluDepartman, AcilisTarihi, Durum)
    VALUES (@KaynakID, @KaynakTipi, @HataKategori, @HataTuru,
            @HataAciklamasi, @SorumluDepartman, @AcilisTarihi, @Durum);
END;
GO

CREATE OR ALTER PROCEDURE DofFaaliyetiEkle
    @UygunsuzlukID INT, @SorumluBirim NVARCHAR(100),
    @FaaliyetPlani NVARCHAR(MAX), @HedefTamamlamaTarihi DATE,
    @FaaliyetTuru NVARCHAR(20), @EtkinlikSonucu NVARCHAR(50),
    @EtkinlikDogrulamaDurumu NVARCHAR(20), @Durum NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO DOF_Faaliyetleri
        (UygunsuzlukID, SorumluBirim, FaaliyetPlani, HedefTamamlamaTarihi,
         FaaliyetTuru, EtkinlikSonucu, EtkinlikDogrulamaDurumu, Durum)
    VALUES (@UygunsuzlukID, @SorumluBirim, @FaaliyetPlani, @HedefTamamlamaTarihi,
            @FaaliyetTuru, @EtkinlikSonucu, @EtkinlikDogrulamaDurumu, @Durum);
END;
GO

CREATE OR ALTER PROCEDURE UygunsuzlukSil
    @UID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM DOF_Faaliyetleri WHERE UygunsuzlukID = @UID;
    DELETE FROM Uygunsuzluklar   WHERE UygunsuzlukID = @UID;
END;
GO

-- ============================================================
-- TRIGGER'LAR
-- ============================================================

-- Giriş Kalite → Uygunsuzluk otomatik aç
DROP TRIGGER IF EXISTS trg_GirisKontrol_UygunsuzlukAc;
GO
CREATE TRIGGER trg_GirisKontrol_UygunsuzlukAc
ON Giris_Kalite_Kontrol
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Uygunsuzluklar
        (KaynakID, KaynakTipi, HataKategori, HataTuru,
         HataAciklamasi, SorumluDepartman, AcilisTarihi, Durum)
    SELECT KontrolID, N'Giris Kontrol', N'Ölçüm', N'Olcum Hatasi',
           N'Otomatik: Giris Kalite Kontrol', N'Kalite', CAST(GETDATE() AS DATE), N'ACIK'
    FROM inserted
    WHERE Sonuc = N'UYGUNSUZ';
END;
GO

-- Proses Kalite → Uygunsuzluk otomatik aç
DROP TRIGGER IF EXISTS trg_ProsesKontrol_UygunsuzlukAc;
GO
CREATE TRIGGER trg_ProsesKontrol_UygunsuzlukAc
ON Proses_Kalite_Kontrol
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Uygunsuzluklar
        (KaynakID, KaynakTipi, HataKategori, HataTuru,
         HataAciklamasi, SorumluDepartman, AcilisTarihi, Durum)
    SELECT ProsesKontrolID, N'Proses', N'Proses Hatasi', N'Tolerans Disi',
           N'Otomatik: Proses Kalite Kontrol', N'Üretim', CAST(GETDATE() AS DATE), N'ACIK'
    FROM inserted
    WHERE Sonuc = N'UYGUNSUZ';
END;
GO

-- Son Muayene → Uygunsuzluk otomatik aç
DROP TRIGGER IF EXISTS trg_SonMuayene_UygunsuzlukAc;
GO
CREATE TRIGGER trg_SonMuayene_UygunsuzlukAc
ON Son_Muayene
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Uygunsuzluklar
        (KaynakID, KaynakTipi, HataKategori, HataTuru,
         HataAciklamasi, SorumluDepartman, AcilisTarihi, Durum)
    SELECT MuayeneID, N'Son Muayene', N'Muayene Hatasi', N'Son Muayene Reddi',
           N'Otomatik: Son Muayene', N'Kalite Güvence', CAST(GETDATE() AS DATE), N'ACIK'
    FROM inserted
    WHERE GenelSonuc = N'REDDEDILDI';
END;
GO

-- ============================================================
-- RAPORLAMA SORGULARI
-- ============================================================

-- 1. Tedarikçi Kalite Skoru
SELECT
    T.TedarikciAdi,
    COUNT(G.KontrolID) AS Toplam,
    SUM(CASE WHEN G.Sonuc = N'UYGUNSUZ' THEN 1 ELSE 0 END) AS Hatali,
    CASE WHEN COUNT(G.KontrolID) = 0 THEN 100
         ELSE ROUND(100.0 * SUM(CASE WHEN G.Sonuc = N'UYGUNSUZ' THEN 1 ELSE 0 END)
              / COUNT(G.KontrolID), 2)
    END AS KaliteSkoru
FROM Tedarikciler T
LEFT JOIN Giris_Kalite_Kontrol G ON T.TedarikciID = G.TedarikciID
GROUP BY T.TedarikciAdi;

-- 2. Uygunsuzluk Trendi (Aylık, Kaynak Tipine Göre)
SELECT
    YEAR(AcilisTarihi)  AS Yil,
    MONTH(AcilisTarihi) AS Ay,
    KaynakTipi,
    COUNT(*)            AS Toplam,
    SUM(CASE WHEN Durum = N'ACIK'   THEN 1 ELSE 0 END) AS Acik,
    SUM(CASE WHEN Durum = N'KAPALI' THEN 1 ELSE 0 END) AS Kapali
FROM Uygunsuzluklar
GROUP BY YEAR(AcilisTarihi), MONTH(AcilisTarihi), KaynakTipi
ORDER BY Yil, Ay;

-- 3. En Çok Hatalı İlk 5 Parça
SELECT TOP 5
    G.ParcaNo, P.ParcaAdi, COUNT(*) AS HataliKontrol
FROM Giris_Kalite_Kontrol G
LEFT JOIN Parcalar P ON G.ParcaNo = P.ParcaNo
WHERE G.Sonuc = N'UYGUNSUZ'
GROUP BY G.ParcaNo, P.ParcaAdi
ORDER BY COUNT(*) DESC;

-- 4. Açık DOF Sayısı
SELECT COUNT(*) AS AcikDofSayisi
FROM DOF_Faaliyetleri
WHERE Durum = N'AÇIK';

-- 5. Bölgeye Göre Bayi/Servis Bildirimleri
SELECT Bolge, BildirimTipi, COUNT(*) AS BildirimSayisi
FROM Bayi_Servis_Bildirimleri
GROUP BY Bolge, BildirimTipi
ORDER BY BildirimSayisi DESC;

-- 6. Müşteri Şikayet Özeti (Kanala Göre)
SELECT KanalTipi, Durum, COUNT(*) AS Sayi
FROM Musteri_Sikayetleri
GROUP BY KanalTipi, Durum
ORDER BY Sayi DESC;

-- 7. Son Muayene Onay Oranı
SELECT
    COUNT(*) AS Toplam,
    SUM(CASE WHEN GenelSonuc = N'ONAYLANDI' THEN 1 ELSE 0 END) AS Onaylanan,
    ROUND(100.0 * SUM(CASE WHEN GenelSonuc = N'ONAYLANDI' THEN 1 ELSE 0 END)
          / COUNT(*), 2) AS OnayOrani
FROM Son_Muayene;