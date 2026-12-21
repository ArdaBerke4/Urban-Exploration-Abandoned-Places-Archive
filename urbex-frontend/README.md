# Urban Exploration Archive – Frontend (CME3401, Hafta 9 / M7)

Backend'in (Arda'nın `backend/` klasörü) REST API'sine göre yazıldı. Repoda `frontend/` klasörü olarak durması önerilir.

## Çalıştırma
Node 18+ gerekir. Önce backend çalışıyor olmalı (8080).

    run.bat            (Windows, çift tıkla)
    # ya da
    npm install
    npm run dev        # http://localhost:5173

Backend yokken denemek için `.env` içinde `VITE_USE_MOCK=true` yap: tarayıcıda örnek veriyle çalışır
(demo kullanıcılar: explorer, researcher, moderator, orgrep, admin; şifre herhangi bir şey).

## Gerçek backend ile ilk kullanım
- Kayıt şifresi: en az 8 karakter, büyük + küçük harf, rakam, özel karakter. Kullanıcı adında sadece harf, rakam, `_ . -`.
- Yeni kullanıcı sadece Explorer olur. İlk admin'i SQL ile ver:
      INSERT INTO user_role (user_id, role_id) VALUES (<id>, (SELECT role_id FROM role WHERE role_name='Administrator'));
  Sonra admin ile giriş yapıp Admin sayfasından diğer rolleri ve kurumları (Organization Representative için) ata.
- Rol veya kurum değişince o kullanıcı çıkış yapıp tekrar girmeli.
- Konsol hatası ya da CORS sorunu olursa backend `.env` içinde `CORS_ALLOWED_ORIGINS=http://localhost:5173` olmalı.

## Hafta 9 kapsamı
| Madde | Sayfa |
|---|---|
| React görünümleri | Detay sekmeleri, yer ekleme, giriş/kayıt, restorasyon, admin |
| İnteraktif Leaflet harita | Discover, yer detayı, yer ekleme |
| Çok kriterli arama (FR-25, FR-26) | Discover |
| Moderasyon kuyruğu | Moderation |
| Raporlama (FR-27) | Reports (+ CSV) |

API çevirisi `src/api/http.js` içinde (sayfalar sade alan adlarıyla çalışır). Harita karoları OpenStreetMap'ten gelir, internet gerekir.
