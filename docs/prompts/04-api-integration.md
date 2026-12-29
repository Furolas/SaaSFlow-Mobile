# M04 · REST API entegrasyonu ve veri katmanı

Mobil Flutter projesini ve PDD 03, 06, 07, 08 ve 09 belgelerini incele. Mevcut SDK ile uyumlu Dio ve Flutter Riverpod ekle. Development ve production için derleme sırasında API_BASE_URL seçimini koru. Canlı adres https://saasflow-api-jiz4.onrender.com/api/v1.

GET, POST, PUT, PATCH ve DELETE için ortak JSON istemcisi kur. Bearer token yalnızca yapılandırılan HTTPS API'ye gitsin. Bağlantı ve yanıt zaman aşımı uygula. Token, parola veya istek gövdesi loglama. Yazma isteklerini otomatik tekrarlama. Render soğuk başlangıcı ve geçici hatalar için anlaşılır durum göster.

400, 401, 403, 404, 409, 500, bağlantı ve zaman aşımı hatalarını eşle. PaginatedResponse, ApiError, FieldError, Quota ve HealthResponse modellerini sözleşmeye göre oluştur. Repository ve Riverpod sağlayıcıları üzerinden herkese açık GET /health çağrısını bağla. Canlı isteğin HTTP durumunu ve gerçek yanıtını kaydet.

HTTP istemcisi, JSON dönüşümü, sayfalama ve hata eşleme testlerini çevrimdışı çalıştır. flutter pub get, dart format lib test, flutter analyze, flutter test ve ayrı canlı sağlık kontrolünün sonuçlarını implementation-log.md içinde ve Türkçe teslim raporunda belirt.

Backend, web, API sözleşmesi, 19 ekran planı ve tasarım sistemi korunur. Yeni backend, Firebase, veritabanı, Login/Register ekranı, üretime yazma, SDK güncellemesi, commit ve push kapsam dışıdır.
