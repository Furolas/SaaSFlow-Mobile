# Mobil doğrulama planı

| Katman | Planlanan örnekler | Kabul kanıtı |
|---|---|---|
| Dart birim | DTO null alanları, sayfa/dizi farkı, 7/8/72/73 UTF-8 bayt, rol tavanı ve atanabilir hedefler | flutter test çıktısı ve ilgili FR |
| Widget | Yükleme → veri/boş/hata; form sınırları, 409'da taslak, VIEWER eylemleri, doğrudan rota koruması ve büyük yazı | Ekran kimliği, beklenen/gözlenen sonuç |
| Android entegrasyon | Kayıt, tekrar açılış, iki oturumda logout, CRM CRUD ve alt kayıtlar, ekip üyeliği, plan/kota, kişisel bildirim ve audit | Uzak test ortamı, backend SHA, cihaz/API seviyesi, hesap rolü, test adı ve sonuç |
| Derleme ve kabul | flutter analyze, flutter test, flutter build apk --debug; imzalı APK ile emülatörde manuel kabul | Gerçek komut, çıkış kodu, geçen/kalan/atlanmış senaryolar ve teslim APK bilgisi |

Birim/widget testlerinde sentetik fixture ve sağlayıcı ikamesi kullanılabilir. Canlı yazma, açık onay ve yalıtılmış sentetik hesaplar gerektirir. M12.2 sırasında ayrı test sunucusu yerine onaylanan iki sentetik şirket canlı API üzerinde kullanıldı. [Kabul raporu](testing/live-acceptance-report.md) kayıt kapsamını, temizlik ve kalan test verilerini açıklar.

Mobil sonuçlar [FR matrisine](requirements-traceability.md) bağlanır. Mevcut Maven/Jenkins ve JaCoCo kapıları [ortak test stratejisinde](https://github.com/Furolas/SaaSFlow/blob/92ecdf4115d695e3daa3cc6ff26f5b67f9ad800a/docs/testing.md) kalır. Mobil sonuçlar için [final raporuna](testing/final-test-report.md) bakın. Java testleri mobil toplamına dahil değildir.
