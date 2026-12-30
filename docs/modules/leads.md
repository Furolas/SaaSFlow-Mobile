# M08 · Satış fırsatları ve aktivite geçmişi

[S07–S09](../02-functional-requirements.md) · [REST sözleşmesi](../07-api-integration.md) · [Kabul ölçütleri](../prompts/08-leads.md)

## Ekran ve erişim

- /leads, leads.read ile açılır. Tümü seçildiğinde status gönderilmez. Filtre değişince sayfa sıfırlanır. Altı etiket ve renk Dashboard ile ortaktır.
- /leads/{id}, leads.read ile açılır. Müşteri adı LeadView içinden gelir. Sorumlu ve yazar mevcut profil ise gerçek ad, diğer durumda API kimliği gösterilir. Atanmamış fırsat açıkça belirtilir. LOST, ilerleme çubuğundan ayrı gösterilir.
- /leads/new, leads.create ve müşteri seçimi için customers.read gerektirir. /leads/{id}/edit, leads.read ve leads.update ile açılır. customers.read olmadan mevcut müşteri korunur.
- Yönetim rolünden otomatik izin türetilmez. Dashboard kısayolları, rota koruması ve sağlayıcılar etkin izinleri kullanır. Anahtarlar şirket ve kullanıcı kimliğini, ilgili fırsatı ve sayfalı sorguyu içerir. Son dinleyici ayrıldığında Riverpod veriyi bırakır.

## Sözleşme

| HTTP işlemi | İzin | Veri |
|---|---|---|
| GET /leads | leads.read | status, page, size → sayfalı Lead |
| GET /leads/{id} | leads.read | Lead |
| POST /leads | leads.create | LeadInput → 201 Lead |
| PUT /leads/{id} | leads.update | Tam LeadInput → Lead |
| PATCH /leads/{id}/status | leads.update | status → Lead |
| DELETE /leads/{id} | leads.delete | Onay sonrası 204 |
| GET /leads/{id}/activities | activities.read | page, size → sayfalı LeadActivity |
| POST /leads/{id}/activities | activities.create | text → 201 NOTE |
| GET /customers | customers.read | M07 üzerinden sayfalı seçim |
| GET /users | users.read | Yalnız sorumlu seçici açıldığında şirket üyeleri |

CrmDtos.LeadInput başlık, müşteri ve sorumlu kimlikleri, tahmini değer ve durum taşır. Başlık kırpıldığında 3–150 karakterdir. customerId UUID, assignedUserId UUID veya null olur. estimatedValue uygulamada yüzde birlik tam sayı birimleriyle tutulur. Nokta ve virgül kabul edilir. En fazla 12 tam ve 2 ondalık basamaklı, negatif olmayan tutar JSON sayısı olarak gönderilir. Para birimi eklenmez.

IdentityService.list şirketi oturumdan alır. Seçici active değeri true olan üyeleri gösterir. LeadService.assign kullanıcıyı ve şirketi yazma sırasında tekrar kontrol eder. users.read olmadan yalnız kendi kimliği veya null gönderilebilir. Başka birine atanmış kayıtta mevcut değer korunur. Kullanıcı sorumluyu açıkça değiştirmeden tam güncelleme engellenir. Yalnız durum için PATCH kullanılabilir.

LeadService.transition gerçek değişiklikte STATUS_CHANGE oluşturur. Mobil uygulama yalnız kullanıcının girdiği 1–1000 karakterlik boş olmayan metni gönderir. Geçmiş sunucunun createdAt azalan, id artan sırasındadır. Etkinlikler yalnız eklenebilir. Liste, detay, geçmiş ve Dashboard kotaları ilgili yazma sonrası yeniden okunur. Yazmalar otomatik tekrarlanmaz.

## Ayrı canlı kabul planı

Ayrılmış test ortamında, onaylanmış müşteri ve aktif test hesaplarıyla çalıştır. Her adımda durum kodunu ve yeniden okunan veriyi kaydet.

1. Boş sorumlu ve 0,01 değerle oluştur. 201, müşteri ilişkisi ve Dashboard kotasındaki artışı kontrol et.
2. EMPLOYEE ile kendine ata. users.read olan hesapla başka aktif üyeye ata. İlk hesapta tam düzenleme sırasında mevcut atamanın korunduğunu kontrol et.
3. Başlığı ve değeri PUT ile güncelle. PATCH ile aşama değiştir. Tek STATUS_CHANGE oluştuğunu ve aynı durumun geçmişi çoğaltmadığını doğrula.
4. Aktivite ekle. NOTE, yazar kimliği, tarih ve sayfa sırasını kontrol et. İkinci şirketle izolasyon ve sınırdaki planla 409 QUOTA_EXCEEDED dene.
5. Silmeyi önce iptal et, ardından yalnız test için oluşturulan fırsatı onayla ve sil. 204, detayın 404 olması, geçmişin kaldırılması ve kotanın başlangıç değerine dönmesini doğrula.

[Otomatik testler](../../test/leads_test.dart) yerel adaptör kullanır. [Gerçek çalıştırma sonuçları](../implementation-log.md) uygulama günlüğündedir.
