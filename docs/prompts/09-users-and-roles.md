# M09 · Kullanıcılar, roller ve izinler

S10–S12, FR-08, FR-09 ve FR-12 kapsamında IdentityDtos, IdentityService, UserQuota, RolePolicy ve PDD 02, 05, 06, 07, 08 sözleşmelerini uygula. M03–M08 altyapısını ve fırsat sorumlusu dizinini paylaş.

- Koyu, sayfalı ve yenilenebilir kullanıcı listesi aktif/pasif durum, avatar, rol ve izinli işlemleri gösterir. Arama ekleme. DELETE yalnız onaylı pasifleştirmedir.
- Açık ortak form oluştururken ad, e-posta, 8–72 UTF-8 bayt parola, yerel tekrar ve atanabilir rol alır. PUT yalnız ad, rol ve aktiflik taşır. Kota ve çakışmada taslak korunur. Tek gönderim yap.
- OWNER diğer üç rolü, ADMIN yalnız EMPLOYEE/VIEWER hedeflerini kendi izinleriyle yönetir. Kendi hesabı ve OWNER korunur.
- Koyu rol ekranı katalog açıklamalarını modüllere ayırır. OWNER rolü sabittir. Yalnız roles.update sahibi OWNER diğer rollere tam permissionCodes kümesi gönderebilir. Tavanlar ile dört zorunlu kişisel izin korunur. Kaydet, iptal, kaydedilmemiş değişiklik uyarısı gerekir.
- Menü, rota ve sağlayıcıları koru. Hesap önbelleklerini ayır. Değişiklik sonrası ilgili kullanıcı, rol, izin, atama ve Dashboard verilerini yenile. /auth/me ile izinleri yeniden doğrula.
- 70 testi koru. DTO, HTTP, izinler, kota, formlar, durumlar, erişim ve dar ekran senaryolarını test çiftleriyle doğrula. Format, analiz, test, debug APK ve emülatör okuma sonuçlarını günlüğe ve matrise yaz. Üretimde kullanıcı veya rol değiştirme. Canlı yazmaları ayrı planla. SDK, backend ve web kaynaklarını koru. Ekip yönetimi, commit ve push kapsam dışıdır.
