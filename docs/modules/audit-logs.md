# S19 · Denetim kayıtları

[FR-14](../requirements-traceability.md) · [M11](../prompts/11-remaining-modules.md)

Diğer → Denetim kayıtları (/audit). ObservabilityService, audit.read ve OWNER veya ADMIN koşullarını birlikte arar. GET /audit-logs?page=0&size=20 şirket kapsamlı ListPage<AuditView> döndürür. Pagination sırası createdAt azalan, eşitlikte id artandır.

id ve actorId UUID, entityId boş olabilen UUID, action ve entityType metin, createdAt Instant değeridir. Zaman çizelgesi sunucu sırasını korur. Aktör kendi hesabıysa merkezi profildeki adı, diğer durumlarda actorId gösterilir. Ek kullanıcı isteği yapılmaz. Sayfa geçişi, aşağı çekerek yenileme, boş durum ve hata sonrası yeniden deneme vardır. Yazma, filtre ve dışa aktarma bulunmaz.

## Ayrı canlı kabul

Onaylı iki test şirketindeki yöneticilerle geçmişleri karşılaştır. Diğer modüllerde onayla gerçekleştirilen işlemlerin zamanını, aktörünü ve varsa entityId değerini doğrula. EMPLOYEE ve VIEWER ile doğrudan rota erişiminin engellendiğini kontrol et.
