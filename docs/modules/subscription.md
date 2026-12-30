# S16 · Abonelik

[FR-11 ve FR-12](../requirements-traceability.md) · [M11](../prompts/11-remaining-modules.md)

Diğer → Abonelik (/subscription). RolePolicy uyarınca OWNER veya ADMIN için plans.read ve subscription.read gerekir. SubscriptionService ayrıca değişiklikte OWNER ve subscription.update arar.

- GET /plans doğrudan PlanView dizisi döndürür. code ve name metin, maxUsers, maxCustomers, maxLeads, maxTeams tam sayıdır.
- GET /subscription içindeki plan, startedAt ve updatedAt zamanları ile quota verisi kullanılır. Dashboard ile aynı Resource ve Quota modeli dört kaynağın used ve max değerlerini taşır. Çubuk ve yüzde kullanımdan hesaplanır.
- PUT /subscription yalnız planCode gönderir. Seçenekler sunucu kataloğundan gelir. Katalog boşsa geçiş gösterilmez. Onay metni simülasyonu açıklar. Ödeme alınmaz. 409 QUOTA_EXCEEDED işleminde mevcut plan korunur.
- Başarıda abonelik, Dashboard ve denetim verileri yenilenir. Aşağı çekerek tekrar okuma ve hata sonrası yeniden deneme desteklenir.

## Ayrı canlı kabul

Onaylı test şirketinde ADMIN ile salt okuma ve OWNER ile iptal senaryosunu kontrol et. Plan değiştirip dört kota ve SWITCH_PLAN kaydını karşılaştır. Hedef limitlere eşit kullanımda geçişi, herhangi bir aşımda 409 ve eski planın korunmasını doğrula. Test şirketini onaylı ilk planına döndür.
