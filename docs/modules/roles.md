# M09 · Roller ve izinler

[S12](../02-functional-requirements.md) · [Yetkilendirme](../06-authentication-authorization.md) · [M09 kabul ölçütleri](../prompts/09-users-and-roles.md)

## Sözleşme

More içindeki Roller ve /roles rotası roles.read ile permissions.read gerektirir. GET /roles doğrudan id, code, name, permissionCodes alanlı rol dizisini döndürür. GET /permissions kod ve açıklamaları code, description alanlarıyla sağlar. Kodların ilk bölümü modül grubunu belirler.

PUT /roles/{id}/permissions gövdesi permissionCodes alanında rolün tam yeni kümesini içerir. Başarıda güncel RoleView döner. Katalog yüklenmeden kayıt açılamaz. Kaydetme beklerken ikinci yazma engellenir. İptal taslağı bırakır. Rol değişiminde ve geri dönüşte kaydedilmemiş seçimler için uyarı gösterilir.

## Java RolePolicy sınırları

Her rol için notifications.read, notifications.update, profile.read ve profile.update zorunludur. Yalnız roles.update sahibi OWNER diğer rollerin izinlerini değiştirebilir. OWNER kümesi kilitlidir. Varsayılan ADMIN ekranı salt okunur kullanır.

| Rol | İzin tavanı |
|---|---|
| OWNER | Tam katalog |
| ADMIN | roles.update ve subscription.update dışındaki katalog |
| VIEWER | Zorunlu izinler ile company.read, dashboard.read, customers.read, leads.read, notes.read, activities.read |
| EMPLOYEE | VIEWER kümesi ile customers.create, customers.update, leads.create, leads.update, notes.create, notes.delete, activities.create |

EMPLOYEE ve VIEWER için teams.read, plans.read ve subscription.read kilitlidir. Seçim hem arayüzde hem sağlayıcıda doğrulanır. Katalog dışı izinler reddedilir.

## Oturum ve kabul

Başarılı kayıtta roller, izin kataloğu ve kullanıcı önbellekleri geçersiz kılınır. Açık oturum GET /auth/me ile yeniden doğrulanır. Diğer mobil oturumlar uygulama yeniden açıldığında, ön plana geldiğinde veya korumalı istek 403 aldığında izinlerini tekrar okur. 401 yerel oturumu temizler. Sunucudan anlık izin bildirimi yoktur.

Ayrı canlı kabul için onaylı test şirketinde OWNER ve etkilenen rolün iki oturumunu aç. Başlangıç kümesini kaydet, zorunlu olmayan bir izni kaldır, tam kümeyi gönder ve GET /roles ile doğrula. İkinci oturumu ön plana alarak menü ve rota erişimini kontrol et. ADMIN ile salt okunur görünümü denetle. Başlangıç kümesini geri yükleyip yeniden doğrula. [Otomatik testler](../../test/identity_test.dart) yerel yanıt çiftlerini kullanır.
