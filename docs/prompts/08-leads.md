# M08 · Satış fırsatları ve aktiviteler

S07–S09 ekranlarını M03–M07 temeliyle geliştir. Java CrmDtos, LeadService ve LeadController ile PDD 02, 05, 06, 07 ve 08 belgelerindeki sözleşmeleri uygula.

- Koyu liste yalnız durum filtresi, sayfalama, yenileme, bekleme, hata ve boş sonuç içerir. Dashboard ve alt çubuk gerçek rotaları açar.
- Açık detayda müşteri, değer, altı durum, sorumlu ve tarihler görünür. Kayıp ayrı gösterilir. Durum PATCH, silme onaylı DELETE kullanır. Sunucu durum aktivitesini üretir. Geçmiş sayfalı, yeni aktivite 1–1000 karakter ve boş olmayan metindir.
- Ortak formda başlık 3–150, müşteri UUID zorunlu, sorumlu isteğe bağlı, değer negatif olmayan 12+2 basamaklı JSON sayısıdır. Para birimi varsayma. Mevcut atamayı koru. Başka kullanıcı seçimi users.read ve aktif şirket üyeliği gerektirir.
- Rota, görünüm ve sağlayıcılarda izinleri denetle. Hesap önbelleklerini ayır, yazmadan sonra ilgili listeleri, kartı, geçmişi ve Dashboard kotalarını yenile. Yazmayı otomatik tekrarlama.
- Önceki 55 testi koru. Modeller, sekiz HTTP işlemi, atama, izinler, değişiklikler, hatalar, dar ekran ve izolasyonu yerel test çiftleriyle doğrula. Format, analiz, test ve Android debug APK sonuçlarını kaydet. Emülatörde canlı okuma yap. Yazma kabulünü ayrı planla. Backend, web ve SDK sürümünü koru. Commit veya push yapma.
