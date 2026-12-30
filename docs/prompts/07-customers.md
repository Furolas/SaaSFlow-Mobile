# M07 · Müşteri yönetimi ve notlar

S04–S06 için M03 tema ve bileşenlerini, M04 ApiClient, ApiError ve PaginatedResponse sınıflarını, M05 izinlerini, M06 hesap bazlı sağlayıcılarını kullan. Java CustomerController, CustomerService ve CrmDtos sözleşmesi ile docs/02, 05, 06, 07 ve 08 belgelerini izle.

## Kabul kriterleri

- Koyu liste ad veya e-posta ile gecikmeli sunucu araması, sıfırdan başlayan sayfalama, yenileme, yükleme, hata ve boş durum sunar. Son arama kazanır.
- Açık detay kimlik ve iletişim alanlarıyla iki tarihi gösterir. Notlar ayrı yüklenir ve sayfalanır. Yazar kimliği API’den gelir. Silme onaylıdır. Bağlı fırsat çatışmasında müşteri korunur.
- Ortak açık form POST ve PUT kullanır. Kırpılmış ad 3–150, e-posta isteğe bağlı ve geçerli en fazla 254, telefon isteğe bağlı 10–20 karakterdir. Boş seçenekler null gider. Hata taslağı korur. Not boş olamaz ve en fazla 1000 karakterdir.
- customers ve notes izinleri rota ve işlem bazında uygulanır. Not silme yazar veya OWNER/ADMIN olmayı da gerektirir. Liste, detay ve özet başarılı yazmadan sonra güncellenir. Hesap değişince eski içerik bırakılır.
- Önceki 41 testi koru. DTO, sekiz HTTP işlemi, izin, arama, sayfalama, doğrulama, hata, oturum izolasyonu ve ekranları test çiftleriyle denetle. dart format lib test, flutter analyze, flutter test ve Android APK derlemesini çalıştır. Emülatörde mevcut şirketi salt okunur doğrula. Canlı yazma ayrı onaylı test kayıtlarına bağlıdır.
- Backend, web, SDK, veritabanı ve satış fırsatı kapsamını koru. Yazma isteğini otomatik tekrarlama. Commit veya push yapma. Sonuçları modül belgesine, günlüğe ve FR matrisine işle.
