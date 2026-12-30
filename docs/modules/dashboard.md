# S03 · Dashboard

M06, FR-15 kapsamındaki şirket özetini ve FR-12 kapsamındaki kota görünümünü sağlar. [Kabul kriterleri](../prompts/06-dashboard.md) ve [sözleşme](../07-api-integration.md) birlikte izlenir.

## Veri akışı

GoRouter ve Riverpod etkin profilin dashboard.read iznini denetler. DashboardRepository, M04 ApiClient üzerinden Bearer başlığıyla GET /dashboard çağırır. Şirket kimliğini sunucu oturumdan çıkarır. API adresi mevcut API_BASE_URL ayarından gelir.

| Java CrmDtos alanı | Dart karşılığı | Ekran |
|---|---|---|
| customers, activeUsers, teams · long | int | Müşteriler, aktif kullanıcılar, ekipler |
| leadsByStatus · Map<LeadStatus, Long> | Map<LeadStage, int> | NEW, CONTACTED, QUALIFIED, PROPOSAL, WON, LOST toplamı ve dağılımı |
| quota · Map<Resource, Limit> | Map<Resource, Quota> | users, customers, leads, teams için used (long) ve max (int) |

ObservabilityService her durumun sayısını döndürür. Eksik durum, eksik kota, negatif veya yanlış tipte sayaç geçersiz yanıt üretir. Müşteri ve fırsat sayıları birlikte sıfırsa boş CRM açıklaması gösterilir. Sayaçlar ve kota değerleri görünür kalır. Sıfır toplamda grafik boş bir halka gösterir.

## Oturum ve ekran davranışı

- Riverpod özetleri şirket ve kullanıcı kimlikleriyle ayırır. İzin kaybında veya çıkışta görünüm eski veriyi bırakır. Son dinleyici ayrılınca özet sağlayıcısı otomatik kapanır. 401 ve 403 yönetimi M05 katmanındadır.
- İlk yüklemede iskelet görünür. Yenilemek için aşağı çekilir veya Yenile düğmesi kullanılır. Hata durumunda kullanıcı tekrar deneyebilir. Otomatik tekrar kapalıdır.
- Profil ve Profilim için profile.read, bildirim önizlemesi için notifications.read gerekir. Kotalar aynı sayfadaki kullanım çubuklarına gider. Yönetim izni vermez. Alt çubuk M05 izinlerini ve mevcut önizleme hedeflerini kullanır.
- Dar ekranda ve büyük yazıda kartlar tek sütuna geçer. Durum renklerinin yanında ad ve sayı bulunur.

## Kanıt

[Dashboard testleri](../../test/dashboard_test.dart) yerel adaptör ve sağlayıcı ikameleriyle çalışır. Canlı emülatör kontrolü ve sınırlar [uygulama günlüğündedir](../implementation-log.md).
