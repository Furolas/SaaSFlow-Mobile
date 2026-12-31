# SaaSFlow Android 1.0.0 · M13

**GitHub yayını tamamlandı.** 31.12.2026 · SaaSFlow 1.0.0+1 · com.saasflow.saasflow_mobile · Android API 24 ve üstü, hedef API 36.

- Dosya boyutu 55.202.709 bayt (52,65 MiB).
- SHA-256 `085d69ef84c0e9642bcf55c5f7329ee666d6ae1d2c3b2d605db88cfee2912635`
- Android Build Tools 37.0.0 apksigner v2 doğrulaması geçti. V3 imzası yok. Paket sertifikası yerel keystore sertifikasıyla eşleşti. Debuggable bayrağı kapalı. Üç ABI içinde hem Flutter hem uygulama kütüphaneleri doğrulandı. İmza yapılandırması veya keystore APK içine konulmadı.
- İlk paketleme denemesi başarısız oldu. Üretim komutuyla yeniden derlendi, imza, manifest ve ABI denetimleri ayrı yürütüldü. Dağıtım kopyası ve checksum yerel olarak oluşturuldu.

## Yerel anahtar ve yedek

Windows PowerShell'i proje kökünde aç. Terminal kaydı ve ekran paylaşımını kapat. Daha önce dağıtılmış uygulamada aynı anahtar gerekir. Mevcut keystore'u koru. Yerel yapılandırma zaten varsa üzerine yazma.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tool\setup-release.ps1
```

- İlk soruda mevcut dosyanın tam yolunu gir. İlk yayın için Enter varsayılan kullanıcı dizinindeki özel dosyayı seçer. Dosya yoksa betik JDK keytool ile RSA 3072, PKCS12 ve 10.000 günlük sertifika oluşturur. Yeni anahtar yalnız ilk kurulum içindir.
- Takma adı, parolayı ve sertifika bilgilerini doğrudan terminalde gir. Sertifika kimliği APK'dan okunabilir. Özel kişi bilgisi kullanma. Yeni PKCS12 için son parola sorusunda Enter aynı parolayı seçer.
- Gradle, UTF-8 biçimli android/key.properties dosyasındaki storeFile, keyAlias, storePassword ve keyPassword alanlarını okur. Bu yerel dosyada parolalar düz metindir. Betik yeni dosyaların erişimini Windows kullanıcısıyla sınırlar. İçeriği paylaşma, yazdırma veya Git'e ekleme.
- Anahtarı şifrelenmiş çevrimdışı bir ortama yedekle. Kurtarma bilgisini ayrı bir parola yöneticisinde tut. Yedekten geri yüklemeyi güvenli ortamda doğrula. Anahtar kaybı doğrudan APK güncellemelerini engeller.
- Git kontrolü için `git check-ignore android/key.properties example.jks example.keystore example.p12 .env` ve `git ls-files -ci --exclude-standard` kullan. İkinci komut boş dönmeli.

## Üretim ve doğrulama

```powershell
flutter pub get
dart format lib test
flutter analyze
flutter test
powershell -NoProfile -ExecutionPolicy Bypass -File .\tool\package-release.ps1
```

Son betik aşağıdaki evrensel APK komutunu çalıştırır. Derleme başarısızsa eski paketi kopyalamaz.

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://saasflow-api-jiz4.onrender.com/api/v1
```

Gradle yerel özel anahtarı ve sertifika geçerliliğini denetler. Betik Android SDK apksigner ile imzayı doğrular ve Android Debug kimliğini reddeder. aapt ile uygulama adı, paket, sürüm, INTERNET ve debuggable durumunu kontrol eder. APK içinde arm64-v8a, armeabi-v7a ve x86_64 için libapp.so ve libflutter.so arar. Son olarak bayt sayısı ve SHA-256 üretir.

| Çıktı | Başarılı derleme sonrası konum |
|---|---|
| Derleme | build/app/outputs/flutter-apk/app-release.apk |
| Dağıtım | build/distribution/v1.0.0/SaaSFlow-1.0.0.apk |
| Bütünlük | build/distribution/v1.0.0/SaaSFlow-1.0.0.apk.sha256 |

## Cihaz kabulü

1. Tercihen temiz bir emülatörde `adb -s DEVICE_ID install build/app/outputs/flutter-apk/app-release.apk` çalıştır. Mevcut kurulumda güncelleme için -r kullan. INSTALL_FAILED_UPDATE_INCOMPATIBLE durumunda aynı paket farklı imzalıdır. Durumu bildir, onaysız kaldırma veya veri silme yapma.
2. Koyu açılış ve katman simgesini, oturumsuz giriş sayfasını kontrol et. Kullanıcı parolasını cihazda kendisi girer. Hata ile gerçek boş listeyi ayır.
3. Kullanıcının yetkisi kapsamında Dashboard, müşteriler ve fırsatları salt okunur aç. Alt menü, geri, yenileme, uygulamayı yeniden açma ve oturum geri yüklemeyi kontrol et. Çıkışın diğer oturumları etkileyebileceğini dikkate al.
4. TalkBack varsa alan adları, parola görünürlüğü, Kaydet, kota duyuruları ve odak sırasını doğrula. Yoksa çalıştırılmadı olarak kaydet.
5. Fiziksel telefonda yayın APK ve SHA-256 dosyasını güvenilen kaynaktan indir. Bilgisayarda `Get-FileHash .\SaaSFlow-1.0.0.apk -Algorithm SHA256` çıktısını yayımlanan değerle karşılaştır. Eşleşirse APK'yı USB ile aktar, dosya yöneticisinde aç, gerekirse yalnız bu kaynak için yükleme izni ver. Kurulum sonrası geçici izni kaldır. İmza çakışmasında uygulamayı kaldırmadan önce veri kaybı riskini değerlendir.

## M13.2 · GitHub yayını

[v1.0.0](https://github.com/Furolas/SaaSFlow-Mobile/releases/tag/v1.0.0) · [APK](https://github.com/Furolas/SaaSFlow-Mobile/releases/download/v1.0.0/SaaSFlow-1.0.0.apk) · [SHA-256](https://github.com/Furolas/SaaSFlow-Mobile/releases/download/v1.0.0/SaaSFlow-1.0.0.apk.sha256)

**SaaSFlow 1.0.0 Android** · 19 ekran, 15 ortak uygulama tablosu ve OWNER, ADMIN, EMPLOYEE, VIEWER rolleri. Mobil ve web istemcileri aynı canlı Spring Boot API üzerinden PostgreSQL verilerini kullanır. Müşteri, fırsat, ekip, rol, abonelik, bildirim ve denetim işlemleri izinlere bağlıdır.

134 otomatik test geçti. Son ölçülen satır kapsamı %93,79 (M12.3). M12.2 canlı turunda 31/32 geçti. M12.3 ile üç görsel bulgu giderildi. TalkBack odak turu kısmen tamamlandı. Sesli duyurular ve kapsamlı U1 tekrarı açık. Uygulama internet ve geçerli hesap gerektirir. Sunucunun ilk yanıtı gecikebilir.

SaaSFlow-1.0.0.apk · 55.202.709 bayt · SHA-256 `085d69ef84c0e9642bcf55c5f7329ee666d6ae1d2c3b2d605db88cfee2912635`

Kurulum için sürüm eklerinden APK ve .sha256 dosyalarını indir, özeti karşılaştır, ardından APK'yı Android dosya yöneticisiyle yükle. Debug sürümü ile imza uyumsuzluğu olabilir.

31.12.2026 tarihinde kullanıcı onayıyla GitHub REST API üzerinden 4919f69 revizyonu yayımlandı. Önce taslakta iki dosya doğrulandı, ardından herkese açık indirmeler tamamlanıp yerel dosyalarla karşılaştırıldı. Proje sahibi gerçek telefonda uygulamanın açıldığını doğruladı.

M13 emülatör kabulünde kullanıcı girişi, canlı Dashboard, müşteri ve fırsat listeleri, alt menü ve yeniden başlatma sonrası oturum geri yükleme geçti. Testler salt okunur yürütüldü. TalkBack ile giriş ve form odağı sınandı. Tüm sesli duyurular ve telefonda uçtan uca kullanım henüz doğrulanmadı.
