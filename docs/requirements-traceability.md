# Gereksinim izlenebilirliği

FR kimlikleri [ortak gereksinimler](https://github.com/Furolas/SaaSFlow/blob/92ecdf4115d695e3daa3cc6ff26f5b67f9ad800a/docs/requirements.md), S kimlikleri [ekran kataloğu](02-functional-requirements.md) ile aynıdır. HTTP yolları /api/v1 altındadır. İzinlerde ortak önek kısaltılmıştır. Durum mobil teslimata aittir. Son sütun [canlı kabul](testing/live-acceptance-report.md) ve [final raporu](testing/final-test-report.md) kanıtlarını gösterir. Senaryo varyantları ayrı belirtilmiştir.

| FR | Ekran | Tablolar | Endpoint | Permission | İş kuralı | Test senaryosu | Kabul kriteri | Uygulama durumu |
|---|---|---|---|---|---|---|---|---|
| FR-01 | S02 | companies, users, roles, permissions, role_permissions, subscriptions, plans | POST /auth/register | Açık | Şirket, OWNER ve FREE atomik | Aynı e-posta ile ikinci kayıt | İlk istek 201, ikincisi 409 | A01 · Android kaydı ve aynı adresle API üzerinden ikinci kayıt 409. |
| FR-02 | S01, S18 | users, roles, companies, role_permissions | POST /auth/login, POST /auth/logout, GET/PATCH /auth/me | profile.read/update; logout oturum | Aktif hesap, sürümlü token | İki cihazla giriş ve logout | İki eski token da 401 alır | [Profil](modules/profile.md) · A02, A13, A17 · Profil, süre ve çıkış geçti. İkinci fiziksel cihaz yerine bağımsız istemci kullanıldı. |
| FR-03 | S03–S19 | companies, users, roles, role_permissions, permissions, hedef kaynak | GET /auth/me, GET /customers/{id} | profile.read, customers.read; her eylemin kendi izni | Tenant principal'dan gelir | Başka şirketin müşterisini oku; izni kaldır | Yetkili sorguda yabancı kayıt 404, yetkisiz sorguda 403 | R1–R5, U4 · Yetki reddi, rol yenileme ve iki yönlü şirket izolasyonu geçti. |
| FR-04 | S04–S06 | customers, leads, customer_notes | GET/POST /customers, GET/PUT/DELETE /customers/{id} | customers.read/create/update/delete | Şirket içinde benzersiz e-posta; bağlı lead silmeyi engeller | Bağlı müşteriyi sil | 409 sonrası müşteri listede kalır | [S04–S06](modules/customers.md) · A06, A08, A15, W1–W2 · Canlı CRUD ve bağlı kayıtta 409 doğrulandı. |
| FR-05 | S05 | customers, customer_notes, users | GET/POST /customers/{id}/notes, DELETE /customers/{id}/notes/{noteId} | notes.read/create/delete | Yazar veya yönetici silebilir | İki EMPLOYEE ile not oluştur/sil | Diğer yazarın notu korunur | A07 · OWNER ve EMPLOYEE ile sahiplik doğrulandı. İki EMPLOYEE varyantı ayrı çalıştırılmadı. |
| FR-06 | S07–S09 | leads, customers, users | GET/POST /leads, GET/PUT/DELETE /leads/{id}, PATCH /leads/{id}/status | leads.read/create/update/delete; users.read başka atama | Aynı şirket, aktif sorumlu, geçerli tutar | Kendine ve başka kullanıcıya atama | users.read olmayan EMPLOYEE yalnız kendi/boş atamayı gönderir | [S07–S09](modules/leads.md) · A08, A15, W3 · Oluşturma, atama, webden güncelleme ve silme geçti. Atama sınırları test çiftleriyle sınandı. |
| FR-07 | S08 | leads, lead_activities, users | GET/POST /leads/{id}/activities, PATCH /leads/{id}/status | activities.read/create, leads.update | Metin ≤1000; geçmiş eklemeli | Durumu değiştir ve aynı durumu tekrarla | Gerçek değişim için tek STATUS_CHANGE | A09 · Bir durum geçişi ve bir not doğrulandı. Tekrarlı durum kontrolü yerel test kapsamındadır. |
| FR-08 | S10–S11 | users, roles, subscriptions, plans | GET/POST /users, GET/PUT/DELETE /users/{id} | users.read/create/update/delete | Hedef rol hiyerarşisi ve aktif kota | ADMIN ile VIEWER pasifleştir | Kayıt korunur, kullanıcı giriş yapamaz | [Liste ve form](modules/users.md) · A04 · OWNER pasifleştirdi, ADMIN yeniden etkinleştirdi. Pasif hesaba 401 döndü. |
| FR-09 | S12 | roles, permissions, role_permissions | GET /roles, GET /permissions, PUT /roles/{id}/permissions | roles.read/update, permissions.read | Tam küme tavan içinde | OWNER ile tavan üstü izin dene | 403, önceki küme korunur | [Dört rol ve katalog](modules/roles.md) · A05, R1–R5 · İzin kaldırma ve geri verme, korumalı hedef ve rol yenileme doğrulandı. Tavan kuralları ayrıca yerel test kapsamındadır. |
| FR-10 | S13–S15 | teams, team_members, users | GET/POST /teams, GET/PUT/DELETE /teams/{id}, GET/POST /teams/{id}/members, DELETE /teams/{id}/members/{userId} | teams.read/create/update/delete, teams.members.manage, users.read (adaylar) | Üyelik şirket içinde tekil | Aynı üyeyi iki kez ekle | İkinci çağrı 409; tek üyelik görünür | [M10](modules/teams.md) · A10–A11, A15 · Canlı ekip CRUD, yinelenen üyelikte 409, çıkarma ve silme geçti. |
| FR-11 | S16 | subscriptions, plans | GET /plans, GET/PUT /subscription | plans.read, subscription.read/update | Yalnız OWNER plan değiştirir | Hedef limit aşılmışken düşür | 409 sonrası plan korunur | [Abonelik](modules/subscription.md) · A03, A14, W6 · PRO, kota reddi ve limit kontrolünden sonra FREE dönüşü doğrulandı. |
| FR-12 | S03, S06, S09, S11, S15, S16 | subscriptions, plans, users, customers, leads, teams | GET /dashboard, POST /users, POST /customers, POST /leads, POST /teams, PUT /users/{id} | dashboard.read ve ilgili create/update izni | Aktif kullanıcı ve kaynak kotası | FREE 20 müşteride yeni müşteri ekle | 409 QUOTA_EXCEEDED ve sayaç 20 | A14, W6 · Aktif kullanıcı sınırı canlı doğrulandı. Müşteri kotası için 409 yerel testle sınandı, canlıda 20 müşteri oluşturulmadı. |
| FR-13 | S17 | notifications, users, leads | GET /notifications, PATCH /notifications/{id}/read, PATCH /notifications/read-all | notifications.read/update | Yalnız alıcı | İki kullanıcı ile toplu okundu | Diğer alıcının readAt değeri korunur | [Bildirimler](modules/notifications.md) · A12 · İki alıcının okundu bilgisi ayrı kaldı. |
| FR-14 | S19 | audit_logs, users, companies | GET /audit-logs | audit.read ve OWNER/ADMIN | Şirkete ait eklemeli geçmiş | Kayıt oluştur ve sil; geçmişi aç | Yetkili kullanıcı işlemi entityId ile bulur | [Denetim](modules/audit-logs.md) · A16 · İki şirkette sayfa, aktör, kimlik ve silinen kayıt geçmişi incelendi. |
| FR-15 | S03 | users, customers, leads, teams, plans, subscriptions | GET /dashboard | dashboard.read | Şirkete göre sayım ve kota | İki şirkette farklı veriyle oku | Sayaçlar yalnız aktif şirkete aittir | [Dashboard](modules/dashboard.md) · W5–W6, U4 · Web ve Android sayaçları ile şirket geçişi doğrulandı. |
| FR-16 | S01–S19 | 15 tablonun tümü (veri modeli) | S01–S19 satırlarındaki tüm uçlar | Her ekranın işlem izni | 19 ayrı rota; create/edit ortak | Android cihazda 4 rol ile gezin, boş/ağ hatası/büyük metin dene | 19 hedef doğrulanır, izin dışı eylemler açılmaz | R1–R5 ve U2–U4 geçti. U1 kısmi. S06, S11 ve S16 görsel tekrarı geçti, sesli tur açık. |

## M12 · Test ve kabul bağlantıları

[Sonuçlar](testing/final-test-report.md) · [A, W ve U adımları](testing/acceptance-test-plan.md) · [R turları](testing/role-permission-matrix.md)

Otomatik sütunu 128 testlik başarılı koşuya aittir. Dosyalar test/ altında _test.dart ile biter. Sağ sütun sonraki M12.2 turunun senaryo kimliklerini gösterir. Altı M12.3 testi ayrıca FR-16 kapsamındadır.

| FR | Otomatik kanıt | Kabul kimlikleri |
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

## M13–M14 · Dağıtım ve teslim

[İmzalı paket](deployment/android-release.md) ve [M13 cihaz kanıtları](testing/final-test-report.md) sürüm, imza, temiz kurulum ve oturum geri yüklemeyi belgeler. M13.2’de v1.0.0 yayımlandı. [Akademik kontrol listesi](final-delivery-checklist.md) ders isterlerini uygulama kanıtlarına bağlar. M14 doğrulamasında 134/134 test geçti.
