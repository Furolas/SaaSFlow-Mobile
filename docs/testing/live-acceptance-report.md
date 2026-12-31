# M12.2 · Canlı kabul raporu

Koşu **149f1497** · Başlangıç 30.12.2026, Türkiye saati. [Senaryolar](acceptance-test-plan.md) · [Rol matrisi](role-permission-matrix.md) · [M12 teknik rapor](final-test-report.md)

## M14 değerlendirmesi

İlk koşunun sonuçları aşağıda korunmuştur. **31/32 tam başarılı, U1 kısmi.** Üç görsel bulgu [M12.3 tekrarında](#m123--u1) giderildi. [M13 cihaz turunda](final-test-report.md) TalkBack odağı belirli alanlarda doğrulandı. Tüm sesli duyurular sınanmadı.

## Kapsam ve sonuç

31.12.2026 itibarıyla 32 senaryonun 31’i başarılı, U1 başarısız. Çalıştırılmayan ana senaryo yok. U1 için TalkBack ve tüm ekran boyutu, yazı ölçeği ve uzun alan kombinasyonları açık kaldı. A17 ikinci bağımsız istemciyle sınandı.

- Kullanıcı bu koşuda iki sentetik şirket, beş hesap, sınırlı yazma ve temizliği onayladı. M12 planındaki ayrı uzak test sunucusu yerine bu onayla mevcut canlı API üzerinde, yalnız SaaSFlow QA M12 Alpha 149f1497 ve SaaSFlow QA M12 Beta 149f1497 kullanıldı. Alpha dört rol, Beta yalnız OWNER. Önceden var olan şirketlere ait kayıtlara yazılmadı.
- Android API 34, emulator-5554, M12 debug uygulaması. Mobil etkileşimler ADB ile, dağıtımdaki Vue arayüzü temiz Chrome oturumlarında Playwright ile, durum ve HTTP kodu kontrolleri aynı Spring Boot REST API üzerinden yürütüldü. Tek fiziksel bilgisayarda bağımsız uygulama, tarayıcı ve API oturumları kullanıldı. İkinci fiziksel telefon kullanılmadı.
- Adresler https://saasflow-web.onrender.com ve https://saasflow-api-jiz4.onrender.com/api/v1. Parolalar ve oturum anahtarları rapora alınmadı. Aşağıdaki HTTP kodları doğrudan gözlenen API yanıtlarıdır. Mobilde görülen mesaj tek başına HTTP kodu kanıtı olarak kullanılmadı.
- 128 otomatik test ayrıca flutter test -r expanded ile yeniden çalıştı. Son satır 00:09 +128 All tests passed. Bu koşu canlı senaryoların sayısına dahil değildir. Kapsam yeniden ölçülmedi.
- Başlangıçta sağlık isteği 95 saniyede zaman aşımına uğradı. Sonraki GET /health 200 UP oldu. Emülatör sunucu adını çözemezken kayıt formu zaman aşımı verdi ve taslak kaldı. Test hesabının oluşmadığı kontrol edildikten sonra emülatör mevcut ağın DNS sunucusuyla yeniden başlatıldı. Bağlantı geldikten sonra aynı sentetik hesapla kayıt tamamlandı. Yeni bir şirket takma adıyla yazma tekrarlanmadı.

## Senaryolar

| Kimlik | Ön koşul | Uygulanan işlem | Beklenen | Gerçek sonuç | Durum | Kanıt |
|---|---|---|---|---|---|---|
| A01 | Özgün test e-postası | Android ile Alpha kaydı, ayrı API oturumundan aynı e-posta ile kayıt | OWNER, FREE, tekrar 409 | İlk bağlantı hatasında form korunmuştu. Bağlantı sağlanınca Alpha açıldı. Tekrar 409 CONFLICT. İkinci kayıt API üzerinden yapıldı | Başarılı | E1, E2 |
| A02 | Alpha çalışanı ve süreli oturum | Android hatalı/doğru giriş, kapatıp açma ve süre kontrolü | Genel uyarı, geçerli oturum geri yüklenir, süresi dolan reddedilir | Android hatalı parolayı reddetti, doğru giriş ve yeniden açılış başarılı. Beta aynı token +1742 sn 200, +1810 sn 401. Süre sonunda mobil korumalı rota girişe düştü | Başarılı | E1, E9 |
| A03 | Alpha tek OWNER | FREE kontrolü, PRO iptali, onay, iki istemciden yenileme | İptal etkisiz, limitler güncel | Önce 1/3, 0/20, 0/10, 0/2. İptalde FREE kaldı. PRO limitleri 10, 100, 50, 10 doğrulandıktan sonra ek hesaplar açıldı | Başarılı | E2 |
| A04 | Alpha PRO | OWNER ile üç POST, Android’de VIEWER pasifleştirme, ADMIN ile yeniden etkinleştirme | Doğru roller, 4→3→4, pasif giriş engeli | Üç 201. Pasif giriş ve eski /auth/me 401. Etkinleştirme PUT 200. Yeni giriş başarılı | Başarılı | E2, E3 |
| A05 | İki istemcide OWNER ve EMPLOYEE | Android’de customers.update kaldırma iptali ve onayı, yeniden yetkilendirme | İptal değişiklik yapmaz, etkin rol yenilenir | İptalde 17 izin, kayıtta 16. Web düzenleme düğmesi kalktı. Geri yüklemede 17 izin. Tüm roller ilk katalogla eşleşti | Başarılı | E3, R5 |
| A06 | Alpha müşteri izni | İki karakterli adı dene, isteğe bağlı alanları boş bırakıp çift dokun, webden güncelle ve Android’de ara | Tek müşteri, boş alanlar null, güncel değerler | QA reddedildi. QAMobile149f1497 tek satır, email ve phone null. Mobile QA 149f1497 adı ve sentetik telefon arama ve detayda göründü | Başarılı | E4 |
| A07 | OWNER notu ve EMPLOYEE | Boş not dene, başka yazarı kontrol et, kendi notunu oluştur, silmeyi iptal ve onayla | Yalnız kendi notu silinir | Boş not Android’de engellendi, boşluk API 400, diğer yazar 403. İptalden sonra tekrar onaylandı, iki nottan yalnız QA Owner kaldı | Başarılı | E4 |
| A08 | Alpha müşteri ve aktif aday | Android’de NEW fırsat oluştur, çalışan ata, webde adı ve tutarı güncelle, bağlı müşteriyi silmeyi dene | Kayıt güncel, müşteri korunur | QAOpportunity 1250 → QA Updated 1280. İlişki kimlikleri eşleşti. DELETE 409 CONFLICT | Başarılı | E4 |
| A09 | Mevcut NEW fırsat | Webde CONTACTED, Android filtre ve aktivite ekleme | Durum geçmişi, tek aktivite, toplam sabit | İlk fırsat NEW 0, CONTACTED 1, toplam 1. NEW → CONTACTED ve QAActivity görüldü, iki geçmiş satırı | Başarılı | E4 |
| A10 | Alpha PRO | Android ekip oluştur, ADMIN ile düzenle, mobilde küçük harfle tekrar dene | Tek ekip, tekrar engeli, taslak korunur | AlphaCrew → AlphaTeam, sayı 1. alphateam girdisi ve ad çakışma uyarısı birlikte kaldı | Başarılı | E5 |
| A11 | Açık aday seçici ve ikinci yönetici | Kullanıcı dizinini iki sayfa oku, ADMIN eklerken açık OWNER seçicisinden aynı üyeyi ekle, iptal ve çıkar | Tek üyelik, ayrılınca hesap aktif | API size=2 ile 2+2 kayıt. Mobilin 20 kişilik tek sayfasında aday seçimi. POST 201, tekrarda 409, üye sayısı 1→0, kullanıcı aktif | Başarılı | E5 |
| A12 | EMPLOYEE iki, VIEWER bir bildirim | Mobilde tekil ve toplu okundu, ikinci hesabı karşılaştır | Yalnız alıcı değişir | EMPLOYEE readAt doluluğu 0→1→2. VIEWER yanıtı kendi işlemine kadar aynı kaldı | Başarılı | E6 |
| A13 | OWNER profili | Mobilde 2 karakter, API ile 151 karakter, mobil geçerli kayıt ve ilk ada dönüş | Sınırlar reddedilir, Dashboard yeni adı gösterir | Mobil alan hatası, 151 karakter 400. QAUser karşılaması görüldü, ilk ad PATCH 200 ile geri yüklendi | Başarılı | E6 |
| A14 | PRO, dört aktif kullanıcı | FREE seç, VIEWER’ı pasifleştir, dört kotayı karşılaştır, yeniden seç | İlk geçiş reddedilir, sınırlar uygunsa geçilir | API 409 QUOTA_EXCEEDED, Android uyardı. PRO korundu. 3/3, 2/20, 2/10, 1/2 doğrulandıktan sonra mobil geçiş başarılı | Başarılı | E9 |
| A15 | Üyesiz AlphaTeam ve bağlı kayıtlar | Mobil ekip silme iptal ve onay, API ile kalan not, fırsatlar ve müşterileri sil | Kullanıcılar kalır, sayaçlar sıfırlanır | İptalde ekip kaldı. Onayda boş liste. Altı DELETE 204. İki şirkette CRM ve ekip kullanımı sıfır, Alpha dizininde dört hesap | Başarılı | E9 |
| A16 | İki OWNER | Android ikinci sayfa, API sayfa ve aktör karşılaştırması, Beta geçmişi | Tarih azalan, aktör ve kayıt kapsamı doğru | Son çıkışlardan önce Alpha 47 kayıt ve 3 sayfa, Beta 3 kayıt. Ortak kayıt yok. Silinenlerin geçmişi duruyor | Başarılı | E7, E9 |
| A17 | Aynı hesapta bağımsız istemciler | Mobil çıkışı iptal et, onayla ve diğer oturumu yenile | İptalde oturum sürer, çıkışta erişim kesilir | İptalde oturum kaldı. API çıkışı 204. Mobil çıkıştan sonra her iki OWNER için ayrı oturumda auth/me 401 ve uygulamada giriş ekranı | Başarılı | E1, E9 |
| R1 | Alpha OWNER | /roles, /subscription, kullanıcı listesi ve OWNER izin hedefi | Tam yönetim, OWNER korunur | 35/35 yetki. Plan ve çalışan izinleri değişti. OWNER izinlerini aynı kümeyle kaydetme 403, kendi hesabında yönetim eylemi yok | Başarılı | E2, E3 |
| R2 | Alpha ADMIN | /teams/new, /audit, /roles, /subscription, /users ve korumalı PUT | Yönetim sınırlı, üst role müdahale yok | 33/33. Ekip oluşturma formu açıldı. Ekip adı ve VIEWER hesabı güncellendi. Rol izinleri, plan ve OWNER hedefi 403 | Başarılı | E3, E5 |
| R3 | Alpha EMPLOYEE | /customers/new, fırsat düzenleme, beş yönetim rotası ve silme denemeleri | CRM yazılabilir, yönetim kapalı | 17/17. İki form açıldı. Beş yönetim yolu engelli, API’de beş GET, müşteri ve başkasının notu için DELETE 403 | Başarılı | E3, E4 |
| R4 | Alpha VIEWER | Müşteri ve fırsat listesi, form ve yönetim yolları, kişisel bildirim | CRM salt okunur | 10/10. Yedi yol reddedildi. Yönetim GET ve müşteri PUT 403. Kendi bildirimi PATCH 200. Mobilde VIEWER’a geçirilen test çalışanı, API’de özgün VIEWER kullanıldı | Başarılı | E3, E6 |
| R5 | İki test şirketi ve açık çalışan oturumu | İzin al/geri ver, Android’i ön plana getir, webden rol ata, diğer şirketin test müşterisini iki yönde oku | İzin canlı yenilenir, atamada 401, şirketler arası 404 | Düzenle kalktı ve geri geldi. PUT 403, rol değişiminde 401. İki kapsam dışı GET 404. İlk rol ve izinler geri yüklendi | Başarılı | E3, E7 |
| W1 | Alpha web ve Android | Webden müşteri oluştur, mobilde Web ile ara ve aç | Tek ortak kayıt | Web QA 149f1497 her iki istemcide aynı, telefon ve e-posta boş | Başarılı | E4 |
| W2 | Alpha web ve Android | Mobil müşteri oluştur, webde düzenle, mobil listeyi yenile | Aynı kimlik ve yeni değerler | Mobil ekleme webde tek satır. Webden ad ve telefon değişince mobil liste ve detayda güncellendi | Başarılı | E4 |
| W3 | İki istemcide fırsat | Android oluşturma, web güncelleme ve durum, mobil filtre ve geçmiş | İki tarafta aynı tutar ve durum | 1280 ve CONTACTED, tek STATUS_CHANGE | Başarılı | E4 |
| W4 | İki istemci, çalışan ve yönetici | Webden rol ata ve mobilde tekrar gir. Ayrı turda mobil izin düzenle ve webde yeniden aç | Eski oturum reddi, izinlere uygun menü | Webde EMPLOYEE → VIEWER sonrası Android giriş istedi. İzin değişiminde web Edit sayısı 1→0→1 | Başarılı | E3 |
| W5 | Eşzamanlı test şirketi | İki Dashboard’u yeniden aç, dağılım ve sayıları karşılaştır | Sayaçlar eşleşir | 2 müşteri, 2 fırsat, 4 aktif kullanıcı, 1 ekip. NEW ve CONTACTED birer adet | Başarılı | E2 |
| W6 | Web ve mobil abonelik | PRO, reddedilen geçiş ve FREE sonrası karşılaştır | Plan ve kullanım aynı | PRO korundu. Son geçişte iki arayüz ve API kullanıcı 3/3, müşteri 2/20, fırsat 2/10 ve ekip 1/2 gösterdi | Başarılı | E2, E9 |
| U1 | Normal ve 320×640, yazı 1,5 kat | 19 rotayı aç, kaydırma, klavye ve iki geri yöntemini dene | Tüm alanlar okunur, erişilebilirlik doğrulanır | Tüm rotalar açıldı. S06 isteğe bağlı e-posta ve S11 parola tekrar etiketleri kısaldı. S16 Kullanıcılar sözcüğü bölündü. TalkBack paketi bulunmadığı için sesli sıra sınanamadı | Başarısız | E8 |
| U2 | Boş liste ve cihaz ağı | İlk yükleme, çevrimdışı yenileme, ağı açıp Tekrar dene | Boş, yükleme ve hata ayrılır, veri geri gelir | İlk Alpha Dashboard boş, OWNER bildirimleri boş, yükleniyor görünümü ve çevrimdışı uyarı görüldü. Yeniden deneme dört kotayı getirdi | Başarılı | E1, E8 |
| U3 | Mobil müşteri ve ekip formları | Geçersiz ad, çift dokunma, yinelenen kayıt, bağlantı zaman aşımı ve silme iptali | Tek yazma, taslak korunur, iptalde kayıt kalır | İki karakter reddedildi. Çift dokunma sonrası bir müşteri vardı. Ekip çakışması ve kayıt zaman aşımında taslak kaldı. Not iptali kaydı korudu | Başarılı | E4, E5 |
| U4 | İki farklı şirket hesabı | Alpha’dan çıkıp Beta’ya geç, geri ve oturumsuz rota dene | Eski veriler ve sorgular açılmaz | Alpha sorgusundan sonra çıkış yapıldı. /customers/new girişe yönlendi. Beta listesi ve arama alanı boştu. Sistem geri ana ekrana döndü. Beta geçmişinde yalnız Beta vardı | Başarılı | E9 |

## Kanıt dizini

Ekran görüntüleri yalnız test verisi içerir. Android saatleri UTC, yerel koşu saati UTC+3. Küçük görsellerdeki aynı şirket eki 149f1497’dir.

- E1 · [Oturum geri yükleme](evidence-m122/restore.png), [çıkış onayı](evidence-m122/logout.png), [oturum iptali](evidence-m122/revoked.png), [izin ekranı](evidence-m122/directview.png).
- E2 · [İptal sonrası FREE](evidence-m122/cancel.png), [mobil PRO](evidence-m122/pro.png), [web PRO](evidence-m122/m122webPro.png), [mobil sayaçlar](evidence-m122/signede.png), [web sayaçları](evidence-m122/m122webDash.png), [pasif kullanıcı](evidence-m122/passive.png).
- E3 · [Onay](evidence-m122/roleconfirm.png), [16 izin](evidence-m122/roleafter.png), [yetki kapalı](evidence-m122/revokededit.png), [geri yüklendi](evidence-m122/restorededit.png), [yeni rol](evidence-m122/newrole.png), [EMPLOYEE rota turu](evidence-m122/m122employee.png), [VIEWER rota turu](evidence-m122/m122viewer.png), [ADMIN turu](evidence-m122/m122admin.png), [ADMIN planları](evidence-m122/adminplans.png). İlk ADMIN turunda abonelik yükleniyordu, ayrı açılışta doğrulandı.
- E4 · [Web kaydı Android’de](evidence-m122/webdetail.png), [web müşteri listesi](evidence-m122/m122webCustomers.png), [güncel mobil detay](evidence-m122/mobdetail.png), [boş not](evidence-m122/emptyNote.png), [silme sonrası](evidence-m122/notedelok.png), [web fırsatları](evidence-m122/m122webLeads.png), [mobil filtre](evidence-m122/leadfilter.png), [aktivite](evidence-m122/act2.png).
- E5 · [Yinelenen ad](evidence-m122/duplicateTeam.png), [tek üyelik](evidence-m122/dupmem.png), [ekip formu](evidence-m122/teamedit.png).
- E6 · [İki bildirim](evidence-m122/empbell.png), [okundu](evidence-m122/readall.png), [yeni karşılama](evidence-m122/welcome.png).
- E7 · API gözlemleri. Alpha ve Beta farklı companyId döndürdü. A → B ve B → A müşteri okumaları 404 NOT_FOUND. Her şirketin liste kimlikleri yalnız kendi oluşturulan kayıtlarıyla eşleşti. İlk geçmiş kontrolünde Alpha 20+17, Beta 2 kayıt. Aktörler şirket kapsamındaydı. Alpha müşteri CREATE 20:41:22 ve UPDATE 20:41:33, fırsat CREATE 20:43:00 ve STATUS_CHANGE 20:43:13, ekip ADD_MEMBER 20:45:23 ve REMOVE_MEMBER 20:45:45 UTC.
- E8 · [Bağlantı yok](evidence-m122/offline.png), [tekrar deneme sonrası](evidence-m122/online.png). 320×640 ve 1,5 kat yazıyla [giriş](evidence-m122/smalllogin2.png), [kayıt](evidence-m122/smallregister.png), [Dashboard](evidence-m122/smalldash.png), [S04–09](evidence-m122/m122sm3.png), [S10–15](evidence-m122/m122sm9.png), [S16–19](evidence-m122/m122sm15.png). Normal görünüm [S03–08](evidence-m122/m122std2.png), [S09–14](evidence-m122/m122std8.png), [S15–19](evidence-m122/m122std14.png).
- E9 · [Kota engeli](evidence-m122/quotaDenied.png), [mobil FREE](evidence-m122/freeSuccess.png), [web FREE](evidence-m122/m122webFree.png), [ekip onayı](evidence-m122/deleteDlg.png), [boş ekip listesi](evidence-m122/teamRemoved.png), [Alpha geçmişi](evidence-m122/auditLast.png), [sayfa sonu](evidence-m122/auditPage.png), [ikinci sayfa](evidence-m122/auditNext.png), [Beta geçmişi](evidence-m122/auditBeta.png), [Alpha sorgusu](evidence-m122/searchAlpha.png), [korumalı rota](evidence-m122/noaccess.png), [Beta](evidence-m122/signedb.png), [boş arama](evidence-m122/searchBeta.png), [son çıkış](evidence-m122/logoutBeta.png). Beta doğal süre kontrolünde aynı oturumla 1742. saniyede 200 ve 1810. saniyede 401 gözlendi.

## Kapanış ve açık kontroller

- Pasif VIEWER üyeliği 400 INVALID_REQUEST ile engellendi. Son dört rolün izin kümeleri başlangıçla aynı. Profil adı geri alındı. Alpha ve Beta FREE, her birinde kullanıcı 1/3, müşteri 0/20, fırsat 0/10 ve ekip 0/2. İki OWNER aktif, üç ek hesap pasif. Her iki mobil oturum kapatıldı.
- Şirketleri ve kullanıcıları kalıcı silme işlemi yok. İki şirket, hesaplar, sistem bildirimleri, okundu bilgisi ve denetim geçmişi kalır. Veritabanına doğrudan erişilmedi.
- U1 için S06, S11 ve S16 etiketlerini yeniden düzenleyip 320×640 üzerinde tekrar kontrol edin. TalkBack kurulu bir cihazda odak sırasını, uzun ad ve e-postaları ve tüm ölçek kombinasyonlarını ayrıca sınayın. U4 sırasında aday seçici ayrı açılmadı. Şirket değişimi sırasında uygulama korumalı rota için yeniden başlatıldı.

## M12.3 — U1

31.12.2026 · M12.2 tablosu ilk koşuyu gösterir. Mevcut 128 test ve test/accessibility_test.dart içindeki 6 yeni regresyon testi geçti (134/134). LCOV satır kapsamı 3338/3559 (%93,79). S06, S11 ve S16 görsel kontrolleri 320×640 üzerinde %160 ve %200 ölçekte geçti. TalkBack çalıştırılmadı. U1 kısmen doğrulandı.

| Hedef | Kök neden ve değişiklik | %160 | %200 |
|---|---|---|---|
| S06 | Tek satırlık giriş etiketi ile ön ikon aynı genişliği paylaşıyordu. Alanın üzerindeki etiket artık kelime sınırında sarılıyor. | [Tam](evidence-m123/u116c.png) | [İki satır](evidence-m123/u120c.png) |
| S11 | Kilit ve görünürlük düğmesi etiketi sıkıştırıyordu. Etiket üstte, ikonlar alan içinde kaldı. | [Tam](evidence-m123/u116u.png) | [Tam](evidence-m123/u120u.png) |
| S16 | Sabit genişlik isteyen kota değeri başlığı daraltıyordu. Wrap, değer sığmazsa onu ikinci satıra alıyor. | [Tam](evidence-m123/u116s.png) | [Tam](evidence-m123/u120s.png) |

Android API 34 üzerinde 880×1760 fiziksel piksel, 440 dpi ve sistem yazı ölçeği 1,6 ve 2,0 kullanıldı. Geçici test giriş noktası gerçek ekran bileşenlerini yerel test verisiyle açtı. Görsellerdeki kota test değeridir. Canlı şirket kullanılmadı. Normal debug APK yeniden kuruldu ve ekran ayarları geri yüklendi.

Widget testlerinde etiketler giriş alanlarının semantik ağacında, kota ve değer aynı düğümde doğrulandı. Görünürlük düğmesi alan adını içeriyor. Klavyede İleri ile müşteri formunda ad → e-posta → telefon, kullanıcı formunda ad → e-posta → parola → parola tekrar geçişleri sınandı. İlk koşuda parola tekrarı odak almadı. Açık odak hedefiyle iki ölçekte de geçti.

**TalkBack — Çalıştırılmadı.** Emülatörde paket yoktu. Ekran okuyucuda sesli sıra ve düğme duyuruları açık. Bu tekrar üç sorunlu ekranı kapsadı. 19 ekranın tamamı, uzun içerik ve tüm geri dönüş yolları yeniden sınanmadı. U1 için tam kabul verilmedi.

Genişletilmiş U1 tekrarında S11 ad alanından e-postaya odak geçişi iki ölçekte de başarısız oldu. E-posta ve parola için açık odak hedefleri eklendi. Son widget koşusunda uzun ad ve e-posta korundu, Kaydet etiketi okundu ve tekrar alanının görünürlük düğmesi ilk parolayı gizli bıraktı. Görseller aynı düzenin odak değişikliğinden önceki Android koşusuna aittir.
