# M02 · Flutter Android proje kurulumu için görev

Mobil-SaaS/docs/ altındaki M01.2 belgelerini ve docs/03-technical-architecture.md dosyasını oku. Bu prompt M02 başlatıldığında uygulanır. Hedef Mobil-SaaS depo kökünde derlenebilir Android Flutter iskeletidir.

1. Çalışma dizininin Mobil-SaaS olduğunu git rev-parse --show-toplevel ile doğrula ve git status --short çıktısını kaydet. Kullanıcı dosyalarını koru. flutter --version, dart --version, flutter doctor -v ve flutter devices ile ortamı kaydet. Eksik araç veya Android lisansı varsa gerçek engeli bildir.
2. Mobil-SaaS kökünden flutter create --platforms=android --project-name saasflow_mobile . komutuyla yalnız Android hedefini oluştur. Mevcut docs/ içeriğini ve depo geçmişini koru. Sunucu, web, migration, Jenkins ve dağıtım dosyalarının kapsamını koru.
3. Varsayılan örneği küçük bir Material 3 başlangıç görünümüne uyarla ve örnek widget testini bu görünüme bağla. M02'de özellik ekranları, kimlik işlemleri ve test verisi oluşturma. SDK dışı paketleri kullanan ilk aşamada ekle.
4. Mobil-SaaS kökünde flutter analyze, flutter test ve flutter build apk --debug çalıştır. Android cihaz/emülatör varsa flutter run -d <cihaz> ile açılışı gözlemle. Engellenen doğrulamayı ve nedenini açıkça yaz.
5. docs/implementation-log.md dosyasına tarih, SDK, dosyalar, komutlar, sonuç ve engelleri ekle. git status --short ile kapsamı doğrula. Commit veya push yapma.

Kabul için Android iskeleti, çalıştırılmış analiz ve widget testi, debug APK ve cihaz doğrulamasının durumu raporlanmalıdır. Uzak API entegrasyonu M03–M04 kapsamındadır.
