# M07 · Müşteriler ve notlar

[S04–S06 gereksinimleri](../02-functional-requirements.md) · [REST sözleşmesi](../07-api-integration.md) · [Kabul ölçütleri](../prompts/07-customers.md)

## Ekranlar ve izinler

| Rota | Davranış | İzin |
|---|---|---|
| /customers | Liste, arama, sayfa değiştirme ve aşağı çekerek yenileme | customers.read |
| /customers/new | Yeni müşteri için ortak form | customers.create |
| /customers/:id | Kart, iletişim bilgileri, yerel saatle iki tarih ve bağımsız not alanı | customers.read |
| /customers/:id/edit | Önceden doldurulmuş ortak form | customers.read ve customers.update |

Dashboard liste ve oluşturma düğmelerini ayrı izinlerle gösterir. Silme customers.delete ve onay gerektirir. Bağlı satış fırsatında 409 gösterilir ve kart korunur. Başarılı silme müşteriyle birlikte notlarını da kaldırır.

## HTTP işlemleri

M04 ApiClient, M05 oturumunun Bearer başlığını ekler. Şirket ve kullanıcı kimlikleri istek gövdelerine eklenmez.

| Metot ve yol | İstek | Sonuç |
|---|---|---|
| GET /customers | search, page, size | 200 · PaginatedResponse türünde Customer |
| GET /customers/{id} | — | 200 · Customer |
| POST /customers | CustomerInput | 201 · Customer |
| PUT /customers/{id} | CustomerInput | 200 · Customer |
| DELETE /customers/{id} | — | 204 |
| GET /customers/{id}/notes | page, size | 200 · PaginatedResponse türünde CustomerNote |
| POST /customers/{id}/notes | text | 201 · CustomerNote |
| DELETE /customers/{id}/notes/{noteId} | — | 204 |

CustomerView alanları id, fullName, email, phone, createdAt ve updatedAt. CustomerInput yalnız fullName, email ve phone taşır. Ad kırpıldıktan sonra 3–150 karakter, e-posta en fazla 254, telefon 10–20 karakterdir. İsteğe bağlı boş değerler null gider. QUOTA_EXCEEDED ve genel 409 farklı mesajlar üretir. Hata formu temizlemez. Yazmalar yalnız kullanıcı eylemiyle başlar.

NoteView alanları id, text, authorId ve createdAt. Yazar kimliği doğrudan gösterilir. Liste notes.read, ekleme notes.create gerektirir. Metin yalnız boşluk içeremez ve 1000 karakteri aşamaz. Silme için notes.delete ile birlikte yazarlık veya OWNER/ADMIN rolü gerekir. İşlem onaylanınca not sayfası yenilenir.

## Durum ve önbellek

Arama ad ve e-postayla sınırlıdır. 350 ms beklemeden sonra sayfa sıfırlanır. Sayfalar sıfır tabanlı, varsayılan boyut 20. Backend createdAt azalan ve id artan sıralamasını uygular. Yeni not ilk sayfada gösterilir.

Riverpod anahtarları şirket ve kullanıcıya göre ayrılır. Liste anahtarına arama ve sayfa, detay anahtarına müşteri kimliği, not anahtarına müşteri ve sayfa eklenir. Böylece geç dönen eski sorgu son aramayı değiştirmez. Dinleyicisi kalmayan sağlayıcılar kapanır. Yazma öncesi güncel oturum ve izin kontrol edilir. Kayıt sonrası liste, detay ve Dashboard geçersiz kılınır. Silme listeye döner ve özeti yeniler.

## Kabul

[Otomatik testler](../../test/customers_test.dart) yerel Dio adaptörü kullanır. Canlı doğrulama mevcut kayıtlarla salt okunurdur. Onaylanmış ayrı test kayıtlarında oluşturma, düzenleme, not ekleme/silme, bağlı fırsat engeli, kota ve müşteri silme kabulü bekler. Sonuçlar [uygulama günlüğünde](../implementation-log.md) kayıtlıdır.
