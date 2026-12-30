# M09 · Kullanıcılar

[S10–S11](../02-functional-requirements.md) · [REST sözleşmesi](../07-api-integration.md) · [M09 kabul ölçütleri](../prompts/09-users-and-roles.md)

## Erişim ve kullanıcı hiyerarşisi

More içindeki Kullanıcılar bağlantısı users.read ister. /users/new için users.create ve atanabilir en az bir rol gerekir. /users/{id}/edit, users.read ve users.update ile açılır. Şirketi API oturumdan belirler. Mobil istemci URL, form ve yazma aşamalarında hedefi denetler. Son kararı IdentityService verir.

| İşlemi yapan | Yönetebildiği ve atayabildiği roller |
|---|---|
| OWNER | ADMIN, EMPLOYEE, VIEWER |
| ADMIN | EMPLOYEE, VIEWER |
| EMPLOYEE ve VIEWER | Yok |

OWNER hedefi, kişinin kendi hesabı ve ADMIN için diğer ADMIN hesapları korunur. Kendi profil bilgileri ayrı /profile rotasında görüntülenir. Rol ve aktiflik değişikliği sunucuda hedef hesabın eski oturumlarını geçersiz kılar.

## İşlemler

| HTTP | Yetki | Veri |
|---|---|---|
| GET /users | users.read | page ve size → items, page, size, totalElements, totalPages |
| GET /users/{id} | users.read | id, fullName, email, role, active, createdAt |
| POST /users | users.create | fullName, email, password, roleCode → 201 User |
| PUT /users/{id} | users.update | fullName, roleCode, active → 200 User |
| DELETE /users/{id} | users.delete | 204 · Pasifleştirme |

Ad kırpılarak 3–150 karakter, e-posta en fazla 254 karakter, parola 8–72 UTF-8 bayt olarak denetlenir. Parola tekrarı yalnız formda karşılaştırılır. Yeni hesap varsayılanı VIEWER olarak seçilmiştir. Güncelleme formunda e-posta ve parola alanları yoktur. Pasifleştirme hem listedeki işlem hem aktiflik anahtarı için onay alır.

UserQuota yeni hesap ve yeniden etkinleştirmede aktif hesap sayısını plan limitiyle karşılaştırır. 409 QUOTA_EXCEEDED ve genel çakışma farklı mesajlar üretir. Taslak korunur. Yazma işlemi otomatik yinelenmez.

## Paylaşılan dizin ve kabul

Sayfa boyutu 20, ilk sayfa 0. UserRepository ve usersProvider M08 sorumlu seçicisiyle paylaşılır. Seçici yalnız aktif kayıtları gösterir. Kullanıcı yazmaları sayfalı dizini, ilgili kullanıcı detayını ve Dashboard sayaçlarıyla kotalarını geçersiz kılar. Şirket ve kullanıcı kimlikleri önbellek anahtarına dahildir.

[Otomatik testlerde](../../test/identity_test.dart) yerel Dio adaptörü kullanılır. Ayrılmış canlı kabulde onaylı bir test hesabı oluştur, ADMIN ile VIEWER hesabını güncelle ve pasifleştir. Hesabın listede kaldığını, eski oturumun reddedildiğini ve sorumlu seçiminden çıktığını kontrol et. Kotada tekrar etkinleştirmeyi dene. Uygun kapasitede hesabı yeniden etkinleştir ve Dashboard sayacını doğrula. Gerçek kullanıcılar üzerinde deneme yapma.
