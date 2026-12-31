# SaaSFlow Mobile · Akademik teslim kontrol listesi

**31 Aralık 2026** · [v1.0.0](https://github.com/Furolas/SaaSFlow-Mobile/releases/tag/v1.0.0) · [Kaynak revizyonu 4919f69](https://github.com/Furolas/SaaSFlow-Mobile/commit/4919f69aeeb6cd44aa42aa42d2fcfbb9c42670de) · [İmzalı APK](https://github.com/Furolas/SaaSFlow-Mobile/releases/download/v1.0.0/SaaSFlow-1.0.0.apk) · [SHA-256](https://github.com/Furolas/SaaSFlow-Mobile/releases/download/v1.0.0/SaaSFlow-1.0.0.apk.sha256)

**Değerlendirme** — 19 işlevsel ekran ve 15 ilişkisel tablo, dersin iki sayısal eşiğini karşılıyor. Otomatik testler geçti. Canlı kabulde 31 senaryo tam başarılı, U1 kısmi. Tam ekran okuyucu uyumluluğu iddiası yoktur.

## İster ve kanıt eşleştirmesi

| İster | Durum | Uygulama kanıtı ve denetim yolu |
|---|---|---|
| Flutter ve Dart | Karşılandı | [SDK ve bağımlılıklar](../pubspec.yaml), [Dart giriş noktası](../lib/main.dart), [arayüz ve rotalar](../lib/app/app.dart). |
| Android desteği | Karşılandı | [Manifest](../android/app/src/main/AndroidManifest.xml) ve [M13 kurulumu](testing/final-test-report.md). Android 7.0+, üç ABI. Emülatörde temel kullanım, fiziksel telefonda açılış. |
| En az 15 anlamlı tablo | Karşılandı · 15 | [Şema ve ilişkiler](04-database-integration.md). Şirket, hesap, satış, üyelik, abonelik ve denetim tabloları. Flyway geçmişi hariç. |
| En az 15 işlevsel ekran | Karşılandı · 19 | [S01–S19](02-functional-requirements.md), [rota testi](../test/account_test.dart), [cihaz görüntüleri](testing/live-acceptance-report.md). Ortak düzenleme kipleri ayrı sayılmadı. |
| Uzak backend | Karşılandı | [Üretim adresi](../lib/core/config/api_config.dart), [REST sözleşmesi](07-api-integration.md), W1–W6 web ve mobil karşılaştırmaları. |
| Çevrimiçi CRUD | Karşılandı | [Müşteri modülü](modules/customers.md), [canlı rapor](testing/live-acceptance-report.md) A06, A08, A15 ve W1–W2. Kayıt oluşturuldu, diğer istemcide görüldü, güncellendi ve bağımlılıkları kaldırıldıktan sonra silindi. |
| Kimlik doğrulama | Karşılandı | [Oturum akışı](06-authentication-authorization.md), [güvenli saklama](../lib/core/token_store.dart), A01–A02 ve A17. Süre dolunca HTTP 401 gözlendi. |
| Yetkilendirme | Karşılandı | [Rota denetimi](../lib/app/app.dart), [R1–R5](testing/live-acceptance-report.md). Yetkisiz işlemler 403, şirket dışındaki müşteri sorguları 404. |
| Çoklu rol | Karşılandı | [35 kodluk izin matrisi](testing/role-permission-matrix.md). OWNER, ADMIN, EMPLOYEE, VIEWER için farklı sınırlar ve rol değişikliği sonrası oturum kontrolü. |
| Responsive UI | Hedef kontroller geçti · U1 kısmi | [Altı widget testi](../test/accessibility_test.dart) ve [M12.3 görüntüleri](testing/live-acceptance-report.md). 320×640, %160 ve %200. Tam TalkBack turu açık. |
| Yükleme, hata ve boş durum | Karşılandı | [Ortak bileşenler](../lib/app/components.dart), [U2 ve U3](testing/live-acceptance-report.md). Ağ kesintisi, yeniden deneme, boş sonuç ve taslak koruma. |
| PDD | Karşılandı | [Proje kapsamı](01-project-overview.md), [mimari](03-technical-architecture.md), [yol haritası](09-development-roadmap.md) ve [günlük](implementation-log.md). |
| Modül ve aşama görevleri | Belgeli | [10 modül](modules) ve [aşama kayıtları](prompts). M01/M01.2, M12.2 ve M13.2 kayıtları geriye dönük özettir. |
| Gereksinim ve test izlenebilirliği | Karşılandı | [FR-01–16](requirements-traceability.md), [kabul adımları](testing/acceptance-test-plan.md) ve [sonuçlar](testing/final-test-report.md). |

Dersin uzak backend koşulunda **Firebase zorunlu değildir**. Render üzerinde çalışan Spring Boot API, HTTPS üzerinden Android ve Vue istemcilerine hizmet verir. İlişkisel veriler Neon PostgreSQL’de tutulur. Mobil uygulama veritabanı parolası taşımaz. Ortak veri kullanımı, bir istemcide oluşturulan kaydın diğerinde okunmasıyla sınandı.

## Öğretim üyesi için kısa inceleme

1. [Yayın kılavuzundaki](deployment/android-release.md) SHA-256 değerini dosyayla karşılaştırın. İmzalı APK’yı kurun.
2. Yetkili bir hesapla giriş yapın. Dashboard sayaçlarını, müşteri aramasını ve fırsat durum filtresini inceleyin. Ekranlar hesaba tanımlı izinlere göre değişir.
3. Canlı veriye yazmadan CRUD kanıtı için [A06–A11 ve A15](testing/live-acceptance-report.md) satırlarını izleyin. Kod üzerinde doğrulamak için [README](../README.md) komutlarıyla testleri çalıştırın.

## Teslim sınırları

M14’te `flutter analyze` bulgu vermedi ve `flutter test` 134/134 geçti. %93,79 satır kapsamı M12.3 ölçümüdür. M12.2’deki U1 ilk koşuda başarısızdı. Düzeltmelerden sonra üç hedef ekran geçti. M13’te TalkBack ile bazı alanların odağı doğrulandı. Tüm sesli duyurular, tüm ölçek kombinasyonları ve fiziksel telefonda uçtan uca çalışma doğrulanmadı.

Sürüm etiketi yayınlanan kodu gösterir. M14 belge değişiklikleri yerel çalışma ağacındadır ve yayın paketini değiştirmez.
