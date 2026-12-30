
Phase M10 — Team and Team Member Management

Mevcut Mobil-SaaS Flutter projesini ve PDD belgelerini
incele.

M03–M09 aşamalarında oluşturulan tasarım sistemi,
ApiClient, authentication, navigation, Riverpod ve
identity altyapısını yeniden kullan.

AMAÇ

Mevcut Spring Boot REST API ile çalışan ekip yönetimi
ve ekip üyeliği modülünü geliştir.

GÖREV 1 — PDD

Aşağıdaki belgeleri oluştur:

- docs/prompts/10-teams.md
- docs/modules/teams.md

Mevcut fonksiyonel gereksinimleri, Java DTO ve servis
sözleşmelerini esas al.

GÖREV 2 — API ENTEGRASYONU

Aşağıdaki mevcut endpoint'leri kullan:

GET /teams
POST /teams
GET /teams/{id}
PUT /teams/{id}
DELETE /teams/{id}

GET /teams/{id}/members
POST /teams/{id}/members
DELETE /teams/{id}/members/{userId}

Üye seçimi için mevcut GET /users altyapısını kullan.

Java DTO sözleşmelerini doğrula.

Gerekli modelleri oluştur:

- Team
- TeamInput
- TeamMemberInput

Mevcut identity User modelini yeniden kullan.

TeamRepository ve Riverpod provider altyapısını
oluştur.

Takım üyeleri endpoint'inin sayfalı yanıt yerine
doğrudan JSON dizisi döndürdüğünü dikkate al.

GÖREV 3 — EKİP LİSTESİ

Premium koyu temalı Team List ekranını oluştur.

- #101010 ana arka plan
- #242424 ekip kartları
- #DFFF38 birincil vurgu
- Ekip adı
- Ekip simgesi veya isim baş harfleri
- Oluşturulma tarihi
- Sayfalama
- Pull-to-refresh
- Yetkiye bağlı yeni ekip oluşturma
- Ekip detayına navigasyon
- Loading, error ve empty state

API'nin sağlamadığı üye sayısı veya ekip istatistiklerini
uydurma.

Listeyi doldurmak için her ekibe gereksiz ayrı üye
isteği göndererek N+1 istek problemi oluşturma.

Backend tarafından desteklenmeyen arama veya
filtreleme parametreleri ekleme.

GÖREV 4 — EKİP DETAY EKRANI

Açık temalı premium Team Detail ekranı oluştur.

- Ekip adı
- Oluşturulma tarihi
- Ekip üyeleri
- Üyelerin ad soyad ve e-posta bilgileri
- Rol etiketleri
- Aktif/pasif kullanıcı durumu
- Yetkiye bağlı üye ekleme
- Yetkiye bağlı üye çıkarma
- Ekip düzenleme
- Ekip silme
- Onay pencereleri
- Loading, error ve empty state

Ekip detayını ve üyelerini mevcut ayrı endpoint'lerden
al.

GÖREV 5 — EKİP FORMU

Create ve Edit işlemleri için ortak Team Form
ekranını oluştur.

Form alanı:

- Ekip adı

Backend validasyonları:

- Kırpıldıktan sonra 3–100 karakter
- Boş veya yalnızca boşluk içeren isim kabul edilmez
- Şirket içinde büyük/küçük harften bağımsız
  benzersiz ekip adı
- Abonelik ekip kotası

Tasarım:

- #F5F5F5 arka plan
- Beyaz form bileşenleri
- #DFFF38 kaydet butonu
- Responsive yerleşim
- Alan bazlı hata mesajları
- Çift gönderim engeli
- Başarısız işlemde taslağın korunması

Oluşturma için POST, güncelleme için PUT kullan.

GÖREV 6 — EKİP ÜYELİĞİ

Mevcut kullanıcı repository ve provider altyapısını
yeniden kullan.

Üye ekleme işlemi:

- Aynı şirkete ait aktif kullanıcıları listele.
- Mevcut ekip üyelerini aday listesinden çıkar.
- Sayfalama nedeniyle uygun kullanıcıların gözden
  kaçmamasını sağla.
- Kullanıcı seçimine izin ver.
- POST /teams/{id}/members endpoint'ine
  uygun userId gönder.

Üye çıkarma işlemi:

- Kullanıcıdan onay al.
- DELETE /teams/{id}/members/{userId} kullan.
- İşlem sonrasında üye listesini yenile.

Tekrarlanan üyelik nedeniyle oluşan 409 hatasını
anlaşılır biçimde göster.

Bir kullanıcıyı ekipten çıkarmanın kullanıcı hesabını
silmediğini veya pasifleştirmediğini belirt.

GÖREV 7 — AUTHORIZATION

Java RolePolicy, TeamService ve API sözleşmesinden
gerçek permission kodlarını doğrula.

Kontrol edilmesi gereken izinler:

- Ekip okuma
- Ekip oluşturma
- Ekip güncelleme
- Ekip silme
- Üye okuma
- Üye ekleme ve çıkarma
- users.read

Kesin permission kodlarını uydurma.

OWNER ve ADMIN rolleri gerçek permission listeleri
kapsamında ekip yönetimine erişebilmelidir.

EMPLOYEE ve VIEWER için backend tarafından izin
verilmeyen ekip işlemlerini gösterme.

UI, route guard ve provider seviyelerinde
yetkilendirme uygula.

GÖREV 8 — KOTA VE HATA YÖNETİMİ

Mevcut backend yapılandırmasında:

- FREE plan: 2 ekip
- PRO plan: 10 ekip

Ancak mobil uygulamada güncel kota değerleri için
backend yanıtlarını esas al.

409 conflict, kota aşımı, yinelenen ekip adı ve
yinelenen üyelik hatalarını yönet.

HTTP 401 ve 403 durumlarında mevcut M05 oturum
mekanizmasını kullan.

GÖREV 9 — NAVİGASYON VE SENKRONİZASYON

More menüsündeki ekip yönetimi bağlantısını gerçek
ekip rotalarına bağla.

Dashboard üzerindeki uygun ekip hızlı işlemlerini
gerçek rotalara bağla.

Başarılı işlemlerden sonra:

- Ekip listesini
- Ekip detayını
- Ekip üyelerini
- Dashboard ekip sayısını
- Abonelik kullanım kotasını

gerektiği şekilde yenile.

Oturum ve şirket değişikliklerinde önceki kullanıcıya
ait önbellekleri temizle.

GÖREV 10 — TESTLER

Unit ve widget testleri oluştur:

- Model JSON dönüşümleri
- Repository HTTP işlemleri
- Sayfalama
- Ekip adı validasyonu
- Ekip oluşturma ve güncelleme
- Ekip silme onayı
- Üye listeleme
- Üye ekleme ve çıkarma
- Pasif kullanıcı ekleme engeli
- Yinelenen üyelik hatası
- Ekip kotası
- Permission kontrolleri
- Yetkisiz doğrudan rota erişimi
- Loading, error ve empty state
- Responsive tasarım
- Kullanıcı ve şirket bazlı önbellek izolasyonu

Mevcut 86 testi koru.

KISITLAMALAR

- Backend ve web kaynak kodlarını değiştirme.
- Yeni backend, endpoint veya veritabanı oluşturma.
- Sahte ekip veya üye bilgileri gösterme.
- Production veritabanına otomatik test verisi yazma.
- Yazma isteklerini otomatik tekrar gönderme.
- Mevcut Flutter SDK sürümünü koru.
- Abonelik, bildirim ve profil modüllerini sonraki
  faza bırak.
- Git commit veya push yapma.

DOĞRULAMA

- dart format lib test
- flutter analyze
- flutter test
- Android debug APK derlemesi
- Android emülatöründe canlı ekip ve üyelik
  verilerinin salt okunur doğrulaması

Canlı ortamda ekip bulunmuyorsa bunu raporla.
Sırf ekranı doldurmak için gerçek veritabanına
test kaydı ekleme.

Canlı CRUD kabul senaryolarını ayrıca belgele.

docs/implementation-log.md ve
docs/requirements-traceability.md dosyalarını
gerçek sonuçlarla güncelle.

Oluşturulan ekranları, API entegrasyonlarını,
test sonuçlarını ve kalan kabul testlerini Türkçe
raporla.
