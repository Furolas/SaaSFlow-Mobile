# Android CRM · Proje tanımı

Saha çalışanı Android telefonundan müşterisini ve fırsat geçmişini açabilir; yönetici aynı şirketin kullanıcılarını, takımlarını ve kotasını izinleri ölçüsünde yönetebilir. Web ve mobil aynı kayıtları uzak HTTPS API üzerinden kullanır.

| Konum | Sorumluluk |
|---|---|
| SaaSFlow/server/ | Java 25, Spring Boot 3.5.16, JWT, iş kuralları, Flyway ve Neon PostgreSQL erişimi |
| SaaSFlow/client/ | Mevcut Vue 3 web uygulaması |
| [SaaSFlow-Mobile](../README.md) | Yayımlanan Flutter Android istemcisi |
| docs/ | Mobil gereksinimler, faz promptları ve gerçekleşen sonuçlar |

GitHub üzerinde mobil depo [SaaSFlow-Mobile](https://github.com/Furolas/SaaSFlow-Mobile), ortak web ve API deposu [SaaSFlow](https://github.com/Furolas/SaaSFlow) adını taşır. Eski kayıtlardaki Mobil-SaaS ve YMG-SaaS yerel klasör adlarıdır. İlk backend analizinin revizyonu `013c4bec79dcda909464e11ce6593c2bfd09567a` olarak kaydedildi. Taşıma sırasında referans alınan web deposunun [ortak API](https://github.com/Furolas/SaaSFlow/blob/92ecdf4115d695e3daa3cc6ff26f5b67f9ad800a/docs/api.md) belgesi kendi Git revizyonuna sabitlenmiştir. Kapsam 15 uygulama tablosu ve 19 ekrandır. Firebase, ikinci backend ve doğrudan mobil veritabanı bağlantısı kapsam dışıdır.

[Ekranlar](02-functional-requirements.md) · [Flutter mimarisi](03-technical-architecture.md) · [Veri](04-database-integration.md) · [Arayüz](05-ui-ux-guidelines.md) · [Oturum](06-authentication-authorization.md) · [API](07-api-integration.md) · [Test](08-testing-strategy.md) · [Yol haritası](09-development-roadmap.md) · [FR matrisi](requirements-traceability.md) · [Faz kaydı](implementation-log.md)
