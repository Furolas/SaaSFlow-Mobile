# M06 · Dashboard (S03)

Mobil-SaaS içinde M03 bileşenleri, M04 ApiClient ve M05 oturumunu kullanarak Dashboard önizlemesini değiştir. Java CrmDtos ve ObservabilityService ile docs/02, 05, 06, 07 ve 08 belgelerini esas al.

## Kabul kriterleri

- dashboard.read olmadan rota ve GET /dashboard engellenir. Riverpod verisi etkin oturuma bağlıdır. Erişimler gerçek permission kodlarına göre belirlenir.
- Kullanıcı ve şirket profilden gelir. Müşteri, aktif kullanıcı, ekip, altı durumun toplamı ve dağılımı ile dört kullanılan/azami kota API yanıtından gösterilir. Sıfır değerleri koru. Hatalı veriyi boş sonuç gibi gösterme.
- #101010 zemin, #242424 kartlar, #DFFF38 vurgu, açık ve koyu sayaçlar, uyarlanabilir kart düzeni, grafik, hızlı erişim ve yüzen navigasyon kullan. Gelecek modülleri çalışıyor gibi sunma.
- Yükleme iskeleti, hata, boş CRM, tekrar deneme ve çekerek yenilemeyi destekle.
- Mevcut 31 testi koru. DTO, repository, provider, izinler, ekran durumları ve dar ekranı test çiftleriyle denetle. dart format lib test, flutter analyze ve flutter test çalıştır. Android emülatöründe mevcut yetkili hesapla doğrula. Sonuçları uygulama günlüğü, FR matrisi ve modules/dashboard.md içinde kaydet.
- Üretime veri yazma. Uygulamada sentetik istatistik kullanma. Backend, web, SDK ve diğer CRM modüllerini değiştirme. Commit veya push yapma.
