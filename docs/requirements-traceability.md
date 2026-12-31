# Gereksinim izlenebilirliği

FR kimlikleri [ortak gereksinimler](https://github.com/Furolas/SaaSFlow/blob/92ecdf4115d695e3daa3cc6ff26f5b67f9ad800a/docs/requirements.md), S kimlikleri [ekran kataloğu](02-functional-requirements.md) ile aynıdır. HTTP yolları /api/v1 altındadır. İzinlerde ortak önek kısaltılmıştır. Durum mobil teslimata aittir. Her satırın cihaz, backend revizyonu ve gözlenen sonuç kaydı uygulama fazında eklenir.

| FR | Ekran | Tablolar | Endpoint | Permission | İş kuralı | Test senaryosu | Kabul kriteri | Uygulama durumu |
|---|---|---|---|---|---|---|---|---|
| FR-01 | S02 | companies, users, roles, permissions, role_permissions, subscriptions, plans | POST /auth/register | Açık | Şirket, OWNER ve FREE atomik | Aynı e-posta ile ikinci kayıt | İlk istek 201, ikincisi 409 | M05 · S02 emülatörde incelendi. 201 oturumu ve 409 taslağı test çiftiyle geçti. Uzak çift kayıt bekliyor. |
| FR-02 | S01, S18 | users, roles, companies, role_permissions | POST /auth/login, POST /auth/logout, GET/PATCH /auth/me | profile.read/update; logout oturum | Aktif hesap, sürümlü token | İki cihazla giriş ve logout | İki eski token da 401 alır | M05 · S01, profil okuma, saklama, süre ve çıkış testleri geçti. M11 · [Profil](modules/profile.md) PATCH, Dashboard ad senkronizasyonu ve çıkış iptali test edildi. OWNER profili ve izinleri canlı yenilendi. Canlı iki cihaz kabulü bekliyor. |
| FR-03 | S03–S19 | companies, users, roles, role_permissions, permissions, hedef kaynak | GET /auth/me, GET /customers/{id} | profile.read, customers.read; her eylemin kendi izni | Tenant principal'dan gelir | Başka şirketin müşterisini oku; izni kaldır | Yetkili sorguda yabancı kayıt 404, yetkisiz sorguda 403 | M05 · Dört rol, menü, korumalı rota, 401 ve 403 senaryoları geçti. M06 · Dashboard rota ve sağlayıcı izin kontrolü, şirket değişimi ve çıkışta veri temizliği test edildi. M07 · Kullanıcı ve şirket değişimi ile önceki hesaptan yazma engeli test edildi. İki şirketle canlı CRM kabulü bekliyor. |
| FR-04 | S04–S06 | customers, leads, customer_notes | GET/POST /customers, GET/PUT/DELETE /customers/{id} | customers.read/create/update/delete | Şirket içinde benzersiz e-posta; bağlı lead silmeyi engeller | Bağlı müşteriyi sil | 409 sonrası müşteri listede kalır | M07 · [S04–S06](modules/customers.md) liste, arama ve detay canlı okundu. CRUD, taslak ve 409 test çiftleriyle geçti. Canlı yazma kabulü bekliyor. |
| FR-05 | S05 | customers, customer_notes, users | GET/POST /customers/{id}/notes, DELETE /customers/{id}/notes/{noteId} | notes.read/create/delete | Yazar veya yönetici silebilir | İki EMPLOYEE ile not oluştur/sil | Diğer yazarın notu korunur | M07 · Canlı boş not listesi görüldü. Not ekleme, sayfalama, silme ve sahiplik testleri geçti. İki gerçek yazarla kabul bekliyor. |
| FR-06 | S07–S09 | leads, customers, users | GET/POST /leads, GET/PUT/DELETE /leads/{id}, PATCH /leads/{id}/status | leads.read/create/update/delete; users.read başka atama | Aynı şirket, aktif sorumlu, geçerli tutar | Kendine ve başka kullanıcıya atama | users.read olmayan EMPLOYEE yalnız kendi/boş atamayı gönderir | M08 · [S07–S09](modules/leads.md) liste, filtre, detay ve seçiciler canlı okundu. CRUD ve atama test çiftleriyle geçti. Canlı yazma bekliyor. |
| FR-07 | S08 | leads, lead_activities, users | GET/POST /leads/{id}/activities, PATCH /leads/{id}/status | activities.read/create, leads.update | Metin ≤1000; geçmiş eklemeli | Durumu değiştir ve aynı durumu tekrarla | Gerçek değişim için tek STATUS_CHANGE | M08 · Canlı boş geçmiş görüldü. Tek PATCH, sunucu etkinliğini okuma ve NOTE ekleme yerel testte geçti. Canlı geçiş kabulü bekliyor. |
| FR-08 | S10–S11 | users, roles, subscriptions, plans | GET/POST /users, GET/PUT/DELETE /users/{id} | users.read/create/update/delete | Hedef rol hiyerarşisi ve aktif kota | ADMIN ile VIEWER pasifleştir | Kayıt korunur, kullanıcı giriş yapamaz | M09 · [Liste ve form](modules/users.md) emülatörde açıldı. Hiyerarşi, pasifleştirme, yeniden etkinleştirme ve kota test çiftleriyle geçti. Canlı hedef hesabın oturum iptali bekliyor. |
| FR-09 | S12 | roles, permissions, role_permissions | GET /roles, GET /permissions, PUT /roles/{id}/permissions | roles.read/update, permissions.read | Tam küme tavan içinde | OWNER ile tavan üstü izin dene | 403, önceki küme korunur | M09 · [Dört rol ve katalog](modules/roles.md) canlı okundu. Tam küme, sabit izinler, üst sınır, ADMIN salt okuma ve profil yenileme test edildi. Canlı rol yazması bekliyor. |
| FR-10 | S13–S15 | teams, team_members, users | GET/POST /teams, GET/PUT/DELETE /teams/{id}, GET/POST /teams/{id}/members, DELETE /teams/{id}/members/{userId} | teams.read/create/update/delete, teams.members.manage, users.read (adaylar) | Üyelik şirket içinde tekil | Aynı üyeyi iki kez ekle | İkinci çağrı 409; tek üyelik görünür | [M10](modules/teams.md) · test/teams_test.dart (18 test), canlı liste boş, kota 0/2. Canlı üyelik ve CRUD bekliyor |
| FR-11 | S16 | subscriptions, plans | GET /plans, GET/PUT /subscription | plans.read, subscription.read/update | Yalnız OWNER plan değiştirir | Hedef limit aşılmışken düşür | 409 sonrası plan korunur | M11 · [Abonelik](modules/subscription.md) plan onayı, ADMIN kısıtı ve 409 yerel testte geçti. FREE kullanımı ve PRO limitleri canlı doğrulandı. |
| FR-12 | S03, S06, S09, S11, S15, S16 | subscriptions, plans, users, customers, leads, teams | GET /dashboard, POST /users, POST /customers, POST /leads, POST /teams, PUT /users/{id} | dashboard.read ve ilgili create/update izni | Aktif kullanıcı ve kaynak kotası | FREE 20 müşteride yeni müşteri ekle | 409 QUOTA_EXCEEDED ve sayaç 20 | M06 · Dört kota canlı S03 ekranında doğrulandı. M07 · Müşteri kotası 409 ve taslağın korunması yerel testte geçti. M08 · Fırsat kotası 409, taslak ve Dashboard yenileme test edildi. M09 · Aktif kullanıcı kotası 409 ve Dashboard yenileme testi geçti. M11 · Abonelik kullanım yüzdesi ve plan aşımı yerel testte geçti. Canlı limit kabulü bekliyor. |
| FR-13 | S17 | notifications, users, leads | GET /notifications, PATCH /notifications/{id}/read, PATCH /notifications/read-all | notifications.read/update | Yalnız alıcı | İki kullanıcı ile toplu okundu | Diğer alıcının readAt değeri korunur | M11 · [Bildirimler](modules/notifications.md) iki PATCH ve liste yenileme yerel testte geçti. Canlı listede iki yeni bildirim görüldü. İki alıcı kabulü bekliyor. |
| FR-14 | S19 | audit_logs, users, companies | GET /audit-logs | audit.read ve OWNER/ADMIN | Şirkete ait eklemeli geçmiş | Kayıt oluştur ve sil; geçmişi aç | Yetkili kullanıcı işlemi entityId ile bulur | M11 · [Denetim](modules/audit-logs.md) aktör, sayfalama ve yetkisiz rota testleri geçti. OWNER geçmişi canlı görüntülendi. Canlı şirket karşılaştırması bekliyor. |
| FR-15 | S03 | users, customers, leads, teams, plans, subscriptions | GET /dashboard | dashboard.read | Şirkete göre sayım ve kota | İki şirkette farklı veriyle oku | Sayaçlar yalnız aktif şirkete aittir | M06 · [Dashboard](modules/dashboard.md) canlı tek hesapla ve test çiftleriyle doğrulandı. İki farklı şirketle canlı karşılaştırma bekliyor. |
| FR-16 | S01–S19 | 15 tablonun tümü (veri modeli) | S01–S19 satırlarındaki tüm uçlar | Her ekranın işlem izni | 19 ayrı rota; create/edit ortak | Android cihazda 4 rol ile gezin, boş/ağ hatası/büyük metin dene | 19 hedef doğrulanır, izin dışı eylemler açılmaz | M06 · S03 yükleme, hata, boş durum, yetki ve 320×640 ekranda 2× metin testleri geçti. M07 · S04–S06 emülatörde açıldı. Dar ekran, klavye ve form yetkileri test edildi. M08 · S07–S09, izinler ve dar ekran testleri geçti. M09 · S10–S12 rota koruması ve 320×640 ekranda 1,6 kat metin testi geçti. M11 · test/account_test.dart ile 19 rota, 4 düzenleme yolu ve oturum yönlendirmesi doğrulandı. S16–S19 OWNER ile emülatörde canlı açıldı. Dört rolle canlı tur bekliyor. |

## M12 · Test ve kabul bağlantıları

[Sonuçlar](testing/final-test-report.md) · [A, W ve U adımları](testing/acceptance-test-plan.md) · [R turları](testing/role-permission-matrix.md)

Otomatik sütunu 128 testlik başarılı koşuya aittir. Dosyalar test/ altında _test.dart ile biter. Sağ sütun canlı kabul planıdır ve M12 sırasında yürütülmemiştir.

| FR | Otomatik kanıt | Bekleyen kabul |
|---|---|---|
| 01 | auth | A01 |
| 02 | auth, account | A02, A13, A17 |
| 03 | auth, api_layer, session_isolation, identity, account | R1–R5, U4 |
| 04 | customers | A06, A08, A15, W1–W2 |
| 05 | customers | A07, R3 |
| 06 | leads | A08–A09, A15, W3 |
| 07 | leads | A09 |
| 08 | identity | A04, W4 |
| 09 | identity | A05, R1–R5 |
| 10 | teams | A10–A11, A15 |
| 11 | account | A03, A14, W6 |
| 12 | customers, leads, identity, teams, account | A03, A14, W6 |
| 13 | account | A12 |
| 14 | account | A16, R2–R4 |
| 15 | dashboard, customers, leads | W5–W6, R5 |
| 16 | account, design_preview ve modül widget testleri | U1–U4, R1–R5 |

## M12.2 · 31.12.2026

[Canlı kabul raporu](testing/live-acceptance-report.md) · 32 senaryoda 31 başarılı, 1 başarısız (U1), 0 çalıştırılmadı. Otomatik testler 128/128 geçti.

Yukarıdaki M12 planının A01–A17, R1–R5 ve W1–W6 senaryoları geçti. FR-16 için U2–U4 geçti, U1 açık. E1–E9 kanıtları ve alt adım sınırlamaları canlı raporda.

## M12.3 — U1

31.12.2026 · FR-16 → S06, S11, S16 → test/accessibility_test.dart → [U1 yeniden denemesi](testing/live-acceptance-report.md#m123--u1). Mevcut 128 test ve test/accessibility_test.dart içindeki 6 yeni regresyon testi geçti (134/134). LCOV satır kapsamı 3338/3559 (%93,79). S06, S11 ve S16 görsel kontrolleri 320×640 üzerinde %160 ve %200 ölçekte geçti. TalkBack çalıştırılmadı. U1 kısmen doğrulandı. Sesli gezinme doğrulanana kadar tam erişilebilirlik kabulü açık.

S11 ad → e-posta odak geçişi düzeltildi. Genişletilmiş altı widget testi uzun girişleri, klavye sırasını, Kaydet etiketini ve parola görünürlüğünü de kapsıyor.

## M13 · 31.12.2026

Sürüm ve paket kimliği → aapt. İmzalama → checkReleaseKey, apksigner v2 ve yerel sertifika karşılaştırması. Mimari → üç ABI için libapp.so ve libflutter.so. Cihaz → temiz kurulum, soğuk açılış, SHA-256 eşitliği. FR-16 → TalkBack giriş ve form odağı doğrulandı. Sesli duyurular açık.

İmzalı release APK 31.12.2026 tarihinde doğrulandı. Pixel 4 (Android API 37, x86_64, emulator-5556) üzerinde ayrı ve geçici oturumda temiz kurulum yapıldı. API 34 üzerindeki mevcut debug uygulaması korunuyor. GitHub yayını yapılmadı. [Kılavuz](deployment/android-release.md) · [Test kanıtları](testing/final-test-report.md)

M13 emülatör kabulünde kullanıcı girişi, canlı Dashboard, müşteri ve fırsat listeleri, alt menü ve yeniden başlatma sonrası oturum geri yükleme geçti. Testler salt okunur yürütüldü. TalkBack ile giriş ve form odağı sınandı. Sesli duyurular ve fiziksel telefon kurulumu doğrulanmadı.
