# Mobil uygulama günlüğü

## 2026-12-29 · M01.2 Mobil PDD dokümantasyonu

Görev kaynağı M01.2 kullanıcı talimatı ve önceki mobil analiz. İncelenen backend revizyonu 013c4bec79dcda909464e11ce6593c2bfd09567a. git rev-parse HEAD ile doğrulandı. rg ve Get-Content ile ortak belgeler, DTO, controller, RolePolicy, servis kontrolleri ve migration sözleşmesi karşılaştırıldı.

Teslim edilenler: 01–09 proje, ekran, mimari, veri, UX, yetki, API, test ve yol haritası belgeleri; requirements-traceability.md; bu günlük; prompts/02-project-setup.md. modules/ için içerik planı yol haritasındadır. Ortak belge değişiklikleri kök uygulama günlüğünde kayıtlıdır.

Kararlar: Android kaynakları mobile/, PDD docs/mobile/. Mobil kayıt dönen Session ile oturum açar. EMPLOYEE/VIEWER takım, plan ve abonelik detayını açamaz. Ekran ve test durumları planlandı olarak kaydedildi. M02 kurulumunun girdileri hazır. SDK, cihaz, APK, uzak bağlantı ve çalışma zamanı testleri bu belge fazında sınanmadı.

## 2026-12-29 · Ayrı mobil depo kararı

M01.2 yerleşim kararının yerini bağımsız Mobil-SaaS deposu aldı. On iki belge docs/ dizinine kopyalandı ve ilk kopyaların SHA-256 değerleri kaynakla eşleşti. Paylaşılan kaynak bağlantıları YMG-SaaS revizyonuna sabitlendi. M02 Flutter kurulumunun çalışma dizini Mobil-SaaS köküdür. Bu taşıma sırasında Flutter kurulumu veya uygulama testi çalıştırılmadı.
