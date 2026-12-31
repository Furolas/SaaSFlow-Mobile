# SaaSFlow Mobile

SaaSFlow, satış ekiplerinin müşteri ve satış fırsatlarını Android telefondan yönetebildiği çok şirketli bir CRM uygulamasıdır. Saha çalışanı bir görüşmeden sonra müşteriye not ekleyebilir, fırsatın durumunu değiştirebilir ve ekip arkadaşının web üzerinden yaptığı güncellemeyi listeyi yenileyerek görebilir.

**[Android APK indir](https://github.com/Furolas/SaaSFlow-Mobile/releases/download/v1.0.0/SaaSFlow-1.0.0.apk)** · [SHA-256](https://github.com/Furolas/SaaSFlow-Mobile/releases/download/v1.0.0/SaaSFlow-1.0.0.apk.sha256) · [v1.0.0 sürüm notları](https://github.com/Furolas/SaaSFlow-Mobile/releases/tag/v1.0.0) · [Akademik teslim kontrol listesi](docs/final-delivery-checklist.md)

| Sürüm | Android | Ekran | Ortak tablo | Rol ve izin | Otomatik test |
|---|---|---|---|---|---|
| 1.0.0+1 | 7.0 ve üzeri | 19 | 15 | 4 rol, 35 izin kodu | 134/134 |

## Uygulamadan görüntüler

| Dashboard | Müşteriler | Satış fırsatları |
|:---:|:---:|:---:|
| ![Dashboard sayaçları ve durum dağılımı](docs/testing/evidence-m122/signede.png) | ![Müşteri araması ve liste](docs/testing/evidence-m122/readonly.png) | ![Duruma göre filtrelenmiş fırsatlar](docs/testing/evidence-m122/leadfilter.png) |

Görüntüler Android uygulamasının [canlı kabul turundan](docs/testing/live-acceptance-report.md) alınmıştır. Ekranlardaki şirketler ve kayıtlar bu tur için oluşturulan sentetik test verileridir.

## Amaç ve özellikler

Projenin amacı, aynı şirketin web ve mobil kullanıcılarının ortak kayıtlarda çalışmasını sağlamak ve her işlemi güncel kullanıcı yetkisiyle sınırlandırmaktır.

- Dashboard, müşteri ve ekip sayılarını, aktif kullanıcıları, satış fırsatlarının durum dağılımını ve abonelik kotalarını gösterir.
- Müşteri yönetimi sunucuda arama, sayfalama, yeni kayıt, düzenleme, silme ve yazar denetimli not işlemlerini kapsar.
- Satış fırsatları müşteriye bağlanır. Kullanıcılar sorumlu atayabilir, durum değiştirebilir ve aktivite geçmişini izleyebilir.
- Yönetim ekranlarında hesaplar, rol izinleri, ekip üyelikleri ve abonelik limitleri yönetilir. Kullanıcılar bildirimlerini ve profillerini, yetkili yöneticiler denetim geçmişini görür.

## 19 işlevsel ekran

| Kimlik | Ekranlar | Modül belgesi |
|---|---|---|
| S01–S02 | Giriş, şirket kaydı | [Oturum](docs/06-authentication-authorization.md) |
| S03 | Dashboard | [Özet](docs/modules/dashboard.md) |
| S04–S06 | Müşteri listesi, notlarla müşteri detayı, müşteri formu | [Müşteriler](docs/modules/customers.md) |
| S07–S09 | Fırsat listesi, aktivitelerle fırsat detayı, fırsat formu | [Fırsatlar](docs/modules/leads.md) |
| S10–S12 | Kullanıcı listesi, kullanıcı formu, rol ve izin yönetimi | [Kullanıcılar](docs/modules/users.md) · [Roller](docs/modules/roles.md) |
| S13–S15 | Ekip listesi, üyeliklerle ekip detayı, ekip formu | [Ekipler](docs/modules/teams.md) |
| S16–S19 | Abonelik, bildirimler, profil, denetim kayıtları | [Plan](docs/modules/subscription.md) · [Bildirim](docs/modules/notifications.md) · [Profil](docs/modules/profile.md) · [Denetim](docs/modules/audit-logs.md) |

Oluşturma ve düzenleme aynı formu paylaşır. Bu kipler, iletişim kutuları ve tasarım galerisi ekran sayısına ayrıca eklenmez. [Ekran kataloğu](docs/02-functional-requirements.md) her hedefin kabul koşullarını tanımlar.

## Teknolojiler ve ortak mimari

```mermaid
flowchart LR
  A[Flutter · Android] -->|HTTPS / JSON| B[Spring Boot REST API · Render]
  W[Vue 3 · Web] -->|HTTPS / JSON| B
  B -->|Şirket ve yetki denetimi| D[(Neon PostgreSQL)]
```

Mobil istemci **Flutter, Dart ve Material 3** kullanır. Riverpod ekran durumunu ve veri bağımlılıklarını, GoRouter yönlendirmeyi, Dio HTTP isteklerini yönetir. Flutter Secure Storage oturum belirtecini saklar. Spring Boot iş kurallarını ve şirket sınırlarını uygular. Flyway, PostgreSQL şemasını sürümlendirir.

### API entegrasyonu

Üretim adresi `https://saasflow-api-jiz4.onrender.com/api/v1`. İstemciler veritabanına yalnızca API üzerinden erişir. Örneğin `POST /auth/login` ile oturum açılır, `GET /auth/me` ile güncel izinler alınır. `GET /dashboard` özet döndürür. `/customers` ve `/leads` kaynakları üzerinde CRUD işlemleri yapılır. Otomatik yazma tekrarı kapalıdır.

[API sözleşmesi](docs/07-api-integration.md) · [ApiClient](lib/core/http/api_client.dart) · [Web ve mobil eşitleme kanıtı W1–W6](docs/testing/live-acceptance-report.md)

### 15 ilişkisel tablo

| İşlev | PostgreSQL tabloları |
|---|---|
| Şirket ve kullanıcılar | `companies`, `users` |
| Yetkilendirme | `roles`, `permissions`, `role_permissions` |
| Müşteri ve satış geçmişi | `customers`, `customer_notes`, `leads`, `lead_activities` |
| Ekip üyelikleri | `teams`, `team_members` |
| Plan ve kota | `plans`, `subscriptions` |
| Bildirim ve denetim | `notifications`, `audit_logs` |

[Veri modeli ve migration kaynakları](docs/04-database-integration.md) tabloların ilişkilerini açıklar. Flyway geçmişi sayımın dışındadır.

### Dört rol ve 35 izin kodu

| Rol | Başlangıç izin sayısı | Örnek kapsam |
|---|---:|---|
| OWNER | 35 | Rol izinlerini ve abonelik planını değiştirebilir. |
| ADMIN | 33 | Kullanıcı ve ekip yönetimi yapabilir. Plan ve rol izinlerini değiştiremez. |
| EMPLOYEE | 17 | Müşteri ve fırsat oluşturup düzenleyebilir, kendi notunu silebilir. |
| VIEWER | 10 | CRM kayıtlarını okuyabilir, kendi profilini ve bildirimlerini güncelleyebilir. |

İzin sayıları aynı katalogdaki alt kümelerdir. Kullanıcının menü ve işlemlerini `/auth/me` yanıtındaki güncel izinler belirler. Sunucu hedef hesap, şirket ve sahiplik kurallarını ayrıca denetler. [Rol ve izin matrisi](docs/testing/role-permission-matrix.md)

## Kurulum

**Telefonda kullanmak için** [imzalı APK’yı](https://github.com/Furolas/SaaSFlow-Mobile/releases/download/v1.0.0/SaaSFlow-1.0.0.apk) indirin. SHA-256 değerini [yayın özetiyle](https://github.com/Furolas/SaaSFlow-Mobile/releases/download/v1.0.0/SaaSFlow-1.0.0.apk.sha256) karşılaştırın. Eşleşirse telefonda dosyayı açın ve kurulumu tamamlayın. Önceden kurulu debug sürümünde imza uyuşmazlığı olabilir. [Kurulum ve imzalama kılavuzu](docs/deployment/android-release.md)

**Geliştirme için** Flutter SDK, Android SDK ve bir Android cihaz veya emülatör gerekir. Doğrulama ortamında Flutter 3.47.7 ve Dart 3.13.5 kullanıldı.

```sh
git clone https://github.com/Furolas/SaaSFlow-Mobile.git
cd SaaSFlow-Mobile
flutter doctor
flutter pub get
flutter devices
flutter run
```

Varsayılan hedef canlı API’dir. Yazma denemeleri için yalnızca izinli test ortamı kullanın. Aşağıdaki örnek adresi kendi HTTPS test adresinizle değiştirin.

```sh
flutter run --dart-define=API_BASE_URL=https://api.example.com/api/v1
flutter analyze
flutter test
flutter test --coverage
flutter build apk --debug
```

## Klasör yapısı ve PDD yaklaşımı

| Yol | İçerik |
|---|---|
| [lib/app](lib/app) | Tema, ortak bileşenler, navigasyon ve rota korumaları |
| [lib/core](lib/core) | API ayarları, HTTP istemcisi ve güvenli oturum saklama |
| [lib/features](lib/features) | Alan modelleri, repository, Riverpod sağlayıcıları ve ekranlar |
| [android](android) · [tool](tool) | Android yapılandırması ve yerel paketleme araçları |
| [test](test) | Birim ve widget testleri |
| [docs](docs) | Gereksinimler, modüller, aşama görevleri, test ve dağıtım kayıtları |

PDD sürecinde önce iş kuralı ve kabul ölçütü tanımlandı. [Aşama görevleri](docs/prompts) geliştirmeyi yönlendirdi. [İzlenebilirlik matrisi](docs/requirements-traceability.md) her FR gereksinimini ekran, tablo, API, izin ve testlerle eşleştirir. Örneğin **FR-04 → S04–S06 → A08** zinciri, bağlı satış fırsatı olan müşterinin silinemediğini HTTP 409 ile doğrular. [Uygulama günlüğü](docs/implementation-log.md) · [Yol haritası](docs/09-development-roadmap.md)

## Test sonuçları ve bilinen sınırlamalar

| Kontrol | Sonuç |
|---|---|
| M14 otomatik doğrulama | 134/134 test geçti. Statik analiz bulgusuz. |
| M12.3 satır kapsamı | 3.338 / 3.559 satır, **%93,79** |
| M12.2 canlı kabul | **31/32** tam başarılı. U1 ilk turda başarısız, düzeltmelerden sonra kısmen doğrulandı. |
| Android | İmzalı APK emülatörde kuruldu. Giriş, Dashboard, listeler ve oturum geri yükleme geçti. Proje sahibi fiziksel telefonda açılışı doğruladı. |

- S06, S11 ve S16 görsel düzeltmeleri 320×640 boyutunda %160 ve %200 yazı ölçeğinde geçti. TalkBack odak kontrolleri kısmi. Tüm ekranların sesli duyuruları ve fiziksel telefonda uçtan uca kullanım doğrulanmadı.
- Canlı veriler için internet gerekir. Render üzerindeki ilk istek gecikebilir. Plan değiştirme simülasyondur, ödeme alınmaz.

[Final test raporu](docs/testing/final-test-report.md) · [Canlı kabul senaryoları ve kanıtlar](docs/testing/live-acceptance-report.md)
