# Android geliştirme ve kabul durumu

Gerçekleşen sıra [uygulama günlüğüne](implementation-log.md) göre güncellenmiştir. İlk plandaki faz numaraları değişti. S01–19 ve FR-01–16 kimlikleri korunur.

| Aşama | Çıktı | Durum |
|---|---|---|
| M01 / M01.2 | Analiz, PDD, 19 ekran ve 15 tablo | Belgeli |
| M02 | Flutter Android deposu ve araç zinciri | Kuruldu |
| M03 | Material 3 tema ve bileşen galerisi | Galeri yalnız tasarım testlerinde |
| M04 | HTTPS istemcisi, DTO, hata ve kota modelleri | Testli |
| M05 | S01–02 kimlik ve rol koruması | Testli |
| M06 | S03 Dashboard | Testli |
| M07 | S04–06 müşteri ve not | Testli |
| M08 | S07–09 fırsat ve aktivite | Testli |
| M09 | S10–12 kullanıcı, rol ve izin | Testli |
| M10 | S13–15 ekip ve üyelik | Testli, canlı dolu ekip bekliyor |
| M11 | S16–19 abonelik, bildirim, profil, geçmiş | 124 test ve OWNER ile canlı okuma |
| M12 | [Son doğrulama](testing/final-test-report.md) | 128 test, %93,66 satır kapsamı, debug APK başarılı |

## Teslim kapıları

1. [Kabul planı](testing/acceptance-test-plan.md) ve [rol matrisi](testing/role-permission-matrix.md) ile onaylı ayrı ortamda A, R, W ve U adımlarını yürüt. Başarısız senaryoları düzeltip yeniden doğrula.
2. [FR matrisine](requirements-traceability.md) maskelenmiş sonuçları ve derleme kimliğini bağla. Eksik canlı kanıtları tamamlanmış sayma.
3. Ayrı release aşamasında üretim API adresi, sürüm, özel imza ve temiz kurulum/güncelleme testlerini doğrula. İmzalama ve yayın M12 dışında.

## M13 · 31.12.2026

Derleme ve imza tamamlandı. Temel emülatör kabulü geçti. Yayın için ayrıca onay alınacak. Fiziksel telefon ve tam TalkBack turu açık.

İmzalı release APK 31.12.2026 tarihinde doğrulandı. Pixel 4 (Android API 37, x86_64, emulator-5556) üzerinde ayrı ve geçici oturumda temiz kurulum yapıldı. API 34 üzerindeki mevcut debug uygulaması korunuyor. GitHub yayını yapılmadı. [Kılavuz](deployment/android-release.md) · [Test kanıtları](testing/final-test-report.md)

M13 emülatör kabulünde kullanıcı girişi, canlı Dashboard, müşteri ve fırsat listeleri, alt menü ve yeniden başlatma sonrası oturum geri yükleme geçti. Testler salt okunur yürütüldü. TalkBack ile giriş ve form odağı sınandı. Sesli duyurular ve fiziksel telefon kurulumu doğrulanmadı.
