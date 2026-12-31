# M10 · Ekipler ve üyelikler

[FR-10](../requirements-traceability.md) · [S13–S15](../02-functional-requirements.md) · [Görev](../prompts/10-teams.md)

## Sözleşme ve erişim

TeamController, CrmDtos, IdentityDtos, TeamService, RolePolicy ve SubscriptionService esas alındı. Yollar /api/v1 altındadır. TeamView alanları id (UUID), name (String), createdAt (Instant). Üye için M09 UserView kullanılır. Şirketi sunucu oturumdan belirler.

| İşlem | İstek ve yanıt | Servis izni |
|---|---|---|
| Liste | GET /teams?page=0&size=20 → ListPage<TeamView> | teams.read |
| Detay | GET /teams/{id} → TeamView | teams.read |
| Oluştur | POST /teams {name} → 201 TeamView | teams.create |
| Düzenle | PUT /teams/{id} {name} → TeamView | teams.update |
| Sil | DELETE /teams/{id} → 204 | teams.delete |
| Üyeler | GET /teams/{id}/members → UserView[] | teams.read |
| Adaylar | GET /users?page=0&size=20 → Users | users.read |
| Ekle | POST /teams/{id}/members {userId} → 201 UserView | teams.members.manage |
| Çıkar | DELETE /teams/{id}/members/{userId} → 204 | teams.members.manage |

Mobil ekip akışları teams.read gerektirir. Diğer işlemler ayrıca tablodaki izinleri arar. Rol tavanı OWNER ve ADMIN ile sınırlıdır. Üye çıkarmak için kullanıcı dizini izni gerekmez. M05, 401 durumunda oturumu kapatır ve 403 durumunda profili yeniden doğrular.

## Ekranlar ve veri

- S13 /teams koyu sayfalı liste. Yenilemek için aşağı çekilir. Detay açılana kadar üye isteği yapılmaz.
- S14 /teams/{id} açık detay. Üyeler ayrı yüklenir. Adaylar seçici açılınca sayfa sayfa gelir. Pasif ve mevcut üyeler gizlenir. Boş aday sayfasında gezinme korunur. Ekleme sırasında 409 alınırsa üyeler yeniden okunur. Çıkarma ve ekip silme onay ister, kullanıcı hesaplarını korur.
- S15 /teams/new ve /teams/{id}/edit ortak form. Ad kırpıldıktan sonra 3–100 karakter olmalıdır. Şirket içinde küçük harfe dönüştürülmüş adın tekilliğini ve oluşturma kotasını sunucu denetler. 409 QUOTA_EXCEEDED ile ad çakışması ayrı gösterilir. Hata taslağı korur. Kaydetme sürerken yeni istek engellenir.
- Riverpod anahtarları şirket ve kullanıcı kimliğini içerir. Oturum değişince erişim yeniden denetlenir. Ekip değişiklikleri liste ve Dashboard özetini, düzenleme detayı, üyelik değişiklikleri üye dizisini yeniler. Kota Dashboard yanıtından okunur. Yazma otomatik tekrarlanmaz.

## Ayrı canlı kabul planı

M10 sırasında canlı yazma yapılmadı. M12.2 sırasında onaylı sentetik şirketle [A10, A11 ve A15](../testing/live-acceptance-report.md) uygulandı.

1. Yetkili hesapla benzersiz bir ekip oluştur. Listeyi, detay tarihini, Dashboard sayacı ve kota artışını doğrula. Adı değiştirip tekrar aç.
2. Kota müsaitken başka ekibin adını farklı harf büyüklüğüyle dene. 409 ve taslak korumasını kontrol et. Kota sınırındaki test şirketinde yeni adla kota mesajını doğrula.
3. Birden fazla kullanıcı sayfasında pasif ve mevcut üyelerin seçilemediğini doğrula. Aktif adayı ekle. İkinci oturumda önceden açık seçiciden aynı üyeyi ekleyip 409 ve tek üyelik bekle.
4. Çıkarmayı önce iptal et, ardından onayla. Üyeliğin kalktığını ve hesabın etkin kaldığını doğrula. Test ekibini silip üyeliklerin kalktığını, kullanıcıların korunduğunu ve kotanın azaldığını doğrula.
5. Kısıtlı ADMIN, EMPLOYEE ve VIEWER ile doğrudan rota ve düğmeleri kontrol et. Şirket değişiminde önceki liste ve detayların görünmediğini doğrula.
