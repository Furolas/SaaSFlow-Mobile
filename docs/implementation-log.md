# Mobil uygulama günlüğü

## 2026-12-29 · M01.2 Mobil PDD dokümantasyonu

Görev kaynağı M01.2 kullanıcı talimatı ve önceki mobil analiz. İncelenen backend revizyonu 013c4bec79dcda909464e11ce6593c2bfd09567a. git rev-parse HEAD ile doğrulandı. rg ve Get-Content ile ortak belgeler, DTO, controller, RolePolicy, servis kontrolleri ve migration sözleşmesi karşılaştırıldı.

Teslim edilenler: 01–09 proje, ekran, mimari, veri, UX, yetki, API, test ve yol haritası belgeleri; requirements-traceability.md; bu günlük; prompts/02-project-setup.md. modules/ için içerik planı yol haritasındadır. Ortak belge değişiklikleri kök uygulama günlüğünde kayıtlıdır.

Kararlar: Android kaynakları mobile/, PDD docs/mobile/. Mobil kayıt dönen Session ile oturum açar. EMPLOYEE/VIEWER takım, plan ve abonelik detayını açamaz. Ekran ve test durumları planlandı olarak kaydedildi. M02 kurulumunun girdileri hazır. SDK, cihaz, APK, uzak bağlantı ve çalışma zamanı testleri bu belge fazında sınanmadı.

## 2026-12-29 · Ayrı mobil depo kararı

M01.2 yerleşim kararının yerini bağımsız Mobil-SaaS deposu aldı. On iki belge docs/ dizinine kopyalandı ve ilk kopyaların SHA-256 değerleri kaynakla eşleşti. Paylaşılan kaynak bağlantıları YMG-SaaS revizyonuna sabitlendi. M02 Flutter kurulumunun çalışma dizini Mobil-SaaS köküdür. Bu taşıma sırasında Flutter kurulumu veya uygulama testi çalıştırılmadı.

## 2026-12-29 · M02 Flutter Android kurulumu

`git rev-parse --show-toplevel` ile Mobil-SaaS kökü doğrulandı. Başlangıçta `git status --short` boştu. `flutter create --platforms=android --org com.saasflow --project-name saasflow_mobile --no-pub .` ile Android iskeleti oluşturuldu.

- Flutter 3.47.7 stable, Dart 3.13.5, Android SDK 37.0.0 ve OpenJDK 25.0.3 kullanıldı. `flutter doctor -v` Android araç zincirini ve lisansları doğruladı. Windows masaüstü hedefi için Visual Studio eksik.
- `lib/main.dart` ve `lib/app/app.dart` minimal Material 3 başlangıç ekranını açıyor. `lib/core/config/api_config.dart` ortama ait HTTPS adresini `API_BASE_URL` derleme tanımından alıyor. Kullanım örneği README.md içinde. core ve features altında PDD'deki alanlar için dizinler ayrıldı.
- Android Gradle dosyaları, MainActivity, manifestler ve kaynaklar oluşturuldu. Uygulama kimliği `com.saasflow.saasflow_mobile`, görünen ad SaaSFlow. Ana manifest INTERNET iznini içeriyor.
- pubspec.yaml ve pubspec.lock ile çalışma zamanında Flutter SDK, geliştirmede SDK'dan flutter_test ve flutter_lints 6.0.0 kullanılıyor. `flutter pub get` başarılı. Dört geçişli paketin daha yeni sürümü mevcut SDK/paket kısıtlarının dışında. Dio, Riverpod, GoRouter ve Secure Storage ilk kullanılacakları faza bırakıldı.
- `dart format lib test` dört dosyayı biçimlendirdi. İkinci kontrolde değişiklik sıfır. `flutter analyze` sorun bulmadı. `flutter test` başlangıç ekranındaki SaaSFlow metnini doğruladı (1 geçti).
- `flutter devices` ilk kontrolde Android cihaz bulamadı. Çevrimdışı emulator-5554 için yeniden bağlantı denendi. İkinci yerel AVD Pixel_4 açılınca emulator-5556, Android 17 (API 37) olarak listelendi.
- Kök ve Android .gitignore kuralları kontrol edildi. `git check-ignore` derleme çıktısını, Dart önbelleğini ve Android local.properties dosyasını doğruladı.
- Genel `flutter build apk --debug` komutu, ARMv7 Flutter motoru indirmesinde ağ zaman aşımı nedeniyle yeniden denemeden sonra kod 1 ile sonlandı. `flutter build apk --debug --target-platform android-x64` geçici Kotlin indirme hatasından sonra başarılı oldu (kod 0). Emülatör için teslim APK'sı `build/app/outputs/flutter-apk/app-debug.apk` (63.115.162 bayt).
- `flutter run --no-resident -d emulator-5556 --use-application-binary=build/app/outputs/flutter-apk/app-debug.apk` başarılı (kod 0). Android ön plandaki etkinliği com.saasflow.saasflow_mobile/.MainActivity olarak bildirdi ve UI Automator başlangıç ekranında SaaSFlow erişilebilirlik etiketini okudu.

## 2026-12-30 · M03 SaaSFlow mobil tasarım sistemi

Merkezi Material 3 teması lib/app/theme.dart, on iki ortak bileşen lib/app/components.dart ve geçici dört sekmeli galeri lib/app/preview.dart içinde oluşturuldu. app.dart galeriyi açar. UI kılavuzu güncellendi ve görev docs/prompts/03-design-system.md altında kaydedildi. Ayrı CRM referans görseline erişilemediği için kullanıcı paleti ve yüzey kuralları esas alındı. Önizleme yerel bileşen durumları kullanır.

Dart biçimlendirmesi sekiz dosyada tamamlandı. Flutter analyze temiz ve flutter test sonucu 3/3 geçti. test/design_preview_test.dart arama, durum geçişleri, tekrar deneme, 320 piksel genişlikte iki kat yazı ölçeği, klavye ve onay/iptal davranışını sınar. Android 17 Pixel_4 emülatöründe flutter run --no-resident -d emulator-5556 başarılı. Koyu özet ile açık form ekran görüntüleri incelendi. Açık form için Android durum çubuğu ikon kontrastı düzenlendi. Mevcut SDK ve paketlerle derlendi.

## 2026-12-30 · M04 REST API ve veri katmanı

Görev docs/prompts/04-api-integration.md içinde kayıtlı. Dio 5.12.0 ve flutter_riverpod 3.5.0 eklendi. API_BASE_URL derleme tanımı development ve production adreslerini seçer. Varsayılan HTTPS adresi https://saasflow-api-jiz4.onrender.com/api/v1.

lib/core/http/api_client.dart beş HTTP metodunu, JSON, isteğe bağlı Bearer ve iptali sağlar. Bağlantı/gönderim/yanıt zaman aşımı sırasıyla 20/30/90 saniyedir. İstemci yönlendirme izlemez, yazmayı otomatik tekrarlamaz ve istek içeriğini loglamaz. api_models.dart sayfa, kota, health, alan hatası ve ortak hata tiplerini içerir. lib/features/health altında repository, Riverpod sağlayıcıları ve More sekmesinden başlatılan sağlık kontrolü bulunur. Token okuyucu sonraki oturum katmanı için değiştirilebilir.

flutter pub get başarılı. dart format lib test son kontrolünde 14 dosyada 0 değişiklik. flutter analyze sonucu “No issues found!” (11,9 sn). flutter test sonucu “+16: All tests passed!” (13 yeni API testi, 3 mevcut widget testi). İstemci testleri yerel Dio adaptörüyle yürütüldü.

Canlı GET /health ilk denemelerde zaman aşımına uğradı (curl 90 saniyede 0 bayt). Sonraki istekte 14,5 saniyede HTTP 200 ve gerçek gövde {"status":"UP"} alındı. dart run tool/health_smoke.dart mobil HealthRepository üzerinden ayrıca “GET /health: UP” üretti (çıkış 0). Canlı ortamda yalnız herkese açık sağlık kontrolü çalıştırıldı.

## M05 · Kimlik doğrulama ve yetkilendirme · 30 Aralık 2026

[Görev ve kabul kriterleri](prompts/05-authentication.md) bu teslimatın faz sırasını belirler. Yerel YMG-SaaS 92ecdf4 revizyonunda IdentityDtos ve IdentityService incelendi. flutter_secure_storage 11.2.0 ve go_router 18.2.1 eklendi. Dio 5.12.0 ve flutter_riverpod 3.5.0 yeniden kullanıldı.

S01 ve S02, POST /auth/login ve POST /auth/register yanıtındaki profili kullanır. Sadece erişim anahtarı güvenli depoya yazılır. Açılışta JWT süresi denetlenir ve GET /auth/me tamamlanana kadar içerik gizlenir. Süre dolumu veya korumalı 401 oturumu temizler. 403 profil yenilemesini bir kez tetikler. Ağ kesintisinde açılış yeniden denenebilir. More menüsünde profil, izinli hedefler ve tüm cihazları etkileyen onaylı POST /auth/logout yer alır. Uzak iptal doğrulanamazsa yerel temizlikten sonra uyarı gösterilir. M03 önizlemesi korumalıdır.

- flutter pub get başarılı. dart format lib test son çalıştırmada 20 dosya taradı, değişiklik yok. flutter analyze bulgu vermedi. flutter test toplam 31/31 geçti. Önceki 16 senaryo korundu, iki önizleme testi doğrudan DesignPreview ile çalıştırıldı. test/auth_test.dart 15 yeni senaryoda yerel Dio adaptörü ve taklit güvenli depo kullandı.
- flutter build apk --debug --no-pub ile build/app/outputs/flutter-apk/app-debug.apk üretildi. Android derlemesi Platform 35 ve CMake 3.22.1 kurdu. Pixel 3a API 34 x86_64 emülatöründe 1080×2220 çözünürlükte giriş, kayıt, parola tekrarı odağı ve klavye açıkken kaydırarak kayıt düğmesine erişim gözlendi.
- Canlı GET /health ve kimlik bilgisiz GET /auth/me ilk 95 saniyede zaman aşımına uğradı. Tekrarda sırasıyla 200 UP ve 401 döndü. Üretimde hesap oluşturulmadı. Gerçek hesapla giriş, kayıt, güvenli depodan tekrar açılış ve iki cihazda iptal ayrılmış ortamda doğrulanmayı bekliyor.

## M06 · Dashboard · 30 Aralık 2026

[Görev](prompts/06-dashboard.md) ve [S03 modül notu](modules/dashboard.md). Java CrmDtos.Dashboard ve ObservabilityService kaynaklarıyla altı durum ve dört kota doğrulandı. lib/features/dashboard altında dashboard.dart, repository.dart, providers.dart, cards.dart ve screen.dart eklendi. lib/app/app.dart korumalı Dashboard rotasını gerçek ekrana bağlar. Mevcut bağımlılıklar kullanıldı.

- M05 oturumuyla GET /dashboard üzerinden şirket özeti okundu. Android API 34 emülatöründe 1080×2220 çözünürlükte güncelleme sonrası oturum geri yüklendi. Karşılama, dört sayaç, altı durumlu halka, dört kullanım çubuğu, hızlı işlemler ve yüzen gezinme görüldü. Çekerek yenileme göstergesi açıldı ve veriler yeniden görüntülendi. Bildirimler mevcut önizleme rotasını kullanır.
- İlk testte çıkış sonrası önceki AsyncValue verisinin tutulduğu görüldü. Şirket ve kullanıcı anahtarlı otomatik kapanan sağlayıcıya geçildi. Çıkış, hesap değişimi ve izin kaybı testleri geçti.
- dart format lib test son kontrolde 26 dosyada 0 değişiklik bildirdi. flutter analyze bulgu vermedi. flutter test -r expanded ile 31 mevcut ve test/dashboard_test.dart içindeki 10 yeni test geçti (41/41). flutter build apk --debug --no-pub başarılı. Son APK build/app/outputs/flutter-apk/app-debug.apk emülatöre kuruldu.
- Canlı kontrol bir hesapla sınırlıydı. Şirket değişimi, boş CRM, hata, izinsiz erişim ve 320×640 ekranda iki kat yazı ölçeği test çiftleriyle denendi. Üretime deneme verisi eklenmedi.

## M07 · Müşteriler ve müşteri notları · 30 Aralık 2026

[Görev](prompts/07-customers.md) ve [modül sözleşmesi](modules/customers.md). Java CrmDtos, CustomerController, CustomerService, CustomerRepository, Pagination ve hata eşlemeleri incelendi. M03 bileşenleri, M04 Dio istemcisi, M05 oturum izinleri ve M06 özet sağlayıcısı kullanıldı.

lib/features/customers altında models, repository, providers, widgets, list, detail, form ve notes dosyaları eklendi. Korumalı navigasyon ve Dashboard hızlı işlemleri gerçek müşteri rotalarına bağlandı. Dört müşteri izni ve üç not izni işlem bazında denetlenir. Not silme ayrıca yazarlık veya yönetici rolü gerektirir.

- dart format lib test son çalıştırmada 35 dosya ve 0 değişiklik bildirdi. flutter analyze bulgu vermedi. flutter test -r expanded sonucu 55/55 başarılı. Önceki 41 senaryoya test/customers_test.dart içinde 14 test eklendi. İstekler yerel Dio adaptörüne yönlendirildi. Yetkiler, sekiz uç, arama, sayfalama, hata ve tekrar, iki tür 409, form ve not işlemleri, hesap izolasyonu, 320×640 ekranda 1,6 kat yazı ve klavye senaryosu geçti.
- flutter build apk --debug --no-pub başarılı. build/app/outputs/flutter-apk/app-debug.apk Android API 34 emülatörüne kuruldu. Mevcut oturumla Dashboard kısayolları, müşteri listesi, ad araması, detay, boş notlar, oluşturma ve önceden doldurulmuş düzenleme formu incelendi. Açık detay kartında müşteri adının kontrastı düzeltildi ve son APK üzerinde doğrulandı.
- Canlı müşteri ve not işlemleri yalnız GET ile sınandı. Yazma kabulü için onaylanmış ayrı test kayıtları bekleniyor. İki şirket ve iki farklı not yazarıyla canlı izolasyon, kota ve bağlı satış fırsatı çatışmaları bu kapsamdadır.

## M08 · Satış fırsatları ve aktiviteler · 30 Aralık 2026

[Görev](prompts/08-leads.md) ve [modül notu ile canlı kabul planı](modules/leads.md). CrmDtos, LeadController, LeadService, IdentityService ve Pagination ile sözleşmeler kontrol edildi. lib/features/leads içinde models, status, repository, providers, list, detail ve form eklendi. Dashboard renkleri ve etiketleri ortak durum tanımına bağlandı. M07 müşteri seçimi, sayfalama ve açık sayfa düzeni yeniden kullanıldı.

- Android API 34 emülatöründe mevcut oturumla bir canlı fırsat ve bağlı müşteri okundu. İletişime geçildi filtresinde boş liste, detayda Yeni durumu ve boş aktivite geçmişi gözlendi. Düzenleme formu mevcut değerleri yükledi. Yeni formda şirket müşteri ve aktif kullanıcı seçicileri açıldı. Uygulama üzerinden canlı yazma yapılmadı.
- İlk derlemedeki yinelenen rota kontrolü giderildi. İlk widget testlerindeki başlangıç rotası test profiline göre düzeltildi. Son dart format lib test kontrolünde 43 dosyada 0 değişiklik, flutter analyze sonucunda 0 bulgu. flutter test -r expanded ile 55 mevcut ve 15 yeni test geçti (70/70). Testler yerel Dio adaptörü ve Riverpod ikameleriyle çalıştı. Dar ekran testi 320×640 ve 1,6 kat yazı kullandı.
- flutter build apk --debug --no-pub başarılı. Çıktı build/app/outputs/flutter-apk/app-debug.apk. Canlı okuma sonrası DTO ayrımı ve ortak durum tanımı düzenlendi, analiz, tüm testler ve APK derlemesi tekrar çalıştırıldı.
- Canlı oluşturma, atama, düzenleme, durum geçişi, aktivite, kota, iki şirket ve onaylı silme kabulü ayrılmış test kayıtlarıyla yapılacak.

## M09 · Kullanıcı, rol ve izin yönetimi · 30 Aralık 2026

[Görev](prompts/09-users-and-roles.md) · [Kullanıcılar](modules/users.md) · [Roller](modules/roles.md). Java IdentityDtos, IdentityService, UserController, RoleController, RolePolicy ve UserQuota incelendi. lib/features/identity içinde models, repository, policy, providers, users, form ve roles dosyaları eklendi. M08 sorumlu seçimi aynı UserRepository ve usersProvider üzerinden aktif üyeleri gösteriyor. Önceki seçici testinde sentetik yanıt UserView sözleşmesindeki eksik alanlarla tamamlandı.

- Diğer menüsünden S10–S12 açılır. Düzenleme hedefi, atanabilir roller ve kendi hesabını değiştirme engeli denetlenir. Oluşturmada başlangıç rolü VIEWER olarak seçildi. Başarılı rol güncellemesi katalog ve dizin verilerini yeniler, mevcut profili /auth/me ile tekrar okur. Diğer cihazlar ön plana döndüğünde veya 403 aldığında izinleri tekrar doğrular.
- Son dart format lib test çalıştırması 51 dosya, 0 değişiklik. flutter analyze bulgu vermedi. flutter test -r expanded ile 70 önceki ve 16 yeni test geçti (86/86). test/identity_test.dart yerel Dio adaptörü ve Riverpod ikameleri kullanır. flutter build apk --debug --no-pub başarılı. build/app/outputs/flutter-apk/app-debug.apk API 34 emülatörüne kuruldu.
- Canlı GET /users, /roles ve /permissions ile bir aktif OWNER ve dört rol okundu. Mevcut şirkette OWNER 35, ADMIN 33, EMPLOYEE 17, VIEWER 10 izin taşıyordu. OWNER işlemleri gizliydi. VIEWER görünümünde dört kişisel izin işaretli ve kilitliydi. Yeni kullanıcı formu açıldı. Bu gözlemler ilgili şirketin o anki durumudur.
- Canlı kullanıcı ve rol yazması yapılmadı. Düzenleme, pasifleştirme, yeniden etkinleştirme, kota, rol atama, izin değişikliği ve ikinci oturumun etkilenmesi için ayrı kabul senaryoları modül belgelerine kaydedildi.

## M10 · Ekip ve üyelik yönetimi

[Görev](prompts/10-teams.md) · [Ekipler ve canlı kabul planı](modules/teams.md)

- S13–S15 için lib/features/teams altında models, repository, providers, screens ve detail eklendi. Diğer menüsü ve Dashboard ekip rotalarına bağlandı. M09 kullanıcı dizini ve rol tavanları yeniden kullanıldı.
- dart format lib test son geçişte 57 dosya, 0 değişiklik. flutter analyze temiz. flutter test -r expanded ile 86 önceki ve 18 yeni test geçti (104/104). test/teams_test.dart yerel HTTP adaptörüyle sayfalama, DTO, yazma, hata, yetki, dar ekran ve hesap izolasyonunu sınadı.
- flutter build apk --debug --no-pub başarılı. build/app/outputs/flutter-apk/app-debug.apk Android API 34 emülatörüne kuruldu. Diğer → Takımlar ve Dashboard → Ekip listesi üzerinden canlı GET /teams boş döndü. Dashboard ekip sayısı 0 ve kullanım 0/2 idi. Yeni ekip formu açılıp kaydetmeden kapatıldı.
- Canlı ekip kimliği olmadığı için detay ve üye dizisi canlı doğrulanamadı. Test kaydı oluşturulmadı. Canlı CRUD ve üyelik kabulü ayrı bekliyor.

## M11 · Abonelik, bildirimler, profil ve denetim

[Görev](prompts/11-remaining-modules.md) · [Abonelik](modules/subscription.md) · [Bildirimler](modules/notifications.md) · [Profil](modules/profile.md) · [Denetim](modules/audit-logs.md)

CrmDtos, IdentityDtos, SubscriptionService, ObservabilityService, IdentityService, RolePolicy ve Pagination kontrol edildi. lib/features/account içinde modeller, üç repository, sağlayıcılar, ortak sayfa ve dört ekran eklendi. Dashboard ve Diğer bağlantıları gerçek rotaları açar. Profil M05 oturumunu kullanır. Dashboard testindeki eski bildirim önizleme etiketi gerçek erişilebilirlik etiketiyle değiştirildi.

### Navigasyon kontrolü

GoRouter eşleşmesi ve açık/kapalı oturum yönlendirmesi test/account_test.dart içinde 19 hedef ve dört ek düzenleme yolu için kontrol edildi. İşlevler, API ve yetkiler ilgili modüllerin kodları ve testleri üzerinden incelendi. Oluşturma ve düzenleme aynı formdur.

| Ekran | Rota | API ve erişim |
|---|---|---|
| S01 Giriş | /login | POST /auth/login, açık |
| S02 Kayıt | /register | POST /auth/register, açık |
| S03 Dashboard | /dashboard | GET /dashboard, dashboard.read |
| S04 Müşteriler | /customers | GET /customers, customers.read |
| S05 Müşteri detayı | /customers/:id | GET ve DELETE, notes işlemlerinde ilgili izin ve yazarlık |
| S06 Müşteri formu | /customers/new ve /customers/:id/edit | POST ve PUT, customers.create veya okuma ve güncelleme |
| S07 Fırsatlar | /leads | GET /leads, leads.read |
| S08 Fırsat detayı | /leads/:id | GET ve DELETE, durum PATCH ve etkinlikler ilgili izinle |
| S09 Fırsat formu | /leads/new ve /leads/:id/edit | POST ve PUT, create ile müşteri okuma veya read ve update |
| S10 Kullanıcılar | /users | GET /users, users.read ve pasifleştirmede hedef kuralı |
| S11 Kullanıcı formu | /users/new ve /users/:id/edit | POST ve PUT, users.create/update ve rol hiyerarşisi |
| S12 Roller | /roles | GET /roles ve /permissions, izin değişimi OWNER ve roles.update |
| S13 Ekipler | /teams | GET /teams, teams.read |
| S14 Ekip detayı | /teams/:id | GET ve DELETE, üyeliklerde teams.members.manage, adaylarda users.read |
| S15 Ekip formu | /teams/new ve /teams/:id/edit | POST ve PUT, teams.read ile create/update |
| S16 Abonelik | /subscription | GET /plans ve /subscription, PUT için OWNER ve subscription.update |
| S17 Bildirimler | /notifications | GET ve iki PATCH, notifications.read/update |
| S18 Profil | /profile | GET ve PATCH /auth/me, profile.read/update, POST /auth/logout |
| S19 Denetim | /audit | GET /audit-logs, audit.read ve OWNER/ADMIN |

### Doğrulama

- dart format lib test son geçişinde 65 dosya, 0 değişiklik. flutter analyze bulgu vermedi. flutter test -r expanded ile 104 mevcut ve 20 yeni test geçti (124/124). Yazma istekleri yerel Dio adaptörüyle sınandı.
- flutter build apk --debug --no-pub başarılı. build/app/outputs/flutter-apk/app-debug.apk Android emülatörüne kuruldu. 30.12.2026 tarihinde yeniden giriş sonrası OWNER ile S16–S19 salt okunur doğrulandı.
- Diğer → Abonelik ekranında FREE planının kullanıcı 1/3, müşteri 1/20, fırsat 1/10 ve ekip 0/2 kullanımı Dashboard ile eşleşti. PRO kataloğunda aynı sırayla 10, 100, 50 ve 10 limitleri görüldü.
- Dashboard zilinden açılan listede iki yeni atama bildirimi görüldü. Profil avatarından açılan sayfada şirket, OWNER rolü ve izinler görüntülendi. Aşağı çekerek profil yenilendi.
- Diğer → Denetim kayıtlarında LOGOUT, CREATE ve UPDATE işlemleri en yeniden eskiye, aktör ve kayıt kimliğiyle görüntülendi.
- Canlı yazma yapılmadı. Plan, bildirim, profil, çoklu cihaz çıkışı ve şirket izolasyonu kabul adımları ilgili modül belgelerinde yer alır.

## M12 · Son test ve kabul doğrulaması

[Görev](prompts/12-final-testing.md) · [Nihai rapor](testing/final-test-report.md) · [Kabul](testing/acceptance-test-plan.md) · [Roller](testing/role-permission-matrix.md) · [LCOV özeti](testing/coverage-summary.csv)

- M01–M11 PDD, FR-01–16, 19 rota, 15 tablo, Java servis kontrolleri ve Android yapılandırması incelendi. flutter pub get başarılı. İlk koşuda 124/124 test ve 3.279/3.504 satır.
- Gerçek Diğer menüsü galeriden ayrıldı. Tokensız korumalı çağrı durduruldu. Müşteri ve fırsat okuma sağlayıcıları hesap ve yetki değişimlerine bağlandı. Rol izni değişikliklerine hedef ve etki onayı eklendi. Ara çalıştırmadaki sözdizimi, kapanış sırasında taslak erişimi ve analiz uyarısı düzeltildikten sonra kontroller tekrarlandı.
- Son dart format lib test 66 dosya, 0 değişiklik. flutter analyze temiz. flutter test --coverage -r expanded 128/128, 3.308/3.532 satır (%93,66). flutter build apk --debug başarılı. API 34 emülatöründe giriş, kayıt, açık klavyede kaydırma ve girişe dönüş gözlendi.
- M12 cihazında oturum kapalıydı. Canlı yazma, dört rolle kabul ve web senkronizasyon turu çalıştırılmadı. Release yapılandırması debug anahtarını kullanıyor. İmza ve dağıtım ayrı aşamadır.

## M12.2 · 31.12.2026

[Canlı kabul raporu](testing/live-acceptance-report.md) · 32 senaryoda 31 başarılı, 1 başarısız (U1), 0 çalıştırılmadı. Otomatik testler 128/128 geçti.

Android API 34, Chrome ve canlı REST API ile 149f1497 koşusu tamamlandı. Alpha PRO üzerinden dört role çıkarıldı. Kota reddi doğrulandıktan ve kullanım kontrol edildikten sonra FREE geri yüklendi. İki sentetik şirkette CRM ve ekip sayaçları sıfırlandı. Üç ek hesap pasifleştirildi. İki şirket, hesaplar, bildirimler ve denetim geçmişi kaldı.

## M12.3 — U1

31.12.2026 · Ortak LabeledField etiketi, kullanıcı formunda parola tekrar odağı ve ayırt edilebilir görünürlük açıklamaları eklendi. Abonelikte kullanım ile plan limitleri dar alanda alt satıra geçiyor. Mevcut 128 test ve test/accessibility_test.dart içindeki 6 yeni regresyon testi geçti (134/134). LCOV satır kapsamı 3338/3559 (%93,79). S06, S11 ve S16 görsel kontrolleri 320×640 üzerinde %160 ve %200 ölçekte geçti. TalkBack çalıştırılmadı. U1 kısmen doğrulandı. Analiz ve debug derlemesi başarılı. Canlı veri değişmedi. [Kanıtlar](testing/live-acceptance-report.md#m123--u1).

S11 ad → e-posta odak geçişi düzeltildi. Genişletilmiş altı widget testi uzun girişleri, klavye sırasını, Kaydet etiketini ve parola görünürlüğünü de kapsıyor.

## M13 · 31.12.2026

SaaSFlow 1.0.0+1 için özel imza yapılandırması, uyarlanabilir ikon, açılış ekranı ve paketleme betikleri hazırlandı. Üretim adresiyle release derlendi. apksigner v2, sertifika eşleşmesi, üç ABI ve 134 test geçti. Kurulan APK özeti yayın kopyasıyla aynı.

İmzalı release APK 31.12.2026 tarihinde doğrulandı. Pixel 4 (Android API 37, x86_64, emulator-5556) üzerinde ayrı ve geçici oturumda temiz kurulum yapıldı. API 34 üzerindeki mevcut debug uygulaması korunuyor. Bu aşamada yayın yapılmadı. M13.2 kaydı aşağıdadır. [Kılavuz](deployment/android-release.md) · [Test kanıtları](testing/final-test-report.md)

M13 emülatör kabulünde kullanıcı girişi, canlı Dashboard, müşteri ve fırsat listeleri, alt menü ve yeniden başlatma sonrası oturum geri yükleme geçti. Testler salt okunur yürütüldü. TalkBack ile giriş ve form odağı sınandı. Sesli duyurular ve fiziksel telefon kurulumu doğrulanmadı.

## M13.2 · GitHub yayını · 31.12.2026

[Onaylı yayın görevi](prompts/13-2-publication.md) · [v1.0.0](https://github.com/Furolas/SaaSFlow-Mobile/releases/tag/v1.0.0) · [APK](https://github.com/Furolas/SaaSFlow-Mobile/releases/download/v1.0.0/SaaSFlow-1.0.0.apk) · [SHA-256](https://github.com/Furolas/SaaSFlow-Mobile/releases/download/v1.0.0/SaaSFlow-1.0.0.apk.sha256)

Yerel ve uzak main 4919f69 revizyonunda eşleşti. Önceden v1.0.0 etiketi veya yayını yoktu. apksigner ve sertifika eşleştirmesi geçti. GitHub CLI bulunmadığı için REST API ile taslak oluşturuldu. İki dosya doğrulandıktan sonra SaaSFlow v1.0.0 yayımlandı. Oturumsuz indirmelerde APK ve checksum dosyaları yerel kopyalarla eşleşti. Fiziksel telefonda açılışı proje sahibi doğruladı.

## M14 · Akademik teslim · 31.12.2026

[Görev](prompts/14-final-delivery.md) · [İster ve kanıt listesi](final-delivery-checklist.md) · [Nihai test raporu](testing/final-test-report.md)

README ve PDD güncellendi. M01/M01.2, M12.2 ve M13.2 için geriye dönük görev özetleri eklendi. Önceki planlar ve gerçekleşen sonuçlar ayrıldı. M12.3 kapsam dosyası yeniden toplandı. Yayın sayfası, APK ve checksum HTTP 200 döndürdü. Uzak etiket 4919f69 ile eşleşti.

İzlenen 220 dosyanın yolları, metinlerdeki gizli bilgi örüntüleri ve 74 ekran görüntüsü incelendi. Keystore, yerel imza dosyası, gerçek parola, JWT, API anahtarı, kişisel kullanıcı kaydı veya derleme önbelleği saptanmadı. Testlerde örnek değerler, görsellerde sentetik hesaplar ve kayıt kimlikleri bulunuyor. Bu inceleme geçmişin tamamını kapsayan adli bir denetim değildir.

flutter analyze bulgusuz, flutter test 134/134. git diff --check boşluk hatası bildirmedi. Windows satır sonu dönüşüm uyarıları görüldü. git status yalnız README ve docs altında belge değişikliği gösterdi. Kod, SDK, etiket ve yayın paketleri değişmedi. Commit ve push yapılmadı.
