
Phase M11 — Subscription, Notifications, Profile and Audit Logs

Mevcut Mobil-SaaS Flutter projesini ve PDD belgelerini
incele.

M03–M10 aşamalarında oluşturulan tasarım sistemi,
ApiClient, Riverpod, authentication, authorization,
navigation ve ortak UI bileşenlerini yeniden kullan.

AMAÇ

Mevcut 19 ekranlık SaaSFlow mobil uygulamasının kalan
dört işlevsel ekranını tamamla.

Yeni backend veya veritabanı oluşturma.
Mevcut canlı Spring Boot REST API'yi kullan.

GÖREV 1 — PDD

Aşağıdaki belgeleri oluştur:

- docs/prompts/11-remaining-modules.md
- docs/modules/subscription.md
- docs/modules/notifications.md
- docs/modules/profile.md
- docs/modules/audit-logs.md

Mevcut fonksiyonel gereksinimleri, Java DTO'larını,
servis kurallarını ve API sözleşmesini esas al.

GÖREV 2 — ABONELİK YÖNETİMİ

Aşağıdaki endpoint'leri entegre et:

GET /plans
GET /subscription
PUT /subscription

Gerekli Plan, Subscription, Quota ve PlanChoice
modellerini oluştur.

Mevcut ortak Quota modelini yeniden kullan.

SubscriptionRepository ve Riverpod provider
altyapısını oluştur.

Subscription ekranında:

- Mevcut abonelik planı
- Abonelik başlangıç ve güncelleme tarihleri
- Kullanıcı kullanım kotası
- Müşteri kullanım kotası
- Satış fırsatı kullanım kotası
- Ekip kullanım kotası
- Kullanım yüzdesi ve ilerleme çubukları
- Mevcut plan kataloğu
- FREE ve PRO plan karşılaştırması
- Yetkiye bağlı plan değiştirme
- Plan değişikliği onay penceresi
- Loading, error ve empty state
- Pull-to-refresh

Backend tarafından döndürülen güncel kota ve plan
değerlerini kullan.

Plan değişikliğinde hedef planın limitleri mevcut
kullanımı karşılamıyorsa backend'in 409
QUOTA_EXCEEDED hatasını anlaşılır şekilde göster.

Gerçek ödeme entegrasyonu bulunmadığını dikkate al.
Sahte fiyat, kart ödeme formu veya ödeme işlemi ekleme.

Plan değişikliğini mevcut backend'in simüle edilmiş
abonelik işlemi olarak sun.

OWNER ve ADMIN için gerçek permission kodlarını
kontrol et. Plan değiştirme işlemini backend'in
izin verdiği kullanıcılarla sınırla.

GÖREV 3 — BİLDİRİMLER

Aşağıdaki endpoint'leri entegre et:

GET /notifications
PATCH /notifications/{id}/read
PATCH /notifications/read-all

Notification modelini oluştur:

- id
- title
- message
- readAt
- createdAt

Kesin alan tiplerini Java DTO sözleşmesinden doğrula.

NotificationRepository ve Riverpod provider oluştur.

Notifications ekranında:

- Bildirim başlığı
- Bildirim mesajı
- Oluşturulma tarihi
- Okundu ve okunmadı görünümü
- Yeni bildirim göstergesi
- Tekil bildirimi okundu işaretleme
- Tüm bildirimleri okundu işaretleme
- Sayfalama
- Pull-to-refresh
- Loading, error ve empty state

Backend tarafından desteklenmeyen bildirim silme
ve push notification özelliklerini ekleme.

Ayrı okunmamış bildirim sayısı endpoint'i bulunmadığı
için ilk sayfadaki kayıtları toplam okunmamış
bildirim sayısı olarak gösterme.

Dashboard üzerindeki bildirim bağlantısını gerçek
Notifications ekranına bağla.

Gerçek notifications.read ve notifications.update
izinlerini kontrol et.

GÖREV 4 — PROFİL

Mevcut M05 authentication repository ve UserProfile
modelini yeniden kullan.

Endpoint'ler:

GET /auth/me
PATCH /auth/me
POST /auth/logout

Profile ekranında:

- İsim baş harflerinden avatar
- Ad soyad
- E-posta adresi
- Şirket adı
- Kullanıcı rolü
- Mevcut izinler
- Ad soyad düzenleme
- Oturum kapatma
- Çıkış onay penceresi

Profil güncellemesinde yalnızca backend tarafından
desteklenen fullName alanını gönder.

Ad soyad validasyonu:
Kırpıldıktan sonra 3–150 karakter.

E-posta ve kullanıcı rolünü düzenlenebilir gösterme.

Backend tarafından desteklenmeyen parola değiştirme,
profil fotoğrafı yükleme veya hesap silme
işlevleri ekleme.

Başarılı profil güncellemesinden sonra merkezi
authentication state'i güncelle.

Dashboard karşılama alanındaki kullanıcı adı da
güncellenmelidir.

Mevcut logout mekanizmasını yeniden kullan.
Tüm cihazlardaki oturumları etkileyen çıkış
davranışını kullanıcıya açıkça belirt.

profile.read ve profile.update izinlerini kontrol et.

GÖREV 5 — AUDIT LOGS

Aşağıdaki endpoint'i entegre et:

GET /audit-logs

AuditLog modelini oluştur:

- id
- actorId
- action
- entityType
- entityId
- createdAt

Kesin DTO sözleşmesini doğrula.

AuditRepository ve Riverpod provider oluştur.

Audit Logs ekranında:

- Kronolojik işlem geçmişi
- İşlem türü
- İlgili kayıt türü
- İşlem tarihi ve saati
- İşlemi gerçekleştiren kullanıcı bilgisi
- Sayfalama
- Pull-to-refresh
- Loading, error ve empty state

Okunabilir, modern bir timeline tasarımı kullan.

Backend tarafından aktör adı sağlanmadığında
sahte kullanıcı adı üretme.

Kullanıcı adı çözümleme yapılacaksa mevcut
yetkili kullanıcı repository altyapısını kullan.
Her audit kaydı için ayrı HTTP isteği gönderme.

Audit Logs salt okunur bir ekrandır.

Düzenleme, silme, dışa aktarma veya backend
tarafından desteklenmeyen filtreleri ekleme.

Gerçek audit okuma permission kodunu Java
kaynaklarından doğrula.

GÖREV 6 — TASARIM

Mevcut SaaSFlow premium tasarım sistemini koru:

- Ana koyu zemin: #101010
- Kartlar: #242424
- Vurgu rengi: #DFFF38
- Açık yüzey: #F5F5F5
- Yuvarlatılmış kartlar
- Minimal ikonlar
- Tutarlı tipografi
- Responsive mobil arayüz

Abonelik ekranında plan ve kota kartları kullan.
Bildirimlerde okunmamış kayıtları görsel olarak ayır.
Profilde sade ve düzenli kullanıcı bilgileri sun.
Audit Logs ekranında timeline görünümü kullan.

GÖREV 7 — NAVİGASYON VE AUTHORIZATION

More menüsündeki geçici bağlantıları gerçek
ekran rotalarıyla değiştir.

- Subscription
- Notifications
- Profile
- Audit Logs

Dashboard bildirim ve profil erişimlerini
gerçek ekranlara bağla.

Tüm ekranlarda gerçek backend permission
kodlarını esas al.

UI, route guard ve provider seviyelerinde erişim
kontrollerini uygula.

EMPLOYEE ve VIEWER için backend tarafından izin
verilmeyen abonelik ve audit işlemlerini gösterme.

Gerçekleşmemiş gelecek özellikler için sahte
işlevsel buton bırakma.

Mevcut 19 ekranın navigasyon bağlantılarını kontrol et.

GÖREV 8 — VERİ SENKRONİZASYONU

Başarılı işlemlerden sonra:

- Subscription verilerini
- Dashboard kotalarını
- Bildirim listelerini
- Merkezi kullanıcı profilini
- Gerekli diğer aktif provider'ları

yenile.

Oturum veya şirket değiştiğinde önceki oturuma
ait verileri temizle.

Mevcut HTTP 401/403 yönetimini koru.

GÖREV 9 — TESTLER

Unit ve widget testleri oluştur:

- Model JSON dönüşümleri
- Repository HTTP işlemleri
- Sayfalama ve dizi yanıtları
- Plan ve kota gösterimi
- Plan değiştirme
- Kota aşımı hataları
- Bildirim okundu işlemleri
- Tüm bildirimleri okundu işaretleme
- Profil validasyonu
- Profil güncelleme ve state senkronizasyonu
- Logout
- Audit log görüntüleme
- Permission kontrolleri
- Yetkisiz doğrudan rota erişimi
- Loading, error ve empty state
- Responsive ekranlar
- Kullanıcı ve şirket bazlı önbellek izolasyonu

Mevcut 104 otomatik testi koru.

GÖREV 10 — 19 EKRAN KONTROLÜ

Planlanan ekranların tamamını doğrula:

1. Login
2. Register
3. Dashboard
4. Customer List
5. Customer Detail
6. Customer Form
7. Lead List
8. Lead Detail
9. Lead Form
10. User List
11. User Form
12. Role Management
13. Team List
14. Team Detail
15. Team Form
16. Subscription
17. Notifications
18. Profile
19. Audit Logs

Her ekranın gerçek işlevini, navigasyon bağlantısını,
API entegrasyonunu ve yetkilendirmesini kontrol et.

Create ve edit durumlarını ayrı ekran sayma.

KISITLAMALAR

- Backend ve web kaynak kodlarını değiştirme.
- Yeni endpoint, backend veya tablo oluşturma.
- Sahte istatistik veya kullanıcı verisi gösterme.
- Production veritabanına otomatik test verisi yazma.
- Yazma isteklerini otomatik tekrar gönderme.
- Flutter SDK'yı güncelleme.
- Git commit veya push yapma.

DOĞRULAMA

- dart format lib test
- flutter analyze
- flutter test
- Android debug APK derlemesi
- Android emülatöründe son dört ekranın kontrolü
- Canlı API üzerinden salt okunur doğrulama
- 19 ekranlık navigasyon kontrolü

Canlı yazma işlemlerinin kabul testlerini ayrı
olarak belgele.

docs/implementation-log.md ve
docs/requirements-traceability.md dosyalarını
gerçek test ve doğrulama sonuçlarıyla güncelle.

Oluşturulan ekranları, API entegrasyonlarını, kullanılan
15 tabloyu, test sonuçlarını, 19 ekran kontrolünü ve
kalan kabul testlerini Türkçe raporla.
