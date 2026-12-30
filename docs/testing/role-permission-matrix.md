# M12 · Rol ve izin matrisi

[Manuel kabul](acceptance-test-plan.md) · [Test raporu](final-test-report.md) · [Kaynaklar](../06-authentication-authorization.md)

Aşağıdaki sütunlar yeni şirketin **başlangıç tavanını** gösterir. V2__catalog_and_plans.sql ve RolePolicy.java (92ecdf4) esas alındı. Sunucunun /auth/me yanıtındaki güncel permissions kümesi ve hedef kuralları birlikte uygulanır. Rol etiketi tek başına yetki vermez.

| İzin kodları | OWNER | ADMIN | EMPLOYEE | VIEWER |
|---|---|---|---|---|
| profile.read, profile.update, notifications.read, notifications.update | ✓ | ✓ | ✓ | ✓ |
| company.read, dashboard.read, customers.read, leads.read, notes.read, activities.read | ✓ | ✓ | ✓ | ✓ |
| customers.create, customers.update, leads.create, leads.update, notes.create, notes.delete, activities.create | ✓ | ✓ | ✓ | — |
| customers.delete, leads.delete | ✓ | ✓ | — | — |
| users.read, users.create, users.update, users.delete | ✓ | ✓ | — | — |
| roles.read, permissions.read | ✓ | ✓ | — | — |
| teams.read, teams.create, teams.update, teams.delete, teams.members.manage | ✓ | ✓ | — | — |
| plans.read, subscription.read, audit.read | ✓ | ✓ | — | — |
| roles.update, subscription.update | ✓ | — | — | — |
| Toplam | 35 | 33 | 17 | 10 |

S01–02 oturumsuzdur. Kişisel dört izin zorunludur. VIEWER CRM içinde salt okunur, kendi profilini ve bildirimlerini güncelleyebilir. S03 sayacı ekip detayını açma izni vermez.

## R1–R4 · Planlanan rol turları

Her satırda ayrı hesapla oturum aç. Önce Diğer menüsünü, sonra uygulama içindeki GoRouter yolunu test düzeninde aç. Rota reddinde erişim uyarısı ve ilgili korumalı veri çağrısının yapılmaması beklenir. Servis kararını ayrıca yalnız ayrılmış test ortamında yetkili kabul düzeneğiyle doğrula. UI reddi sunucudan alınmış 403 kanıtı sayılmaz.

| Tur | Açık ekranlar | Olumlu deneme | Olumsuz deneme ve servis beklentisi |
|---|---|---|---|
| R1 OWNER | S03–19 | /roles üzerinden VIEWER izinlerini değiştir, /subscription üzerinden plan seç | OWNER rolü, kendi hesabı ve başka OWNER hedefi değiştirilemez. Yetki reddinde 403 |
| R2 ADMIN | S03–19 | /teams/new aç, EMPLOYEE yönet, /audit oku | /roles ve /subscription salt okunur. Plan veya rol izin güncellemesi 403. ADMIN ve OWNER kullanıcılarını yönetemez |
| R3 EMPLOYEE | S03–09, S17–18 | /customers/new, /leads/{id}/edit aç, kendi notunu sil | /users, /roles, /teams, /subscription, /audit kapalı. Başkasının notunu veya müşteriyi silme 403 |
| R4 VIEWER | S03–05, S07–08, S17–18 | /customers ve /leads oku, kişisel bildirimini işaretle | /customers/new, /leads/{id}/edit ve S10–16, S19 kapalı. CRM yazma çağrısı 403 |

## R5 · Yetki değişikliği ve oturum

1. OWNER ve EMPLOYEE oturumlarını ayrı cihazlarda aç. Başlangıç izin kümesini kaydet. EMPLOYEE üzerinde müşteri detayını açık bırak.
2. OWNER ile customers.update iznini kaldır. İptalde PUT olmamalı. Onayda tam küme gönderilmeli. Rol tavanı ve dört zorunlu izin korunmalı.
3. İkinci cihazı arka plana alıp geri getir. /auth/me sonrası düzenleme kalkmalı ve /customers/{id}/edit reddedilmeli. Eski görünümle 403 gelirse profil yenilenmeli, yazma tekrarlanmamalı. İzni geri yükleyip yeniden doğrula.
4. Kullanıcıya farklı rol ata veya hesabı pasifleştir. IdentityService token sürümünü artırır. Eski oturumun sonraki korumalı isteğinde 401 ve yerel çıkış beklenir. Yeniden etkinleştirip ilk role döndür.
5. A şirketi hesabıyla B şirketindeki test kaydını okumayı kontrollü ortamda dene. Okuma yetkiliyse kapsam dışı kimlik 404, yetki yoksa 403 beklenir. Hesap değişiminde önceki liste ve taslak görünmemeli.

Not silme notes.delete yanında yazarlık veya yönetici rolü gerektirir. Başkasına atama ve ekip adayı seçimi users.read ister. Üye listesi teams.read, üye değişimi teams.members.manage gerektirir. Plan değişimi ve rol izni kaydı OWNER ile sınırlıdır. Denetim OWNER veya ADMIN içindir.
