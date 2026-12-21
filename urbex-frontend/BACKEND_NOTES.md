# Backend ile farklar / bilinen sınırlar

- **Yarıçap araması** backend'de ayrı uç (`/places/nearby`) ve diğer filtreleri desteklemiyor; filtreler tarayıcıda uygulanıyor.
  Restorasyon durumu filtresi bu modda sadece "active" için çalışır.
- **Katılımcılar:** kullanıcı listesi sadece admin'e açık, bu yüzden keşif formunda katılımcılar **kullanıcı ID'si** ile girilir (ID sağ üstte kullanıcı adının yanında yazar).
- **Restorasyon sayfası:** "tüm projeler" ucu yok; projeler yer yer toplanıyor (yer sayısı arttıkça yavaşlar).
- **Raporlar:** hukuki durum ve tehlike dağılımı yerlerden hesaplanıyor; "projelerin durumu" grafiği backend vermediği için yok.
- **Medya:** URL ya da dosya yükleme (JPEG, PNG, WebP, MP4, WebM) desteklenir.
- **Koordinatlar:** korumalı yerlerde giriş yapmamış ziyaretçiye yaklaşık gelir, detay sayfasında not gösterilir.
- Token 1 saat geçerli; süre dolunca giriş sayfasına yönlendirir.
- Test: backend gerçek hâliyle burada derlenemedi (Maven erişimi yok). Arayüz, controller/DTO'lardan yazılmış sahte bir sunucuya karşı denendi; gerçek backend'le ilk denemede küçük uyuşmazlıklar çıkabilir.
