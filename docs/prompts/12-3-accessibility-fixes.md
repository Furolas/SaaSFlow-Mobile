# M12.3 — Son arayüz ve erişilebilirlik düzeltmeleri

M12.2 U1 bulgularını incele. S06 e-posta, S11 parola tekrar ve S16 kullanıcı kotası etiketlerini mevcut tasarım diliyle düzelt. Metin gizleme veya erişilebilirlik ölçeğini sınırlama. 320×640 üzerinde %160 ve %200 ölçekte üç ekranı widget testleri ve Android emülatöründe yeniden doğrula. Mevcut 128 testi koru.

Semantics, form etiketleri, buton açıklamaları ve odak sırasını kontrol et. TalkBack yoksa çalıştırılmadığını açıkça kaydet. U1 yeniden denemesini, kanıtları ve açık kontrolleri canlı kabul raporuna, final test raporuna, izlenebilirlik matrisine ve uygulama günlüğüne işle.

```
dart format lib test
flutter analyze
flutter test --coverage
flutter build apk --debug
```

Yeni ekran, özellik veya şirket oluşturma. Gereksiz canlı yazma, backend ve web değişikliği, SDK güncellemesi, release imzası, commit ve push yapma.

Uzun ad ve e-posta ile her iki formdaki tüm metin alanlarını klavyenin İleri eylemiyle sırayla dolaş. Kaydet etiketini ve iki parola alanının bağımsız görünürlük durumunu denetle.
