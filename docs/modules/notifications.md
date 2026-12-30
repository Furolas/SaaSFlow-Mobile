# S17 · Bildirimler

[FR-13](../requirements-traceability.md) · [M11](../prompts/11-remaining-modules.md)

Dashboard zili ve Diğer → Bildirimler (/notifications). ObservabilityService, oturumdaki kullanıcı ve şirket için notifications.read kontrol eder. GET /notifications?page=0&size=20 sayfalı NotificationView döndürür. id UUID, title ve message metin, createdAt Instant, readAt boş olabilen Instant değeridir. Tarihler yerel saatte sunulur.

Okunmamış kayıtlar Yeni etiketi ve vurgulu simgeyle ayrılır. Toplam okunmamış sayısı hesaplanmaz. notifications.update izniyle gövdesiz PATCH /notifications/{id}/read güncel kaydı, PATCH /notifications/read-all 204 döndürür. Toplu işlem sayfanın ötesindeki kayıtları da kapsar. Başarıda bildirim ve denetim verileri yenilenir. Silme ve push bulunmaz.

## Ayrı canlı kabul

İki onaylı alıcıda ilk hesabın tek bir bildirimini oku. readAt değişimini, sonra toplu okumayla sonraki sayfaları ve ikinci hesabın değişmediğini doğrula. Okuma geri alınamadığından yalnız bu amaçla ayrılan bildirimleri kullan.
