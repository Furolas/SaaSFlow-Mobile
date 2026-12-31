# Flutter istemci mimarisi

Android uygulaması Dart ile geliştirilir. Ekrandan gelen eylem Riverpod üzerinden ilgili repository'ye iletilir. Repository Dio ile REST çağrısı yapar, yanıtı tipli Dart modeline dönüştürür. Widget yalnız yükleme, veri veya hata durumunu çizer. İşlem yetkisi ve kota kararı sunucuya aittir.

| Araç | Kullanım kararı |
|---|---|
| Flutter + Dart | Tek Android istemcisi. Kimlikleri String, zamanları UTC olarak ayrıştır. Para girişini iki ondalık basamağa göre doğrula. |
| Material 3 | Tema, giriş alanları, AppBottomNavigation, odak ve erişilebilirlik için SDK bileşenleri. |
| Dio | HTTPS taban adresi, Bearer başlığı, zaman aşımı ve iptal tek istemcide. Yazma isteklerini bağlantı hatasında otomatik tekrarlama. |
| Riverpod (flutter_riverpod) | Oturum, sayfalama, filtre ve ekranın asenkron durumunu taşı. Kullanıcı değişiminde şirkete bağlı veriyi bırak. |
| GoRouter (go_router) | Oturum geri yüklenene kadar korumalı rotayı beklet. Derin bağlantı ve menü aynı izin denetimini kullanır. |
| Flutter Secure Storage (flutter_secure_storage) | Android üzerinde token saklama, okuma ve silme; testte saklama arayüzü değiştirilebilir. |
| Flutter Test (flutter_test) | SDK ile model, provider ve widget senaryoları. |
| Cihaz ve canlı kabul | Android emülatörü, ADB, tarayıcı ve HTTP üzerinden [kabul senaryoları](testing/live-acceptance-report.md) çalıştırıldı. |

[lib/app](../lib/app) tema ve yönlendirmeyi, [lib/core](../lib/core) yapılandırma, HTTP ve güvenli saklamayı içerir. [lib/features](../lib/features) içinde auth oturumu, identity kullanıcı ve rolleri, account abonelik, bildirim, profil ve denetimi yönetir. Dashboard, müşteriler, fırsatlar ve ekipler kendi modüllerinde yer alır.

Uzak API adresi ortama göre sağlanır. Mobil yapılandırma yalnız herkese açık adresi içerir. Bağlantı hatası ve soğuk başlangıçta tekrar deneme sunulur; kullanıcıdan gelen bir yazma isteğinin sonucu belirsizse kayıt yeniden okunur.
