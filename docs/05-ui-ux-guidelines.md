# Android ekran davranışı

Alt gezinmede izinli Dashboard, Customers, Leads ve More hedefleri bulunur. More altında Profile ve izinli yönetim hedefleri yer alır. Yönetim menüsü kullanıcı, rol, takım, abonelik ve denetim rotalarını güncel profile göre gösterir. Bildirimler kişisel gelen kutusundan açılır. Doğrudan bağlantıyla açılan detayda da aynı denetim çalışır. Dashboard izni kaldırılmış kullanıcı uygun ilk hedefe, gerekirse Profile'a yönlendirilir.

- Liste ilk yüklenirken ilerleme göster. Sonraki sayfa yüklenirken mevcut satırları tut. Aramaya bağlı boş sonuçla hiç kayıt bulunmamasını farklı anlat.
- Yeni ve düzenleme kipleri aynı formu kullanır. Geçersiz alanı etiketle, ilk hataya odaklan, sunucu alan hatasını ilgili girdinin yanında göster. Başarılı kayıt tamamlanana kadar ikinci gönderimi engelle.
- Silme, kullanıcı pasifleştirme, rol izinleri ve plan değişikliğinde hedefi ve sonucu onayda göster. Başarısız işlemde taslak ve ekrandaki son doğrulanmış veri korunur.
- Material 3 alan etiketleri ve erişilebilir eylem adları kullan. Durumu renk yanında metinle göster. TalkBack okuma sırası, yazı büyütme, Android geri düğmesi ve klavye açıkken kaydırma ile kaydetmeye erişim kabul testine dahildir.
- Notlar müşteri detayında, aktiviteler lead detayında, üyeler takım detayında açılır. DTO yalnız yazar/sorumlu kimliği sağlıyorsa gerçek kimlik gösterilir. Yetkisiz kullanıcı dizini çağrısı yapılmaz.

Her ekranın boş, hata ve yükleme koşulları [ekran kataloğunda](02-functional-requirements.md) tanımlanır.

## SaaSFlow görsel sistemi

Liste ve özetlerde zemin #101010, kart #242424, ana metin #FFFFFF ve yardımcı metin #999999 kullanır. Detay ve formlarda #F5F5F5 zemin üzerinde beyaz kart, #101010 ana metin ve kontrast için #595959 yardımcı metin kullanılır. #DFFF38 vurgu rengi birincil eylemi ve seçili hedefi koyu yazı veya ikonla belirtir.

Material 3 sistem yazı ailesi, 36 mantıksal piksel sayfa başlığı ve 22 piksel kart başlığı kullanılır. Metin sistem ölçeğini izler. Temel boşluklar 8, 16 ve 24 piksel, kart köşeleri 24, giriş köşeleri 16 pikseldir. Birincil ve ikincil butonlar ovaldir. Durumlar metin ve çizgisel ikonla sunulur. Boş istatistik alanı “Veri yok” gösterir.

Yüzen alt çubuk güvenli alan içinde dört çizgisel hedef gösterir. Seçim oval vurguyla, erişilebilirlik ağacında ise hedef adı ve seçim durumuyla belirtilir. Klavye açıkken çubuk gizlenir. İçerik kaydırılabilir ve geniş ekranlarda ortalanır. Bileşen galerisi yalnız tasarım testlerinde kullanılır. Üretim rotaları S01–S19 ve güncel profil izinlerine bağlıdır.
