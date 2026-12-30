# M12 · Manuel kabul planı

**Durum: Planlandı.** A, R, W ve U adımları bu fazda canlı kabul olarak yürütülmedi. [Çalıştırılan kontroller](final-test-report.md) · [Rol turları](role-permission-matrix.md)

## Ortam ve kayıt

1. Ayrılmış uzak test API’sini, web istemcisini ve Android derlemesinin API_BASE_URL değerini karşılaştır. İki istemci aynı test ortamına bağlanmalı. Varsayılan canlı adresle kayıt açma. Ortam veya yazma onayı belirsizse dur.
2. Onaylı test şirketi A ve izolasyon için ayrı B kullan. Yeni kayıt senaryosunda A oluşturulacaksa işlemi yalnız ayrılmış ortamda yürüt. Test e-postaları ve benzersiz koşu öneki kullan. Mevcut şirketleri, gerçek müşteri verilerini ve parolaları kanıta alma.
3. Başlangıçta sürüm, backend revizyonu, cihaz/API, saat, rol, plan, dört sayaç ve izin kümesini kaydet. Her satırda adımları soldan sağa uygula. Bir yazma zaman aşımında önce listeyi ve geçmişi yeniden oku. İşlemi körlemesine yineleme.
4. Her senaryonun kaydı için şu alanları doldur. Başarısızlıkta son güvenli adıma dön ve bağımlı testleri bloke olarak işaretle.

| Kimlik | Derleme / cihaz | Şirket / rol | Beklenen | Gözlenen / HTTP | Maskeli kanıt | Sonuç / tarih |
|---|---|---|---|---|---|---|
| … | … | … | … | … | … | Bekliyor |

## A · Uçtan uca kabul

| Kimlik ve FR | Sıralı adımlar | Beklenen sonuç |
|---|---|---|
| A01 · 01 | Kayıt ekranını aç → test şirketi, ad, benzersiz e-posta ve iki eş parola gir → bir kez kaydet → ayrı oturumsuz cihazda aynı e-postayı dene | İlk kayıt 201, OWNER ve FREE ile oturum açılır. İkinci kayıt 409, taslak korunur |
| A02 · 02 | Girişte bir kez yanlış, sonra doğru test parolası kullan → uygulamayı kapat ve geçerli süre içinde tekrar aç → süre bitiminden sonra tekrar dene | Hatalı girişte genel uyarı, başarılı girişte izinli ilk ekran, geçerli oturumda /auth/me, süresi bitince giriş |
| A03 · 11,12 | FREE kotalarını kaydet → PRO seçimini iptal et → yeniden seçip onayla → Dashboard ve aboneliği yenile | İptalde değişiklik yok. Onayda plan ve dört limit güncellenir, ödeme yok. Dört aktif hesap için önce PRO gerekir |
| A04 · 08 | OWNER ile ADMIN, EMPLOYEE ve VIEWER test kullanıcılarını oluştur → rollerini kontrol et → VIEWER hesabını onayla pasifleştir → tekrar etkinleştir | Listede doğru roller, aktif sayaç −1 ve +1, pasif hesapla giriş reddi. Kullanıcı verisi silinmez |
| A05 · 09,03 | R1–R5 turlarını uygula → izin güncellemesini önce iptal, sonra onayla → ikinci cihazda uygulamaya yeniden odaklan | İptalde PUT yok. Onayda yalnız seçilen rol değişir, tavan korunur. Sonunda ilk izinleri geri yükle |
| A06 · 04 | Müşteri aç → kısa adı reddet → benzersiz ad ve boş iletişim alanlarıyla kaydet → ara → telefon ve adı düzenle → tekrar aç | Tek kayıt, boş alanlar null, güncel değerler ve müşteri sayacı +1 |
| A07 · 05 | EMPLOYEE olarak müşteriye boş not dene → geçerli not ekle → farklı yazarın notunu kontrol et → kendi notunu önce iptal sonra onayla sil | Boş metin gönderilmez. Yetkisiz silme yok. İptalde not kalır, onayda kalkar |
| A08 · 06 | OWNER olarak müşteriye NEW fırsatı aç → EMPLOYEE ata → tutar ve başlığı düzenle → bağlı müşteriyi silmeyi dene | Tek fırsat ve doğru tutar, aktif sorumlu, müşteride 409 ve iki kaydın korunması |
| A09 · 06,07 | Fırsatı CONTACTED yap → aktivite ekle → detayı ve Dashboard’u yenile | NEW bir azalır, CONTACTED bir artar, toplam sabit. Geçmişte durum değişimi ve tek yeni aktivite |
| A10 · 10 | Ekip oluştur → adını değiştir → aynı adı farklı harf büyüklüğüyle tekrar oluşturmayı dene | İlk ekleme +1, düzenleme sayıyı değiştirmez. Tekrarda 409, taslak korunur |
| A11 · 10 | Aday listesini sayfala → aktif kullanıcı ekle → ikinci oturumdaki eski seçiciden aynı kişiyi ekle → çıkarma iptali ve onayını dene | Pasifler ve mevcut üyeler önerilmez. Yarışta 409 ve tek üyelik. Çıkarma hesabı etkilemez |
| A12 · 13 | Atama bildirimi alan kullanıcıyla zili aç → birini okundu yap → tümünü işaretle → diğer alıcıyı kontrol et | İlkinde tek readAt, toplu işlemde tüm sayfalar güncel. Diğer alıcı değişmez. İlk sayfadan toplam türetilmez |
| A13 · 02 | Profilde 2 ve 151 karakteri dene → geçerli adı kaydet → Dashboard’a dön → yenile → ilk adı geri yükle | Hatalı adlar reddedilir. Yalnız fullName değişir, karşılama eşleşir |
| A14 · 11,12 | Dört aktif kullanıcı varken FREE geçişini onayla → kullanım sınır altına inene kadar yalnız test hesaplarını pasifleştir → diğer limitleri de kontrol ederek yeniden seç | İlkinde 409 QUOTA_EXCEEDED ve PRO korunur. Tüm kaynaklar limitte veya altındaysa geçiş başarılı |
| A15 · 04,06,10 | Ekip silmeyi iptal edip onayla → fırsatı sil → müşteriyi sil → listeleri ve kotaları yenile | İptalde veri korunur. Üyelikler kalkar, kullanıcı hesabı kalır. Üç kaynak sayacı başlangıca döner |
| A16 · 14 | OWNER ile geçmişi aç → sonraki sayfayı kontrol et → A işlemlerinin tür, kimlik, aktör ve saatlerini karşılaştır → B geçmişine geç | Yeni kayıtlar üstte, silinen kayıtların geçmişi kalır, şirketler karışmaz |
| A17 · 02 | Aynı hesapla iki cihazda oturum aç → birinde çıkışı iptal et → yeniden onayla → diğerinde korumalı veri yenile | İptalde oturum sürer. Sunucu çıkışı 204, yerel token silinir, diğer cihazda sonraki istekte 401 |

## W · Web ve mobil

A06–A13 sırasında aynı şirket ve yetkili hesaplarla uygula. Her yönde hedef listeyi elle yenile. Anlık iletim varsayma.

| Kimlik | İşlem | Beklenen |
|---|---|---|
| W1 | Webde benzersiz müşteri oluştur → mobilde ara ve detayı aç | Aynı kayıt ve iletişim bilgileri, tek artış |
| W2 | Mobilde ikinci müşteri oluştur → webi yenile → webde düzenle → mobilde tekrar aç | Aynı kimlik, yeni değerler, çift kayıt yok |
| W3 | Mobilde fırsat aç → webde durumu değiştir → mobilde filtre ve geçmişi yenile | Durum ve geçmiş iki tarafta eşleşir |
| W4 | Webde test kullanıcısının rolünü değiştir → mobilde yeniden giriş yap → mobilde rol iznini değiştir → web profilini yenile | Rol atamasında eski oturum reddedilir, güncel menüler izin kümesine uyar |
| W5 | Her iki Dashboard’u aynı yazma sonrasında yenile | Müşteri, aktif kullanıcı, ekip, toplam ve durum bazlı fırsat sayıları eşleşir |
| W6 | A03 ve A14 sonrasında iki istemcide plan ve kullanımı yenile | Aynı plan ve dört used/max çifti. Reddedilen geçişte eski kotalar korunur |

## U · Ekran ve bağlantı turu

- U1. [19 ekran tablosu](final-test-report.md) sırasıyla her izinli ekranı 320×640 ve normal telefonda, normal ve büyütülmüş yazıyla aç. Uzun ad ve e-posta, TalkBack etiketleri, klavye, kaydırma, sistem geri ve araç çubuğu geri davranışını ayrı kaydet. Detaydan listeye, formdan doğru hedefe dönülmeli.
- U2. Boş şirkette listeleri aç. Yavaş bağlantıda yüklemeyi, bağlantı kesilince hata ve yeniden denemeyi doğrula. Veri geri geldiğinde önceki şirketin kayıtları görünmemeli.
- U3. Formlarda geçersiz giriş, çift dokunma, 409 ve zaman aşımını dene. Alan hatası anlaşılır olmalı, başarısız kayıt taslağı korumalı, çift yazma olmamalı. Silme onayını iptal et ve kayıt varlığını kontrol et.
- U4. İki farklı test hesabı arasında geçiş yap. Önceki ekran, adaylar ve arama sorgusu geri tuşuyla açılmamalı. Korumalı rotayı oturumsuz açınca giriş görünmeli.

## Kapanış

W1 ve W2 kayıtlarını da bağımlılık sırasıyla kaldır. Yalnız koşu kimliğiyle oluşturulmuş kayıtları temizle. İlk izinlere, plan ve profil değerlerine dön. Kullanıcı silme pasifleştirmedir. Audit geçmişi ve okundu işareti geri alınamaz. Şirket silme ucu yoktur. Kalıcı test verisini kayıt altına al ve ayrılmış ortamın sorumlusuna bırak. Veritabanına doğrudan müdahale etme.
