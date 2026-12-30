# S18 · Profil

[FR-02](../requirements-traceability.md) · [M11](../prompts/11-remaining-modules.md)

Dashboard avatarı, Profilim ve Diğer → Profil (/profile). M05 AuthRepository ile merkezi UserProfile kullanılır. profile.read gereklidir. Oturum geri yükleme ve aşağı çekerek yenileme GET /auth/me çağırır. Ad, e-posta, şirket, rol ve izinler oturumdan gelir. Avatar baş harfleri kullanır.

profile.update ile yalnız kırpılmış 3–150 karakterlik fullName PATCH /auth/me gövdesinde gönderilir. Başarıda aynı oturuma ait dönen profil merkezi duruma yazılır. Dashboard ilk adı buradan okur. E-posta ve rol salt okunur. Başarısız kayıtta taslak korunur.

Ortak onay penceresi POST /auth/logout işleminin diğer cihazları da etkilediğini açıklar. Sunucu 204 döndürür ve token sürümünü değiştirir. Çevrimdışı çıkışta yerel anahtar silinir, diğer oturumlar için uyarı verilir.

## Ayrı canlı kabul

Onaylı hesaba iki cihazda giriş yap. Ad değiştirip Dashboard, tekrar giriş ve ikinci cihaz yenilemesini karşılaştır. İlk adı geri yükle. Çıkışı iptal edip oturumun korunduğunu, onay sonrası ikinci cihazdaki eski token ile korumalı okumanın 401 aldığını doğrula.
