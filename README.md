# Kalite Kontrol API

Bu proje, tedarikci, parca, giris kalite kontrol, uygunsuzluk ve DOF faaliyetleri icin calisan bir ASP.NET Core Web API ornegidir.

## 🚀 Çalıştırma

```bash
dotnet restore
dotnet build
dotnet run
```

## 🖥️ Kullanıcı Arayüzü

Uygulama modern bir web arayüzü ile gelir:

```text
http://localhost:5225 (Ana Sayfa - Modül Seçimi)
/quality.html (Kalite Kontrol Modülü)
/suppliers.html (Tedarikçi Yönetimi)
/parts.html (Parça Yönetimi)
/nonconformities.html (Uygunsuzluk Takibi)
/dof.html (DOF Faaliyet Yönetimi)
/reports.html (Kalite Raporları)
```

### Ana Sayfa Özellikleri
- **Modüler Tasarım**: Farklı işlevler için ayrı modüller
- **Kolay Navigasyon**: Ana sayfadan tüm modüllere hızlı erişim
- **Responsive Tasarım**: Mobil uyumlu arayüz

### Modül Açıklamaları
- **Kalite Kontrolleri**: Yeni kalite kontrol kayıtları ve geçmiş veriler
- **Tedarikçiler**: Tedarikçi ekleme, düzenleme ve silme
- **Parçalar**: Parça bilgilerini yönetme
- **Uygunsuzluklar**: Kalite dışı ürünleri takip etme
- **DOF Faaliyetleri**: Düzeltici ve önleyici faaliyetler
- **Raporlar**: Kalite metrikleri ve analizler

## 📋 API Endpoint'leri

### Tedarikçi İşlemleri
```text
GET  /api/tedarikciler
POST /api/tedarikciler
PUT  /api/tedarikciler/{id}
DELETE /api/tedarikciler/{id}
```

### Parça İşlemleri
```text
GET  /api/parcalar
POST /api/parcalar
PUT  /api/parcalar/{parcaNo}
DELETE /api/parcalar/{parcaNo}
```

### Kalite Kontrol İşlemleri
```text
GET  /api/kalite-kontroller
POST /api/kalite-kontroller
```

### Uygunsuzluk İşlemleri
```text
GET  /api/uygunsuzluklar
DELETE /api/uygunsuzluklar/{id}
```

### DOF Faaliyetleri
```text
GET  /api/dof-faaliyetleri
POST /api/dof-faaliyetleri
```

### Raporlar
```text
GET  /api/raporlar/tedarikci-hata-orani
GET  /api/raporlar/acik-uygunsuzluklar
```

## 📝 Örnek Kullanım

### Yeni Tedarikçi Ekleme
```bash
curl -X POST http://localhost:5225/api/tedarikciler \
  -H 'Content-Type: application/json' \
  -d '{"tedarikciID":103,"tedarikciAdi":"Yeni Tedarikçi","iletisimBilgisi":"info@yeni.com","tedarikciSehir":"İstanbul"}'
```

### Kalite Kontrol Kaydı
```bash
curl -X POST http://localhost:5225/api/kalite-kontroller \
  -H 'Content-Type: application/json' \
  -d '{"tedarikciID":101,"parcaNo":"P-TRK-01","kontrolTarihi":"2026-05-03","olculenDeger":11.5,"toleransAlt":9.0,"toleransUst":10.0}'
```

Ölçülen değer tolerans dışındaysa sonuç `UYGUNSUZ` olur ve sistem otomatik uygunsuzluk kaydı oluşturur.

## 🛠️ Geliştirme Geçmişi

### 2026-05-05: İlk Geliştirmeler
- ✅ .NET 7.0 → .NET 9.0 sürüm güncellemesi
- ✅ Program.cs modernizasyonu (WebHostBuilder → WebApplication)
- ✅ Swagger/OpenAPI dokümantasyonu eklendi
- ✅ Model validation attributes eklendi (Required, Range, StringLength, EmailAddress)
- ✅ Tedarikçi CRUD işlemleri (GET, POST, PUT, DELETE)
- ✅ Parça CRUD işlemleri (GET, POST, PUT, DELETE)

## 🗄️ Veritabanı

Uygulama SQL Server LocalDB üzerinden çalışacak şekilde yapılandırılmıştır. `appsettings.json` içinde varsayılan bağlantı şu şekildedir:

`Server=(localdb)\\MSSQLLocalDB;Database=KaliteDB;Trusted_Connection=True;`

SQL Server üzerinde tablo, prosedür ve trigger kurmak için [database.sql](database.sql) dosyasını çalıştırabilirsiniz.
