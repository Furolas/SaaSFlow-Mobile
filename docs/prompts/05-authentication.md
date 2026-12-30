# M05 · Kimlik doğrulama ve yetkilendirme

Mobil-SaaS içinde M03 temasını ve M04 Dio/Riverpod istemcisini kullan. S01 ve S02 koyu formlarını, güvenli depoyu ve GoRouter korumalı önizlemeyi ekle. Java IdentityDtos sözleşmesini izle. Backend, web, SDK ve üretim verilerini değiştirme. Gizli bilgi kaydetme veya loglama.

## Kabul ölçütleri

- Login 200 ve Register 201 ile dönen Session kullanılır. Şirket 3–100, ad 3–150, e-posta en fazla 254 karakter, parola 8–72 UTF-8 bayttır. Tekrar yalnız cihazda kontrol edilir. Yüklemede çift gönderim engellenir.
- Yalnız JWT güvenli depoya yazılır. Açılışta süre ve /auth/me kontrol edilir. 30 dakikalık oturum yenilenmez. 401 temizler, 403 izinleri yeniden kontrol eder, ağ hatası tekrar denenebilir.
- Dört rol için menüler ve doğrudan rotalar güncel izinleri uygular. Dashboard ve CRM önizleme olarak kalır.
- Onaylı çıkış tüm cihazları etkiler. Yerel durum temizlenir ve uzak iptal doğrulanamazsa bildirilir.
- Mevcut 16 testi koru. Test çiftleriyle form, DTO, güvenli saklama, oturum, hata ve rota senaryolarını doğrula. flutter pub get, dart format lib test, flutter analyze ve flutter test çalıştır. Android emülatöründe iki formu incele. Sonuçları uygulama günlüğü ve FR-01–03 matrisine işle.
