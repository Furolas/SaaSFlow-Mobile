# SaaSFlow Mobile · Nihai test raporu

## M14 · 31.12.2026

**134/134 otomatik test geçti.** M14 çalıştırmasında `flutter analyze` sorun bildirmedi, `flutter test` 134 başarıyla bitti. İki komutun çıkış kodu 0. M12.3 LCOV kaydındaki [53 dosyanın dökümü](coverage-m12-3.csv) yeniden toplandı. 3.338/3.559 satır çalıştı (%93,79). M14 sırasında yeni bir coverage koşusu yapılmadı.

[Canlı kabul](live-acceptance-report.md) 31/32 tam başarılı. U1 ilk turda başarısızdı. M12.3 görsel tekrarı ve M13 TalkBack odağı sonrası kısmi kaldı. Bütün sesli duyurular doğrulanmadı.

**M13.2 yayını** · [v1.0.0](https://github.com/Furolas/SaaSFlow-Mobile/releases/tag/v1.0.0) · [APK](https://github.com/Furolas/SaaSFlow-Mobile/releases/download/v1.0.0/SaaSFlow-1.0.0.apk) · [SHA-256](https://github.com/Furolas/SaaSFlow-Mobile/releases/download/v1.0.0/SaaSFlow-1.0.0.apk.sha256)

Etiket 4919f69 revizyonunu gösteriyor. M13.2’de yayın dosyaları tam indirilip karşılaştırıldı. M14’te yayın sayfası ve iki indirme HTTP 200 döndürdü. APK yanıtı 55.202.709 bayt olarak bildirildi. Dosya başlangıcı, GitHub özeti ve yayımlanan SHA-256 kontrol edildi. Android emülatöründe imzalı paketle temel kabul geçti. Proje sahibinin gerçek Android telefondaki doğrulaması uygulamanın açılmasıyla sınırlıydı.

## M12 · İlk doğrulama koşusu

Aşağıdaki M12 kayıtları o tarihteki debug sürümünü ve dönemin açık işlerini gösterir.

30.12.2026 · Flutter 3.47.7 stable · Dart 3.13.5 · Windows x64 · Android API 34, 1080×2220. İncelenen yerel Spring Boot revizyonu 92ecdf4. Canlı sunucunun dağıtım revizyonu ayrıca doğrulanmadı.

**M12 kararı** · Debug derleme ve otomatik regresyon geçti. Canlı kabul ve release imzası açık. [Manuel adımlar](acceptance-test-plan.md) ve [rol turları](role-permission-matrix.md) planlandı. Önceki emülatör gözlemleri [M01–M11 günlüğünde](../implementation-log.md) ayrı tutulur.

## Çalıştırılan komutlar

| Komut | Sonuç |
|---|---|
| flutter pub get | Bağımlılıklar çözüldü. Kısıtların dışında 8 yeni paket sürümü bildirildi. SDK ve kilit dosyası değişmedi |
| flutter test --coverage -r expanded, başlangıç | 124 geçti, 3.279/3.504 satır, %93,58 |
| dart format lib test | Son geçiş 66 dosya, 0 değişiklik |
| flutter analyze | Son çalıştırma bulgusuz |
| flutter test --coverage -r expanded, son | 128 geçti, 0 başarısız, 0 atlanan. 14 saniye test çıktısı |
| flutter build apk --debug | assembleDebug başarılı. Gradle yerel erişim uyarısı verdi |
| adb install -r ve uygulama açılışı | API 34 üzerinde başarılı. S01 → S02 → parola tekrarı odağı → klavye açıkken kaydırma → S01 doğrulandı. Gönderim yapılmadı |

APK build/app/outputs/flutter-apk/app-debug.apk, 209.554.838 bayt. SHA-256 `81FAD2712BB032768214A9088C8DF246E6CA0E3BC3469507F5706014CC432B49`.

## Kapsam

coverage/lcov.info dosyasındaki DA kayıtlarında pozitif sayaç sayısı / toplam kayıt = 3.308 / 3.532 = **%93,66**. 224 satır çalışmadı. [53 dosyalık CSV](coverage-summary.csv) M12 ölçümünün dökümüdür. lib/main.dart ve sabit enum/renk tanımları içeren lib/features/leads/status.dart LCOV içinde yer almadı. Galeri ve sağlık bileşeni testleri dahildir. Bu ölçüm dal, Java, cihaz veya canlı kabul kapsamı değildir.

| Alan | Çalışan / ölçülen satır |
|---|---|
| Uygulama, tema, ortak bileşenler, galeri | 411 / 431 |
| Çekirdek, token ve HTTP | 91 / 92 |
| Sağlık bileşeni | 17 / 27 |
| Oturum | 303 / 325 |
| Dashboard | 245 / 265 |
| Müşteriler | 508 / 541 |
| Fırsatlar | 560 / 595 |
| Kullanıcı ve roller | 519 / 557 |
| Ekipler | 307 / 332 |
| Hesap ve denetim | 347 / 367 |

## Ders isterleri

| İster | Durum ve kanıt |
|---|---|
| Flutter / Dart | Karşılandı. pubspec.yaml, lib/main.dart ve yukarıdaki araç sürümleri |
| ≥15 anlamlı tablo | Karşılandı. V1__schema.sql içinde 15 CREATE TABLE. [İlişkiler](../04-database-integration.md) |
| ≥15 işlevsel ekran | Karşılandı. 19 hedef, dört düzenleme yolu ayrıca sayılmadı. account_test.dart rota eşleşmesi |
| Uzak backend | Karşılandı. api_config.dart HTTPS ve M06–M11 canlı okuma kanıtı |
| CRUD | Uygulandı, HTTP çiftleriyle geçti. customers_test.dart, leads_test.dart, teams_test.dart. Canlı A06–A15 açık |
| Authentication | Uygulandı. auth_test.dart geçerli, bozuk ve süresi dolmuş JWT, geri yükleme, çıkış. Canlı A17 açık |
| Authorization | Uygulandı. rota, eylem, sağlayıcı, 401/403 testleri. Canlı R1–R5 açık |
| Çoklu rol | Dört rol ve 35 izin. identity_test.dart ve rol matrisi. Gerçek hesap turu açık |
| Responsive | 320 piksel ve büyütülmüş metin örnekleri geçti. Tüm ekranların TalkBack ve cihaz matrisi U1 açık |
| Yükleme, hata, boş durum | Ortak bileşenler ve modül testlerinde geçti. Gerçek ağ kesintisi U2 açık |
| Android | Debug APK ve API 34 kurulumu geçti. Release kabulü ayrı |
| PDD | Günlük, ekran kataloğu, modül belgeleri, [yol haritası](../09-development-roadmap.md) güncel |
| İzlenebilirlik | [FR-01–16](../requirements-traceability.md) ile dosya ve kabul senaryosu eşleştirmeleri mevcut |

## Ekran incelemesi

Kod ve ilgili widget testleri incelendi. S01–02 bu derlemede cihazda açıldı. S03–19 için bu fazda aktif oturum yoktu. Önceki sürümün OWNER gözlemleri dört rolün yeni cihaz kabulü yerine geçmez. M10 canlı ekip listesi boş olduğundan S14 dolu veri kanıtı yerel testtir.

| Ekran | İncelenen davranış | Test dosyası |
|---|---|---|
| S01 Giriş | Alan hatası, gizli parola, bekleme, yönlendirme | auth_test |
| S02 Kayıt | Tekrar parola, 409 taslağı, klavye | auth_test |
| S03 Dashboard | Yetkili kısayollar, yükleme, boş, hata, yenileme, büyük yazı | dashboard_test |
| S04 Müşteriler | Gecikmeli arama, boş sonuç, hesap değişimi | customers_test |
| S05 Müşteri detayı | Notlar, silme iptali, bağlı fırsatta 409 | customers_test |
| S06 Müşteri formu | Oluşturma, düzenleme, taslak, klavye | customers_test |
| S07 Fırsatlar | Durum filtresi, liste ve yetki | leads_test |
| S08 Fırsat detayı | Durum, geçmiş, silme onayı | leads_test |
| S09 Fırsat formu | Tutar, seçim, dar ekran ve izin | leads_test |
| S10 Kullanıcılar | Hedef rol, pasifleştirme onayı | identity_test |
| S11 Kullanıcı formu | Parola, rol seçimi, kota ve düzenleme | identity_test |
| S12 Roller | Sabit izinler, kaydedilmemiş değişiklik, yeni onay | identity_test |
| S13 Ekipler | Sayfalama, boş ve hata ekranı | teams_test |
| S14 Ekip detayı | Üye seçimi, pasif aday, çıkarma ve silme | teams_test |
| S15 Ekip formu | Ad doğrulama, kayıt, çakışmada taslak | teams_test |
| S16 Abonelik | Kotalar, plan onayı, 409 | account_test |
| S17 Bildirimler | Sayfa ve okundu işlemleri, çift dokunma | account_test |
| S18 Profil | Salt okunur bilgiler, ad sınırları, çıkış iptali | account_test |
| S19 Denetim | Salt okunur zaman çizelgesi ve sayfa geçişi | account_test |

## Bulgular, düzeltmeler ve güvenlik sınırı

- Diğer menüsü örnek boş/yükleme/hata seçicilerini ve sağlık düğmesini gösteriyordu. Gerçek menü bağımsız Scaffold oldu. Tasarım galerisi testlerde kaldı.
- API istemcisi token olmadığında korumalı çağrıyı gönderebiliyordu. Şimdi ağa çıkmadan unauthorized döner. Public login, register ve health istisnaları korunur. Dashboard 403 testine açık test tokenı eklendi.
- Müşteri ve fırsat okuma sağlayıcıları izni yalnız ilk okumada denetliyordu. Artık açık dinleyiciler hesap ve ilgili izin değişimini izler. Yazma anındaki kontroller korunur.
- Rol kaydı hedef ve etki onayı olmadan ilerliyordu. Rol kodu ve eklenen/kaldırılan izin sayıları onayda görünür. Ara çalıştırmada bulunan menü sözdizimi hatası ve kapanan penceredeki taslak erişimi düzeltildi. Eski rol testi iptal ve onayla genişletildi.
- Dört yeni test grubu tek tek sayıldı. account_test.dart gerçek menü ve aynı karede iki dokunuşta tek PATCH, auth_test.dart çıkış sonrası yazma ve eski 401, session_isolation_test.dart aktif CRM dinleyicilerinin erişim kaybı. JWT süre aşımı, 403 döngüsü, zaman aşımı, validasyon ve CRUD yenileme mevcut testlerde tekrar çalıştı.
- lib ve Android uygulama kaynaklarında gömülü parola, özel anahtar, JWT veya istek gövdesi yazdıran günlük çağrısı görülmedi. Parola alanları varsayılan gizli. FlutterSecureStorage ile token saklanır. Yerel exp kontrolü ön kontroldür. İmza ve iptal sunucunun sorumluluğundadır. Çalışan cihazın bütün logları veya geçmiş Git revizyonları taranmadı.
- Varsayılan https://saasflow-api-jiz4.onrender.com/api/v1 adresi API_BASE_URL ile değişebilir. HTTPS zorunlu, otomatik yönlendirme kapalı, yollar sınırlandırılmış. Dağıtımda hedef alan adı ayrıca doğrulanmalı. Otomatik yazma tekrarı yok.
- Ana manifest INTERNET ister, allowBackup=false. Birleşik debug manifestinde ayrıca uygulamaya özel alıcı izni var. minSdk 24, targetSdk 36. İncelenen Java servislerinde yeni bir sözleşme engeli saptanmadı. Canlı sunucuda yetki denemesi yapılmadı.
- **M12 bulgusu (M13’te giderildi)** · O tarihte Gradle release için debug imzası seçiyordu. Yayın öncesi ayrı anahtar, gizli ayarlar, imza kontrolü, temiz kurulum ve güncelleme testi gerekir. Bu fazda imzalama, yayın, backend/web değişikliği veya canlı yazma yapılmadı.

## M12.2 · 31.12.2026

[Canlı kabul raporu](live-acceptance-report.md) · 32 senaryoda 31 başarılı, 1 başarısız (U1), 0 çalıştırılmadı. Otomatik testler 128/128 geçti.

İlk canlı turda U1 başarısız oldu. S06 ve S11 alan etiketleri kısaldı, S16 kullanıcı etiketi bölündü. Sonraki M12.3 ve M13 bölümleri düzeltme ve TalkBack tekrarlarını gösterir. İkinci fiziksel cihaz yerine bağımsız istemciler kullanıldı. Kapsam yeniden ölçülmedi.

## M12.3 — U1

31.12.2026 · Mevcut 128 test ve test/accessibility_test.dart içindeki 6 yeni regresyon testi geçti (134/134). LCOV satır kapsamı 3338/3559 (%93,79). S06, S11 ve S16 görsel kontrolleri 320×640 üzerinde %160 ve %200 ölçekte geçti. TalkBack çalıştırılmadı. U1 kısmen doğrulandı.

- `dart format lib test` tamamlandı. `flutter analyze` sorun bildirmedi.
- `flutter test --coverage` sonrası coverage/lcov.info içindeki pozitif sayaçlı DA satırları toplam DA satırlarına bölündü.
- `flutter build apk --debug` başarılı. Normal debug APK emülatöre kuruldu ve giriş ekranı açıldı.
- [U1 kanıtları ve kapsam sınırları](live-acceptance-report.md#m123--u1).

S11 ad → e-posta odak geçişi düzeltildi. Genişletilmiş altı widget testi uzun girişleri, klavye sırasını, Kaydet etiketini ve parola görünürlüğünü de kapsıyor.

## M13 · 31.12.2026

[İmzalı APK ve yayın kılavuzu](../deployment/android-release.md) · İmzalı release APK 31.12.2026 tarihinde doğrulandı. Pixel 4 (Android API 37, x86_64, emulator-5556) üzerinde ayrı ve geçici oturumda temiz kurulum yapıldı. API 34 üzerindeki mevcut debug uygulaması korunuyor. GitHub yayını sonraki M13.2 aşamasında yapıldı.

| Kontrol | Sonuç | Kanıt |
|---|---|---|
| Otomatik regresyon | Başarılı | flutter pub get, dart format lib test, flutter analyze ve flutter test. Son koşu 00:17 +134 All tests passed. Kapsam M12.3 ölçümüdür. |
| Üretim bağlantısı | Başarılı | Web paketinde mobil üretim adresi bulundu. Önceki zaman aşımından sonra /api/v1/health UP. PostgreSQL bağımlılıkları ve M12.2 W1–W6 ortak veriyi destekliyor. Canlı veritabanına doğrudan bağlanılmadı. |
| İmza | Başarılı | Eksik yerel yapılandırmada durdu. Yerel kurulum sonrası Gradle derlemesi ve apksigner verify v2 geçti. Sertifika yerel anahtarla eşleşti. V3 yok. |
| APK | Başarılı | 55.202.709 bayt. SHA-256 `085d69ef84c0e9642bcf55c5f7329ee666d6ae1d2c3b2d605db88cfee2912635`. Kurulan base.apk ile dağıtım kopyası eşit. ARMv7, ARM64, x86_64 kütüphaneleri pakette. Yalnız x86_64 üzerinde çalıştırıldı. |
| Güvenlik | Başarılı (incelenen kapsam) | INTERNET mevcut, debuggable, allowBackup ve açık HTTP kapalı. FlutterSecureStorage JWT saklıyor. Gömülü parola, hassas log veya aktif önizleme rotası saptanmadı. APK içinde keystore veya key.properties bulunmadı. Git gizli dosya kontrolü geçti. |
| Soğuk başlangıç | Başarılı | [Giriş ekranı](evidence-m13/rlogin.png) ilk başlatma 6435 ms, ikinci 1997 ms. |
| TalkBack 17 | Kısmi | Servis bağlıyken klavye odağı [e-posta](evidence-m13/tbtab2.png) → [parola](evidence-m13/tbtab3.png) → [görünürlük](evidence-m13/tbtab4.png) → [giriş](evidence-m13/tbtab5.png). Ses içeriği ve tüm ekranlar doğrulanmadı. Ayarlar geri yüklendi. |
| Oturumlu cihaz kabulü | Başarılı | Kullanıcı girişinden sonra Dashboard ve sayaçlar, Customers ve Leads sekmelerinde sunucu sonuçları, durum filtresi ve Diğer menüsü doğrulandı. Kişisel veriler saklanmadı. |
| Oturum geri yükleme | Başarılı | Süreç zorla durdurulup yeniden açıldığında tekrar giriş gerekmeksizin Dashboard ve sayaçlar yüklendi. Diğer oturumları etkileyebileceğinden çıkış ve süre aşımı bu sürümde yeniden denenmedi. |
| Erişilebilirlik | Kısmi | TalkBack ile [S06 e-posta](evidence-m13/s06tb2.png) ve [S11 parola tekrar](evidence-m13/s11tb2.png) alanlarına odaklanıldı. S16 kullanıcı etiketi ve kullanım değeri erişilebilirlik ağacında görüldü. Formlar gönderilmedi. |
