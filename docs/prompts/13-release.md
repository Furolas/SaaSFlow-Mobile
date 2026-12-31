# M13 — Android yayın hazırlığı

SaaSFlow 1.0.0+1 ve com.saasflow.saasflow_mobile kimliğini koru. Varsayılan Flutter ikonunu ve açılış ekranını marka tasarımına geçir. Web ve mobil istemcilerin ortak Spring Boot ve PostgreSQL mimarisini, HTTPS adresini, JWT saklamayı, Android izinlerini, yedeklemeyi, logları ve önizleme rotalarını denetle.

## Kabul ölçütleri

1. Mevcut anahtarı koru. Yeni anahtar gerekiyorsa sahibi özel terminalde oluştursun. Yerel özellikler ve anahtar dosyaları Git dışında kalsın. Debug sertifikasıyla dağıtıma izin verme.
2. Bağımlılıkları al, biçimlendir, analiz ve tüm testleri çalıştır. [Dağıtım kılavuzundaki](../deployment/android-release.md) üretim adresiyle evrensel release APK derle.
3. apksigner, paket kimliği, sürüm, ARMv7, ARM64, x86_64, boyut ve SHA-256 kontrollerini kaydet. Debuggable paket dağıtma.
4. Emülatörde açılış, canlı giriş, Dashboard, müşteri ve fırsat okuma, gezinme, oturum ve varsa TalkBack kontrolünü kaydet. İmza çakışırsa uygulamayı izinsiz kaldırma.
5. Fiziksel telefon kurulumu ve v1.0.0 GitHub yayın taslağı hazırla. Anahtarları, parolaları ve JWT değerlerini kaydetme. Onaysız dağıtım, tag, commit, push veya canlı yazma yapma. Bekleyen kontrolleri açıkça ayır.
